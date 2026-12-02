@extends('ops.layouts.app')

@section('title', 'WhatsApp')
@section('page_title', 'WhatsApp : messages, modèles et coûts')

@php
    $nb = fn ($n) => $n === null ? '—' : number_format((float) $n, 0, ',', ' ');
    $money = fn ($v, $decimals = 2) => $v === null ? '—' : number_format((float) $v, $decimals, ',', ' ') . ' ' . $r['currency'];
    $fcfa = fn ($v, $decimals = 0) => $v === null ? '' : '≈ ' . number_format((float) $v * $r['rate'], $decimals, ',', ' ') . ' FCFA';
    $date = fn ($v) => $v ? \Carbon\Carbon::parse($v)->format('d/m H:i') : '—';
    $states = [
        'accepted' => ['Pris par Meta', 'ops-badge-gray'], 'sent' => ['Envoyé', 'ops-badge-blue'], 'delivered' => ['Livré', 'ops-badge-emerald'],
        'read' => ['Lu', 'ops-badge-teal'], 'failed' => ['Non livré', 'ops-badge-red'], 'rejected' => ['Refusé', 'ops-badge-rose'],
    ];
    $templateStates = ['APPROVED' => ['Approuvé', 'ops-badge-emerald'], 'REJECTED' => ['Rejeté', 'ops-badge-red'], 'PENDING' => ['En examen', 'ops-badge-amber'], 'PAUSED' => ['En pause', 'ops-badge-amber'], 'DISABLED' => ['Désactivé', 'ops-badge-gray']];
    $t = $r['totals'];
    $maxDaily = max(1, collect($r['daily'])->max(fn ($d) => $d['marketing'] + $d['utility'] + $d['other']) ?? 1);
    $th = 'px-4 py-3';
    $head = 'border-b border-gray-200 bg-gray-50 text-left text-xs font-semibold text-gray-500 uppercase tracking-wide';
@endphp

