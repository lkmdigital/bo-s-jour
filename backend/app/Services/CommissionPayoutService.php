<?php

namespace App\Services;

use App\Models\Booking;
use App\Models\Commission;
use App\Models\WithdrawalRequest;
use Illuminate\Support\Facades\Log;

/** Ce qui est dû à un partenaire : reversements (même partiels) et annulations de réservation. */
class CommissionPayoutService
{
    /**
     * Impute un reversement sur les parts débloquées, les plus anciennes d'abord. Seul le montant versé est consommé :
     * une part entamée reste « à reverser » pour le solde. Les lignes sont verrouillées contre une double approbation.
     *
     * @param bool $allowPartial impute ce qui peut l'être même si le solde ne couvre pas tout (avance décidée par l'admin)
     * @return bool false si le solde ne couvre pas le montant et que l'imputation partielle n'est pas permise : rien n'est écrit
     */
    public function allocate(WithdrawalRequest $withdrawal, bool $allowPartial = false): bool
    {
        $remaining = (float) $withdrawal->amount;
        $commissions = Commission::where('host_id', $withdrawal->host_id)
            ->whereNotNull('released_at')
            ->where('status', 'pending')
            ->orderBy('released_at')
            ->orderBy('id')
            ->lockForUpdate()
            ->get();

        $available = (float) $commissions->sum(fn (Commission $c) => $c->remaining());
        if ($available + 0.01 < $remaining && !$allowPartial) {
            return false;
        }

        foreach ($commissions as $commission) {
            if ($remaining <= 0.005) {
                break;
            }
            $take = min($remaining, $commission->remaining());
            $commission->paid_amount = round((float) $commission->paid_amount + $take, 2);
            if ($commission->remaining() <= 0.005) {
                $commission->status = 'paid';
                $commission->paid_at = now();
            }
            $commission->save();
            $remaining -= $take;
        }

        return true;
    }

    /**
     * La part du partenaire s'annule quand le voyageur récupère son argent (avoir ou remboursement) ou quand
     * l'établissement est à l'origine de l'annulation. Elle reste due si le voyageur annule un tarif non remboursable.
     * Une part déjà versée, même en partie, n'est pas modifiée : elle est signalée pour régularisation.
     */
    public function onBookingCancelled(Booking $booking, ?int $actorId = null, bool $force = false): void
    {
        $commission = Commission::where('booking_id', $booking->id)->where('status', '!=', 'cancelled')->first();
        if (!$commission) {
            return;
        }

        $byEstablishment = $actorId !== null && (int) $booking->accommodation?->host_id === $actorId;
        if (!$force && !$byEstablishment && $booking->isNonRefundable()) {
            return;
        }

        if ((float) $commission->paid_amount > 0 || $commission->status === 'paid') {
            Log::warning('Réservation annulée alors que le partenaire a déjà été reversé : à régulariser', [
                'booking_id' => $booking->id, 'commission_id' => $commission->id, 'paid_amount' => $commission->paid_amount,
            ]);

            return;
        }

        $commission->status = 'cancelled';
        $commission->save();
        Log::info('Part partenaire annulée avec la réservation', ['booking_id' => $booking->id, 'commission_id' => $commission->id]);
    }
}
