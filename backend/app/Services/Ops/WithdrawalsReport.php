<?php

namespace App\Services\Ops;

use App\Models\Commission;
use App\Models\User;
use App\Models\WithdrawalRequest;

/**
 * Page « Reversements » d'Ops : les demandes, et pour chaque partenaire qui a de l'argent en cours, ce qui
 * l'empêche éventuellement d'en faire une (arrivées non validées, coordonnées bancaires absentes…).
 */
class WithdrawalsReport
{
    public const MINIMUM = 1000;

    public function build(string $status): array
    {
        $synthetic = User::where('email', 'like', '%@monitor.bosejour.invalid')->pluck('id');
        $requests = fn () => WithdrawalRequest::whereNotIn('host_id', $synthetic);

        $list = $requests()->with(['host', 'processedBy:id,name'])
            ->when($status !== 'all', fn ($q) => $q->where('status', $status))
            ->orderByRaw("CASE status WHEN 'pending' THEN 0 ELSE 1 END")
            ->orderByDesc('created_at')
            ->paginate(25)->withQueryString();

        $partners = $this->partners($synthetic);

        return [
            'status' => $status,
            'requests' => $list,
            'counts' => ['pending' => $requests()->where('status', 'pending')->count(), 'approved' => $requests()->where('status', 'approved')->count(), 'rejected' => $requests()->where('status', 'rejected')->count()],
            'totals' => [
                'pending' => (float) $requests()->where('status', 'pending')->sum('amount'),
                'approved' => (float) $requests()->where('status', 'approved')->sum('amount'),
                'available' => (float) $partners->sum('available'),
                'blocked' => (float) $partners->sum('awaiting'),
            ],
            'partners' => $partners->values(),
        ];
    }

    private function partners($synthetic)
    {
        $commissions = Commission::notCancelled()->whereNotIn('host_id', $synthetic)->get()->groupBy('host_id');
        $reserved = WithdrawalRequest::where('status', 'pending')->selectRaw('host_id, sum(amount) as total')->groupBy('host_id')->pluck('total', 'host_id');
        $users = User::whereIn('id', $commissions->keys())->get()->keyBy('id');

        return $commissions->map(function ($rows, $hostId) use ($reserved, $users) {
            $host = $users->get($hostId);
            $available = max(0, (float) $rows->whereNotNull('released_at')->sum(fn (Commission $c) => $c->remaining()) - (float) ($reserved[$hostId] ?? 0));
            $awaiting = $rows->whereNull('released_at')->filter(fn (Commission $c) => $c->remaining() > 0);
            $bank = $host?->hasBankDetails() ?? false;

            [$state, $tone] = match (true) {
                $available >= self::MINIMUM && !$bank => ['Coordonnées bancaires manquantes : ne peut pas demander', 'red'],
                $available >= self::MINIMUM => ['Peut demander son reversement', 'emerald'],
                isset($reserved[$hostId]) => ['Demande en attente de traitement', 'amber'],
                $awaiting->isNotEmpty() => ['Arrivée(s) à valider avant de pouvoir demander', 'amber'],
                $available > 0 => ['Solde inférieur au minimum de ' . number_format(self::MINIMUM, 0, ',', ' ') . ' FCFA', 'gray'],
                default => ['Rien à reverser', 'gray'],
            };

            return [
                'host' => $host, 'bank' => $bank, 'available' => $available,
                'requested' => (float) ($reserved[$hostId] ?? 0),
                'awaiting' => (float) $awaiting->sum(fn (Commission $c) => $c->remaining()), 'awaiting_count' => $awaiting->count(),
                'paid' => (float) $rows->sum('paid_amount'),
                'state' => $state, 'tone' => $tone,
            ];
        })->sortByDesc(fn ($p) => [$p['requested'] + $p['available'], $p['awaiting']]);
    }
}