@section('content')
    <div class="flex flex-wrap items-center justify-between gap-3 mb-5">
        <div class="flex flex-wrap gap-2 text-sm">
            @foreach ($periods as $key => $label)
                <a href="{{ route('ops.whatsapp.index', ['period' => $key]) }}" class="px-3 py-1.5 rounded-lg border {{ $r['period'] === $key ? 'bg-gray-900 text-white border-gray-900' : 'bg-white border-gray-300 text-gray-700' }}">{{ $label }}</a>
            @endforeach
        </div>
        <div class="flex items-center gap-2">
            <form method="POST" action="{{ route('ops.whatsapp.refresh') }}">
                @csrf <input type="hidden" name="period" value="{{ $r['period'] }}">
                <button class="ops-btn-outline" type="submit">Actualiser</button>
            </form>
            <a class="ops-btn-outline" href="{{ route('ops.whatsapp.export', ['period' => $r['period']]) }}">Exporter en CSV</a>
        </div>
    </div>
    <p class="text-xs text-gray-500 -mt-3 mb-5">
        Du {{ $r['from']->translatedFormat('j M Y') }} au {{ $r['to']->translatedFormat('j M Y') }}.
        @if ($r['meta']['fetched_at']) Chiffres Meta lus à {{ \Carbon\Carbon::parse($r['meta']['fetched_at'])->format('H:i') }} (gardés 15 minutes). @endif
    </p>

    @unless ($r['meta']['ok'])
        <div class="mb-4 px-4 py-3 rounded-lg bg-red-50 border border-red-200 text-red-800 text-sm">
            <strong>Chiffres Meta indisponibles.</strong> {{ $r['meta']['error'] }} Seul le journal de boséjour est affiché.
        </div>
    @endunless

    @if (!$r['webhook']['configured'])
        <div class="mb-4 px-4 py-3 rounded-lg bg-amber-50 border border-amber-200 text-amber-900 text-sm">
            <strong>Boséjour ne sait pas si ses messages arrivent.</strong>
            Les accusés de livraison de Meta ne sont pas branchés : un message « pris par Meta » peut ne jamais être livré sans que rien ne le signale.
            À faire : renseigner le jeton de vérification et le secret de l'application dans l'administration (Réglages avancés), puis déclarer chez Meta l'adresse
            <code class="px-1 bg-white rounded">{{ url('/api/whatsapp/webhook') }}</code> avec le champ « messages ».
        </div>
    @elseif (!$r['webhook']['last'])
        <div class="mb-4 px-4 py-3 rounded-lg bg-amber-50 border border-amber-200 text-amber-900 text-sm">
            <strong>Aucun accusé de livraison reçu pour l'instant.</strong> Vérifiez chez Meta que l'adresse <code class="px-1 bg-white rounded">{{ url('/api/whatsapp/webhook') }}</code> est déclarée avec le champ « messages ».
        </div>
    @endif

    @foreach ($r['savings'] as $s)
        <div class="mb-4 px-4 py-3 rounded-lg bg-red-50 border border-red-200 text-red-900 text-sm">
            <strong>Meta a reclassé « {{ $s['name'] }} » d'utilitaire en marketing.</strong>
            Chaque message coûte {{ $money($s['unit'], 4) }}{{ $s['utility_unit'] !== null ? ' contre ' . $money($s['utility_unit'], 4) . ' en utilitaire' : '' }}.
            @if ($s['saving']) Sur la période, l'écart représente environ <strong>{{ $money($s['saving']) }}</strong> ({{ $fcfa($s['saving']) }}). @endif
            Un réexamen se demande dans le Gestionnaire WhatsApp.
        </div>
    @endforeach

    <div class="grid grid-cols-2 lg:grid-cols-5 gap-4 mb-6">
        <div class="ops-card p-5">
            <p class="text-sm text-gray-500 mb-1">Envoyés (Meta)</p>
            <p class="text-3xl font-bold">{{ $r['meta']['ok'] ? $nb($t['sent']) : '—' }}</p>
            <p class="text-xs mt-1 text-gray-400">{{ $nb($t['accepted']) }} pris en charge d'après boséjour</p>
        </div>
        <div class="ops-card p-5">
            <p class="text-sm text-gray-500 mb-1">Livrés (Meta)</p>
            <p class="text-3xl font-bold">{{ $r['meta']['ok'] ? $nb($t['delivered']) : '—' }}</p>
            <p class="text-xs mt-1 text-gray-400">{{ $nb($t['billed']) }} facturés</p>
        </div>
        <div class="ops-card p-5">
            <p class="text-sm text-gray-500 mb-1">Coût</p>
            <p class="text-3xl font-bold">{{ $r['meta']['ok'] ? number_format($t['cost'], 2, ',', ' ') : '—' }} <span class="text-base font-semibold text-gray-500">{{ $r['currency'] }}</span></p>
            <p class="text-xs mt-1 text-gray-400">{{ $r['meta']['ok'] ? $fcfa($t['cost']) : '' }}</p>
        </div>
        <div class="ops-card p-5">
            <p class="text-sm text-gray-500 mb-1">Coût moyen par message</p>
            <p class="text-3xl font-bold">{{ $t['unit'] === null ? '—' : number_format($t['unit'], 4, ',', ' ') }} <span class="text-base font-semibold text-gray-500">{{ $r['currency'] }}</span></p>
            <p class="text-xs mt-1 text-gray-400">{{ $fcfa($t['unit'], 1) }}</p>
        </div>
        <div class="ops-card p-5">
            <p class="text-sm text-gray-500 mb-1">Rythme par mois</p>
            <p class="text-3xl font-bold">{{ $t['monthly'] === null ? '—' : number_format($t['monthly'], 2, ',', ' ') }} <span class="text-base font-semibold text-gray-500">{{ $r['currency'] }}</span></p>
            <p class="text-xs mt-1 text-gray-400">{{ $fcfa($t['monthly']) }} · d'après les 7 derniers jours</p>
        </div>
    </div>

    <div class="ops-card p-5 mb-6">
        <div class="flex flex-wrap items-center justify-between gap-2 mb-4">
            <h2 class="font-bold">Messages livrés par jour</h2>
            <div class="flex gap-4 text-xs text-gray-600">
                <span class="flex items-center gap-1.5"><span class="w-2.5 h-2.5 rounded-sm bg-primary"></span>Marketing</span>
                <span class="flex items-center gap-1.5"><span class="w-2.5 h-2.5 rounded-sm bg-gray-700"></span>Utilitaire</span>
                <span class="flex items-center gap-1.5"><span class="w-2.5 h-2.5 rounded-sm bg-amber-400"></span>Autres</span>
            </div>
        </div>
        @if ($r['daily'] === [])
            <p class="text-sm text-gray-400 py-8 text-center">Aucun message sur cette période.</p>
        @else
            <div class="flex items-end gap-px h-40" role="img" aria-label="Messages livrés par jour et par catégorie">
                @foreach ($r['daily'] as $d)
                    <div class="flex-1 min-w-[2px] h-full flex flex-col justify-end gap-px"
                         title="{{ \Carbon\Carbon::parse($d['day'])->translatedFormat('D j M') }} : {{ $d['delivered'] }} livré(s) sur {{ $d['sent'] }} envoyé(s), {{ $money($d['cost']) }} (marketing {{ $d['marketing'] }}, utilitaire {{ $d['utility'] }})">
                        <div class="bg-amber-400 rounded-t-sm" style="height: {{ round($d['other'] / $maxDaily * 100, 2) }}%"></div>
                        <div class="bg-primary rounded-t-sm" style="height: {{ round($d['marketing'] / $maxDaily * 100, 2) }}%"></div>
                        <div class="bg-gray-700" style="height: {{ round($d['utility'] / $maxDaily * 100, 2) }}%"></div>
                    </div>
                @endforeach
            </div>
            <div class="flex justify-between text-xs text-gray-400 mt-2">
                <span>{{ \Carbon\Carbon::parse($r['daily'][0]['day'])->translatedFormat('j M') }}</span>
                <span>Maximum : {{ $maxDaily }} par jour</span>
                <span>{{ \Carbon\Carbon::parse(end($r['daily'])['day'])->translatedFormat('j M') }}</span>
            </div>
            <details class="mt-4">
                <summary class="text-sm font-semibold text-gray-600 cursor-pointer">Détail jour par jour</summary>
                <div class="overflow-x-auto mt-3">
                    <table class="w-full text-sm">
                        <thead><tr class="{{ $head }}"><th class="{{ $th }}">Jour</th><th class="{{ $th }} text-right">Pris en charge (boséjour)</th><th class="{{ $th }} text-right">Envoyés</th><th class="{{ $th }} text-right">Livrés</th><th class="{{ $th }} text-right">Marketing</th><th class="{{ $th }} text-right">Utilitaire</th><th class="{{ $th }} text-right">Coût</th></tr></thead>
                        <tbody class="divide-y divide-gray-100">
                            @foreach (array_reverse($r['daily']) as $d)
                                <tr><td class="px-4 py-2 whitespace-nowrap">{{ \Carbon\Carbon::parse($d['day'])->translatedFormat('D j M') }}</td><td class="px-4 py-2 text-right">{{ $d['accepted'] }}</td><td class="px-4 py-2 text-right">{{ $d['sent'] }}</td><td class="px-4 py-2 text-right">{{ $d['delivered'] }}</td><td class="px-4 py-2 text-right">{{ $d['marketing'] }}</td><td class="px-4 py-2 text-right">{{ $d['utility'] }}</td><td class="px-4 py-2 text-right whitespace-nowrap">{{ $money($d['cost']) }}</td></tr>
                            @endforeach
                        </tbody>
                    </table>
                </div>
            </details>
        @endif
    </div>

    <div class="ops-card overflow-hidden mb-6">
        <h2 class="font-bold px-5 py-4 border-b border-gray-100">Par catégorie Meta <span class="text-xs font-normal text-gray-400">— chiffres facturés</span></h2>
        <div class="overflow-x-auto">
            <table class="w-full text-sm">
                <thead><tr class="{{ $head }}"><th class="{{ $th }}">Catégorie</th><th class="{{ $th }} text-right">Messages</th><th class="{{ $th }} text-right">Coût par message</th><th class="{{ $th }} text-right">Coût total</th><th class="{{ $th }} text-right">Part du coût</th></tr></thead>
                <tbody class="divide-y divide-gray-100">
                    @forelse ($r['categories'] as $c)
                        <tr>
                            <td class="px-4 py-3 font-medium">{{ $c['label'] }}</td>
                            <td class="px-4 py-3 text-right">{{ $nb($c['volume']) }}</td>
                            <td class="px-4 py-3 text-right whitespace-nowrap">{{ $money($c['unit'], 4) }}<span class="block text-xs text-gray-400">{{ $fcfa($c['unit'], 1) }}</span></td>
                            <td class="px-4 py-3 text-right whitespace-nowrap font-semibold">{{ $money($c['cost']) }}<span class="block text-xs font-normal text-gray-400">{{ $fcfa($c['cost']) }}</span></td>
                            <td class="px-4 py-3 text-right">{{ str_replace('.', ',', $c['share']) }} %</td>
                        </tr>
                    @empty
                        <tr><td colspan="5" class="px-4 py-8 text-center text-gray-400">Aucun message facturé sur cette période.</td></tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>

    <div class="ops-card overflow-hidden mb-6">
        <div class="px-5 py-4 border-b border-gray-100">
            <h2 class="font-bold">Par modèle de message</h2>
            <p class="text-xs text-gray-500 mt-1">
                @if ($r['meta']['insights'])
                    Livrés et coûts réels par modèle, fournis par Meta (90 jours au plus).
                @else
                    « Envois » vient du journal de boséjour. « Livrés » et « coût » sont <strong>estimés</strong> (≈) : le total Meta de chaque catégorie réparti entre ses modèles. Les chiffres réels par modèle demandent d'activer les statistiques des modèles chez Meta (activation définitive).
                @endif
            </p>
        </div>
        <div class="overflow-x-auto">
            <table class="w-full text-sm">
                <thead><tr class="{{ $head }}"><th class="{{ $th }}">Modèle</th><th class="{{ $th }}">Catégorie</th><th class="{{ $th }}">État</th><th class="{{ $th }} text-right">Envois</th><th class="{{ $th }} text-right">Refusés</th><th class="{{ $th }} text-right">Livrés</th><th class="{{ $th }} text-right">Lus</th><th class="{{ $th }} text-right">Coût par message</th><th class="{{ $th }} text-right">Coût</th></tr></thead>
                <tbody class="divide-y divide-gray-100">
                    @foreach ($r['templates'] as $m)
                        @php [$stateLabel, $stateClass] = $templateStates[$m['status']] ?? [$m['status'] ?: 'Inconnu', 'ops-badge-gray']; @endphp
                        <tr class="align-top">
                            <td class="px-4 py-3"><span class="font-medium break-all">{{ $m['name'] }}</span><span class="block text-xs text-gray-500">{{ $m['usage'] }} · {{ $m['audience'] }}</span></td>
                            <td class="px-4 py-3 whitespace-nowrap">{{ $m['category_label'] }}@if ($m['category'] === 'MARKETING' && $m['previous_category']) <span class="ops-badge ops-badge-red ml-1">Reclassé</span>@endif</td>
                            <td class="px-4 py-3"><span class="ops-badge {{ $stateClass }}">{{ $stateLabel }}</span></td>
                            <td class="px-4 py-3 text-right font-semibold">{{ $nb($m['accepted']) }}</td>
                            <td class="px-4 py-3 text-right {{ $m['rejected'] ? 'text-red-600 font-semibold' : 'text-gray-400' }}">{{ $nb($m['rejected']) }}</td>
                            <td class="px-4 py-3 text-right whitespace-nowrap">
                                @if ($m['insights']) {{ $nb($m['insights']['delivered']) }} @elseif ($m['est_delivered'] === null || !$m['accepted']) <span class="text-gray-400">—</span> @else ≈ {{ $nb($m['est_delivered']) }} @endif
                                @if ($m['confirmed'] || $m['failed']) <span class="block text-xs text-gray-400">accusés : {{ $m['confirmed'] }} livrés, {{ $m['failed'] }} non</span> @endif
                            </td>
                            <td class="px-4 py-3 text-right">@if ($m['insights']) {{ $nb($m['insights']['read']) }} @elseif ($m['confirmed']) {{ $nb($m['read']) }} @else <span class="text-gray-400">—</span> @endif</td>
                            <td class="px-4 py-3 text-right whitespace-nowrap">{{ $money($m['unit'], 4) }}<span class="block text-xs text-gray-400">{{ $fcfa($m['unit'], 1) }}</span></td>
                            @php $cost = $m['insights'] || $m['accepted'] ? $m['est_cost'] : null; @endphp
                            <td class="px-4 py-3 text-right whitespace-nowrap font-semibold">@if (!$m['insights'] && $cost) ≈ @endif{{ $money($cost) }}<span class="block text-xs font-normal text-gray-400">{{ $fcfa($cost) }}</span></td>
                        </tr>
                    @endforeach
                    <tr class="align-top bg-gray-50/60">
                        <td class="px-4 py-3"><span class="font-medium">Texte libre (hors modèle)</span><span class="block text-xs text-gray-500">Repli quand un modèle est refusé. N'arrive que si la personne a écrit au numéro dans les 24 h.</span></td>
                        <td class="px-4 py-3 text-gray-400">—</td><td></td>
                        <td class="px-4 py-3 text-right font-semibold">{{ $nb($r['text']['accepted']) }}</td>
                        <td class="px-4 py-3 text-right {{ $r['text']['rejected'] ? 'text-red-600 font-semibold' : 'text-gray-400' }}">{{ $nb($r['text']['rejected']) }}</td>
                        <td colspan="4"></td>
                    </tr>
                </tbody>
            </table>
        </div>
    </div>

    <div class="grid grid-cols-1 xl:grid-cols-3 gap-6 mb-6">
        <div class="ops-card overflow-hidden">
            <h2 class="font-bold px-5 py-4 border-b border-gray-100">Pour qui <span class="text-xs font-normal text-gray-400">— coût estimé</span></h2>
            <table class="w-full text-sm"><tbody class="divide-y divide-gray-100">
                @forelse ($r['audiences'] as $a)
                    <tr><td class="px-5 py-2.5">{{ $a['name'] }}</td><td class="px-3 py-2.5 text-right text-gray-500">{{ $nb($a['accepted']) }} envois</td><td class="px-5 py-2.5 text-right font-semibold whitespace-nowrap">≈ {{ $money($a['cost']) }}</td></tr>
                @empty
                    <tr><td class="px-5 py-8 text-center text-gray-400">Aucune donnée.</td></tr>
                @endforelse
            </tbody></table>
        </div>
        <div class="ops-card overflow-hidden">
            <h2 class="font-bold px-5 py-4 border-b border-gray-100">Voyageurs et partenaires</h2>
            <table class="w-full text-sm"><tbody class="divide-y divide-gray-100">
                @forelse ($r['events'] as $e)
                    <tr><td class="px-5 py-2.5">{{ $e['label'] }}</td><td class="px-3 py-2.5 text-right font-semibold">{{ $nb($e['ok']) }}</td><td class="px-5 py-2.5 text-right {{ $e['ko'] ? 'text-red-600' : 'text-gray-400' }} whitespace-nowrap">{{ $e['ko'] }} échec(s)</td></tr>
                @empty
                    <tr><td class="px-5 py-8 text-center text-gray-400">Aucune notification sur la période.</td></tr>
                @endforelse
            </tbody></table>
        </div>
        <div class="ops-card overflow-hidden">
            <h2 class="font-bold px-5 py-4 border-b border-gray-100">Supervision et rapports</h2>
            <table class="w-full text-sm"><tbody class="divide-y divide-gray-100">
                @forelse ($r['alerts'] as $a)
                    <tr><td class="px-5 py-2.5">{{ $a['label'] }}</td><td class="px-3 py-2.5 text-right font-semibold">{{ $nb($a['sent']) }}</td><td class="px-5 py-2.5 text-right text-gray-400 whitespace-nowrap">{{ $a['skipped'] }} retenu(s), {{ $a['failed'] }} échec(s)</td></tr>
                @empty
                    <tr><td class="px-5 py-8 text-center text-gray-400">Aucune alerte sur la période.</td></tr>
                @endforelse
            </tbody></table>
        </div>
    </div>

    <div class="grid grid-cols-1 xl:grid-cols-2 gap-6 mb-6">
        <div class="ops-card overflow-hidden">
            <h2 class="font-bold px-5 py-4 border-b border-gray-100">Numéros les plus sollicités <span class="text-xs font-normal text-gray-400">— masqués</span></h2>
            <table class="w-full text-sm"><tbody class="divide-y divide-gray-100">
                @forelse ($r['recipients'] as $row)
                    <tr><td class="px-5 py-2.5 font-mono">{{ $row->recipient }}</td><td class="px-3 py-2.5 text-right text-gray-400">dernier : {{ $date($row->last) }}</td><td class="px-5 py-2.5 text-right font-semibold">{{ $nb($row->n) }}</td></tr>
                @empty
                    <tr><td class="px-5 py-8 text-center text-gray-400">Aucune donnée.</td></tr>
                @endforelse
            </tbody></table>
        </div>
        <div class="ops-card overflow-hidden">
            <h2 class="font-bold px-5 py-4 border-b border-gray-100">Pays <span class="text-xs font-normal text-gray-400">— d'après Meta</span></h2>
            <table class="w-full text-sm"><tbody class="divide-y divide-gray-100">
                @forelse ($r['countries'] as $c)
                    <tr><td class="px-5 py-2.5">{{ $c['country'] === 'CI' ? 'Côte d\'Ivoire' : $c['country'] }}</td><td class="px-3 py-2.5 text-right text-gray-500">{{ $nb($c['volume']) }} messages</td><td class="px-5 py-2.5 text-right font-semibold whitespace-nowrap">{{ $money($c['cost']) }}</td></tr>
                @empty
                    <tr><td class="px-5 py-8 text-center text-gray-400">Aucune donnée.</td></tr>
                @endforelse
            </tbody></table>
        </div>
    </div>

    <div class="ops-card overflow-hidden mb-6">
        <h2 class="font-bold px-5 py-4 border-b border-gray-100">Échecs</h2>
        <div class="overflow-x-auto">
            <table class="w-full text-sm">
                <thead><tr class="{{ $head }}"><th class="{{ $th }}">Type</th><th class="{{ $th }}">Modèle</th><th class="{{ $th }}">Code</th><th class="{{ $th }}">Raison donnée par Meta</th><th class="{{ $th }}">Dernier</th><th class="{{ $th }} text-right">Nombre</th></tr></thead>
                <tbody class="divide-y divide-gray-100">
                    @forelse ($r['failures'] as $f)
                        @php [$label, $class] = $states[$f->status]; @endphp
                        <tr class="align-top"><td class="px-4 py-3"><span class="ops-badge {{ $class }}">{{ $label }}</span></td><td class="px-4 py-3 break-all">{{ $f->template ?: 'texte libre' }}</td><td class="px-4 py-3">{{ $f->error_code ?: '—' }}</td><td class="px-4 py-3 text-gray-600 max-w-md">{{ \Illuminate\Support\Str::limit($f->error ?: '—', 160) }}</td><td class="px-4 py-3 whitespace-nowrap text-gray-500">{{ $date($f->last) }}</td><td class="px-4 py-3 text-right font-semibold">{{ $f->n }}</td></tr>
                    @empty
                        <tr><td colspan="6" class="px-4 py-8 text-center text-gray-400">Aucun échec connu sur la période.@if (!$r['webhook']['configured']) Les messages non livrés restent invisibles tant que les accusés ne sont pas branchés.@endif</td></tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>

    <div class="ops-card overflow-hidden mb-6">
        <h2 class="font-bold px-5 py-4 border-b border-gray-100">Derniers messages</h2>
        <div class="overflow-x-auto">
            <table class="w-full text-sm">
                <thead><tr class="{{ $head }}"><th class="{{ $th }}">Date</th><th class="{{ $th }}">Modèle</th><th class="{{ $th }}">Destinataire</th><th class="{{ $th }}">État</th><th class="{{ $th }}">Livré</th><th class="{{ $th }}">Lu</th></tr></thead>
                <tbody class="divide-y divide-gray-100">
                    @forelse ($r['recent'] as $m)
                        @php [$label, $class] = $states[$m->status] ?? [$m->status, 'ops-badge-gray']; @endphp
                        <tr><td class="px-4 py-2.5 whitespace-nowrap text-gray-500">{{ $date($m->sent_at) }}</td><td class="px-4 py-2.5 break-all">{{ $m->template ?: ($m->kind === 'text' ? 'texte libre' : '—') }}</td><td class="px-4 py-2.5 font-mono">{{ $m->recipient ?: '—' }}</td><td class="px-4 py-2.5"><span class="ops-badge {{ $class }}" @if ($m->error) title="{{ $m->error }}" @endif>{{ $label }}</span></td><td class="px-4 py-2.5 text-gray-500 whitespace-nowrap">{{ $date($m->delivered_at) }}</td><td class="px-4 py-2.5 text-gray-500 whitespace-nowrap">{{ $date($m->read_at) }}</td></tr>
                    @empty
                        <tr><td colspan="6" class="px-4 py-8 text-center text-gray-400">Aucun message dans le journal sur cette période.</td></tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>

    <div class="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <div class="ops-card p-5">
            <h2 class="font-bold mb-2">Conversion en francs CFA</h2>
            <form method="POST" action="{{ route('ops.whatsapp.rate') }}" class="flex flex-wrap items-center gap-2 text-sm">
                @csrf <input type="hidden" name="period" value="{{ $r['period'] }}">
                <label for="rate">1 {{ $r['currency'] ?: 'unité' }} =</label>
                <input id="rate" name="rate" type="number" step="0.01" min="1" value="{{ $r['rate'] }}" class="ops-input !w-28">
                <span>FCFA</span>
                <button class="ops-btn-outline" type="submit">Enregistrer</button>
            </form>
            <p class="text-xs text-gray-400 mt-2">Taux indicatif : le montant réellement débité dépend de votre banque.</p>
        </div>
        <div class="ops-card p-5 text-sm text-gray-600">
            <h2 class="font-bold text-gray-900 mb-2">D'où viennent ces chiffres</h2>
            <p class="mb-2"><strong>Meta</strong> : envois, livraisons et coûts (estimations avant facture). <strong>Journal boséjour</strong> : chaque envoi et son modèle @if ($r['journal_since']) depuis le {{ \Carbon\Carbon::parse($r['journal_since'])->translatedFormat('j M Y') }}@endif.</p>
            <p>Les montants débités et les factures sont dans <a class="text-primary font-semibold" href="https://business.facebook.com/billing_hub/payment_activity" target="_blank" rel="noopener">Facturation et paiements</a> ; les modèles dans le <a class="text-primary font-semibold" href="https://business.facebook.com/latest/whatsapp_manager/message_templates" target="_blank" rel="noopener">Gestionnaire WhatsApp</a>.</p>
        </div>
    </div>
@endsection
