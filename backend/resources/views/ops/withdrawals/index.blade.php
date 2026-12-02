@extends('ops.layouts.app')

@section('title', 'Reversements')
@section('page_title', 'Reversements aux partenaires')

@php
    $money = fn ($v) => number_format((float) $v, 0, ',', ' ') . ' FCFA';
    $states = ['pending' => ['En attente', 'ops-badge-amber'], 'approved' => ['Validée', 'ops-badge-emerald'], 'rejected' => ['Refusée', 'ops-badge-red']];
    $tones = ['red' => 'ops-badge-red', 'emerald' => 'ops-badge-emerald', 'amber' => 'ops-badge-amber', 'gray' => 'ops-badge-gray'];
    $head = 'border-b border-gray-200 bg-gray-50 text-left text-xs font-semibold text-gray-500 uppercase tracking-wide';
@endphp

@section('content')
    @if ($errors->any())
        <div class="mb-4 px-4 py-3 rounded-lg bg-red-50 border border-red-200 text-red-800 text-sm">{{ $errors->first() }}</div>
    @endif

    <div class="grid grid-cols-2 lg:grid-cols-4 gap-4 mb-6">
        @foreach ([['Demandes à traiter', $money($r['totals']['pending']), $r['counts']['pending'] . ' demande(s)'], ['Reversements validés', $money($r['totals']['approved']), $r['counts']['approved'] . ' demande(s)'], ['Disponible, pas encore demandé', $money($r['totals']['available']), 'tous partenaires'], ['Bloqué : arrivée à valider', $money($r['totals']['blocked']), 'tous partenaires']] as [$label, $value, $sub])
            <div class="ops-card p-5">
                <p class="text-sm text-gray-500 mb-1">{{ $label }}</p>
                <p class="text-2xl font-bold">{{ $value }}</p>
                <p class="text-xs mt-1 text-gray-400">{{ $sub }}</p>
            </div>
        @endforeach
    </div>

    <div class="flex flex-wrap gap-2 mb-4 text-sm">
        @foreach (['all' => 'Toutes', 'pending' => 'En attente (' . $r['counts']['pending'] . ')', 'approved' => 'Validées', 'rejected' => 'Refusées'] as $key => $label)
            <a href="{{ route('ops.withdrawals.index', ['status' => $key]) }}" class="px-3 py-1.5 rounded-lg border {{ $r['status'] === $key ? 'bg-gray-900 text-white border-gray-900' : 'bg-white border-gray-300 text-gray-700' }}">{{ $label }}</a>
        @endforeach
    </div>

    <div class="ops-card overflow-hidden mb-6">
        <h2 class="font-bold px-5 py-4 border-b border-gray-100">Demandes de reversement</h2>
        @if ($r['requests']->isEmpty())
            <p class="px-5 py-8 text-center text-sm text-gray-500">Aucune demande {{ $r['status'] === 'all' ? 'enregistrée' : 'dans cette liste' }}. Le tableau ci-dessous montre ce qui empêche chaque partenaire d'en faire une.</p>
        @else
            <div class="divide-y divide-gray-100">
                @foreach ($r['requests'] as $w)
                    @php [$label, $class] = $states[$w->status] ?? [$w->status, 'ops-badge-gray']; @endphp
                    <div class="px-5 py-4 grid gap-4 lg:grid-cols-3 text-sm">
                        <div>
                            <p class="font-bold text-lg">{{ $money($w->amount) }} <span class="ops-badge {{ $class }} ml-1">{{ $label }}</span></p>
                            <p class="font-medium">{{ $w->host?->name ?? 'Compte supprimé' }}</p>
                            <p class="text-gray-500">{{ $w->host?->email }} · {{ $w->host?->phone }}</p>
                            <p class="text-gray-400">Demandée le {{ $w->created_at->format('d/m/Y à H:i') }}</p>
                            @if ($w->host_note)<p class="mt-1 text-gray-600">« {{ $w->host_note }} »</p>@endif
                        </div>
                        <div>
                            <p class="text-xs font-semibold text-gray-500 uppercase tracking-wide mb-1">Coordonnées bancaires</p>
                            @if ($w->host?->hasBankDetails())
                                <p>{{ $w->host->bank_name }}</p><p>{{ $w->host->bank_account_holder }}</p><p class="font-mono break-all">{{ $w->host->bank_account_number }}</p>
                            @else
                                <p class="text-red-600">Non renseignées</p>
                            @endif
                        </div>
                        <div>
                            @if ($w->status === 'pending')
                                <form method="POST" action="{{ route('ops.withdrawals.approve', $w->id) }}" class="space-y-2 mb-3" onsubmit="return confirm('Valider ce reversement de {{ $money($w->amount) }} ? Il sera inscrit comme reversé et le partenaire prévenu.')">
                                    @csrf
                                    <input name="reference" class="ops-input" placeholder="Référence du virement (facultatif)">
                                    <button type="submit" class="ops-btn-primary">Valider le reversement</button>
                                </form>
                                <form method="POST" action="{{ route('ops.withdrawals.reject', $w->id) }}" class="space-y-2" onsubmit="return confirm('Refuser cette demande ? Le partenaire recevra le motif.')">
                                    @csrf
                                    <input name="note" class="ops-input" placeholder="Motif du refus" required>
                                    <button type="submit" class="ops-btn-outline">Refuser</button>
                                </form>
                            @else
                                <p class="text-gray-500">Traitée le {{ $w->processed_at?->format('d/m/Y à H:i') ?? '—' }}@if ($w->processedBy) par {{ $w->processedBy->name }} @endif</p>
                                @if ($w->payment_reference)<p>Référence : {{ $w->payment_reference }}</p>@endif
                                @if ($w->admin_note)<p class="text-gray-600">Note : {{ $w->admin_note }}</p>@endif
                            @endif
                        </div>
                    </div>
                @endforeach
            </div>
            @if ($r['requests']->hasPages())<div class="px-5 py-3 border-t border-gray-100">{{ $r['requests']->links() }}</div>@endif
        @endif
    </div>

    <div class="ops-card overflow-hidden">
        <h2 class="font-bold px-5 py-4 border-b border-gray-100">Où en est chaque partenaire</h2>
        <div class="overflow-x-auto">
            <table class="w-full text-sm">
                <thead><tr class="{{ $head }}"><th class="px-4 py-3">Partenaire</th><th class="px-4 py-3 text-right">Disponible</th><th class="px-4 py-3 text-right">Demandé</th><th class="px-4 py-3 text-right">Arrivée à valider</th><th class="px-4 py-3 text-right">Déjà reversé</th><th class="px-4 py-3">Banque</th><th class="px-4 py-3">Situation</th></tr></thead>
                <tbody class="divide-y divide-gray-100">
                    @forelse ($r['partners'] as $p)
                        <tr class="align-top">
                            <td class="px-4 py-3"><span class="font-medium">{{ $p['host']?->name ?? 'Compte supprimé' }}</span><span class="block text-xs text-gray-500">{{ $p['host']?->email }} · {{ $p['host']?->phone }}</span></td>
                            <td class="px-4 py-3 text-right font-semibold whitespace-nowrap">{{ $money($p['available']) }}</td>
                            <td class="px-4 py-3 text-right whitespace-nowrap">{{ $money($p['requested']) }}</td>
                            <td class="px-4 py-3 text-right whitespace-nowrap">{{ $money($p['awaiting']) }}@if ($p['awaiting_count'])<span class="block text-xs text-gray-400">{{ $p['awaiting_count'] }} réservation(s)</span>@endif</td>
                            <td class="px-4 py-3 text-right whitespace-nowrap">{{ $money($p['paid']) }}</td>
                            <td class="px-4 py-3">{{ $p['bank'] ? 'Oui' : 'Non' }}</td>
                            <td class="px-4 py-3"><span class="ops-badge {{ $tones[$p['tone']] }}" style="white-space:normal;text-transform:none">{{ $p['state'] }}</span></td>
                        </tr>
                    @empty
                        <tr><td colspan="7" class="px-4 py-8 text-center text-gray-400">Aucune réservation payée pour le moment.</td></tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
@endsection
