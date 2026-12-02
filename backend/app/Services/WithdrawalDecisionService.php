<?php

namespace App\Services;

use App\Models\WithdrawalRequest;
use Illuminate\Support\Facades\DB;

/** Décision sur une demande de reversement : un seul chemin pour l'administration du site et l'espace Ops. */
class WithdrawalDecisionService
{
    public function __construct(private CommissionPayoutService $payouts, private WithdrawalNotifier $notifier) {}

    /** @return array{error:?string,withdrawal:?WithdrawalRequest} */
    public function approve(int $id, int $adminId, ?string $note = null, ?string $reference = null): array
    {
        $result = DB::transaction(function () use ($id, $adminId, $note, $reference) {
            // Verrou sur la demande : deux validations simultanées ne peuvent pas imputer deux fois le même montant.
            $withdrawal = WithdrawalRequest::lockForUpdate()->findOrFail($id);
            if ($withdrawal->status !== 'pending') {
                return ['error' => 'Cette demande a déjà été traitée.', 'withdrawal' => null];
            }
            if (!$this->payouts->allocate($withdrawal)) {
                return ['error' => "Solde de commissions disponible insuffisant pour couvrir ce montant (probablement déjà consommé par une autre demande approuvée) — vérifiez avant d'approuver.", 'withdrawal' => null];
            }
            $withdrawal->update([
                'status' => 'approved', 'admin_note' => $note, 'processed_at' => now(), 'processed_by' => $adminId,
                'payment_reference' => $reference ?: $withdrawal->payment_reference,
            ]);

            return ['error' => null, 'withdrawal' => $withdrawal];
        });

        if ($result['withdrawal']) {
            $this->notifier->decided($result['withdrawal']->load('host'));
        }

        return $result;
    }

    /** @return array{error:?string,withdrawal:?WithdrawalRequest} */
    public function reject(int $id, int $adminId, ?string $note = null): array
    {
        $result = DB::transaction(function () use ($id, $adminId, $note) {
            $withdrawal = WithdrawalRequest::lockForUpdate()->findOrFail($id);
            if ($withdrawal->status !== 'pending') {
                return ['error' => 'Cette demande a déjà été traitée.', 'withdrawal' => null];
            }
            $withdrawal->update(['status' => 'rejected', 'admin_note' => $note, 'processed_at' => now(), 'processed_by' => $adminId]);

            return ['error' => null, 'withdrawal' => $withdrawal];
        });

        if ($result['withdrawal']) {
            $this->notifier->decided($result['withdrawal']->load('host'));
        }

        return $result;
    }
}
