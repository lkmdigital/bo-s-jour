<?php

namespace App\Services\Ops\WhatsApp;

use App\Models\Ops\OpsAlert;
use App\Models\Ops\WhatsAppMessage;
use App\Models\Setting;
use App\Services\WhatsAppService;
use Carbon\Carbon;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;

/**
 * Page « WhatsApp » d'Ops. Deux sources, jamais mélangées sans le dire :
 *  - Meta : volumes livrés et coûts, qui font foi, mais par catégorie seulement (par modèle si le compte l'a activé) ;
 *  - le journal boséjour : chaque envoi avec son modèle, et son sort réel dès que le webhook de Meta est branché.
 * Le coût par modèle est donc, par défaut, une répartition estimée du coût Meta de sa catégorie.
 */
class WhatsAppReport
{
    public const PERIODS = ['7j' => '7 jours', '30j' => '30 jours', 'mois' => 'Ce mois-ci', 'mois_precedent' => 'Mois dernier', '90j' => '90 jours', 'tout' => 'Tout'];

    public const CATEGORIES = [
        'MARKETING' => 'Marketing', 'UTILITY' => 'Utilitaire', 'AUTHENTICATION' => 'Authentification',
        'AUTHENTICATION_INTERNATIONAL' => 'Authentification internationale', 'SERVICE' => 'Service',
    ];

    /** À quoi sert chaque modèle, et pour qui. */
    private const USAGE = [
        WhatsAppService::TPL_REQUEST_RECEIVED => ['Accusé de réception de la demande', 'Voyageurs'],
        WhatsAppService::TPL_NEW_REQUEST => ['Nouvelle demande à confirmer', 'Partenaires'],
        WhatsAppService::TPL_APPROVED_PLEASE_PAY => ['Demande acceptée, invitation à payer', 'Voyageurs'],
        WhatsAppService::TPL_CONFIRMATION => ['Confirmation de réservation', 'Voyageurs'],
        WhatsAppService::TPL_VERIFICATION_CODE => ['Code de vérification du numéro', 'Voyageurs'],
        'bosejour_reservation_confirmee' => ['Ancienne confirmation (remplacée)', 'Voyageurs'],
        'bosejour_alerte_supervision' => ['Alertes et résumé de supervision', 'Interne'],
        'bosejour_rapport_megabo' => ['Rapport quotidien de Mega Bo', 'Interne'],
        'hello_world' => ['Modèle d\'exemple de Meta', '—'],
    ];

    private const EVENTS = [
        'booking_request' => 'Nouvelle demande (au partenaire)', 'booking_request_received' => 'Demande reçue (au voyageur)',
        'booking_approved' => 'Demande acceptée (au voyageur)', 'booking_confirmed' => 'Réservation confirmée',
        'booking_cancelled' => 'Réservation annulée',
    ];

    private const ALERT_TYPES = [
        'opened' => 'Incident ouvert', 'resolved' => 'Incident rétabli', 'reminder' => 'Rappel d\'incident',
        'digest' => 'Résumé quotidien', 'mega_bo' => 'Rapport de Mega Bo', 'test' => 'Essai',
    ];

    public function __construct(private MetaStats $meta) {}

    public function build(string $period): array
    {
        $period = isset(self::PERIODS[$period]) ? $period : '30j';
        [$from, $to] = $this->range($period);
        $meta = $this->meta->fetch($from, $to);
        $rate = $this->fcfaRate();

        $messages = WhatsAppMessage::whereBetween('sent_at', [$from, $to]);
        $perTemplate = (clone $messages)->selectRaw('template, kind, status, count(*) as n')->groupBy('template', 'kind', 'status')->get();

        $categories = $this->categories($meta);
        $templates = $this->templates($meta, $perTemplate, $categories);
        $delivered = (int) array_sum(array_column($meta['daily'], 'delivered'));
        $cost = (float) array_sum(array_column($categories, 'cost'));
        $billed = (int) array_sum(array_column($categories, 'volume'));

        return [
            'period' => $period, 'from' => $from, 'to' => $to,
            'meta' => $meta, 'currency' => $meta['currency'] ?: '', 'rate' => $rate,
            'totals' => [
                'sent' => (int) array_sum(array_column($meta['daily'], 'sent')),
                'delivered' => $delivered,
                'billed' => $billed,
                'cost' => $cost,
                'unit' => $billed > 0 ? $cost / $billed : null,
                'accepted' => (int) $perTemplate->where('status', '!=', 'rejected')->sum('n'),
                'rejected' => (int) $perTemplate->where('status', 'rejected')->sum('n'),
                'confirmed' => (int) $perTemplate->whereIn('status', ['delivered', 'read'])->sum('n'),
                'read' => (int) $perTemplate->where('status', 'read')->sum('n'),
                'failed' => (int) $perTemplate->where('status', 'failed')->sum('n'),
                'monthly' => $this->monthlyPace($meta, $to),
            ],
            'categories' => $categories,
            'templates' => $templates,
            'text' => [
                'accepted' => (int) $perTemplate->where('kind', 'text')->where('status', '!=', 'rejected')->sum('n'),
                'rejected' => (int) $perTemplate->where('kind', 'text')->where('status', 'rejected')->sum('n'),
            ],
            'audiences' => $this->audiences($templates),
            'savings' => $this->savings($templates, $categories),
            'daily' => $this->daily($meta, $messages, $from, $to),
            'countries' => collect($meta['countries'])->map(fn ($v, $k) => ['country' => $k, 'volume' => $v['volume'], 'cost' => $v['cost']])->sortByDesc('volume')->values()->all(),
            'events' => $this->events($from, $to),
            'alerts' => $this->alerts($from, $to),
            'recipients' => (clone $messages)->where('status', '!=', 'rejected')->whereNotNull('recipient')
                ->selectRaw('recipient, count(*) as n, max(sent_at) as last')->groupBy('recipient')->orderByDesc('n')->limit(15)->get(),
            'failures' => (clone $messages)->whereIn('status', ['failed', 'rejected'])
                ->selectRaw('status, error_code, template, kind, count(*) as n, max(sent_at) as last, max(error) as error')
                ->groupBy('status', 'error_code', 'template', 'kind')->orderByDesc('n')->limit(20)->get(),
            'recent' => (clone $messages)->orderByDesc('sent_at')->orderByDesc('id')->limit(40)->get(),
            'webhook' => [
                'configured' => (string) Setting::get('whatsapp_verify_token', '') !== '' && (string) Setting::get('whatsapp_app_secret', '') !== '',
                'last' => Cache::get('ops.whatsapp.last_webhook'),
            ],
            'journal_since' => WhatsAppMessage::min('sent_at'),
        ];
    }

    /** @return array{0:Carbon,1:Carbon} */
    public function range(string $period): array
    {
        $now = now();

        return match ($period) {
            '7j' => [$now->copy()->subDays(6)->startOfDay(), $now],
            'mois' => [$now->copy()->startOfMonth(), $now],
            'mois_precedent' => [$now->copy()->subMonthNoOverflow()->startOfMonth(), $now->copy()->subMonthNoOverflow()->endOfMonth()],
            '90j' => [$now->copy()->subDays(89)->startOfDay(), $now],
            'tout' => [$now->copy()->subDays(364)->startOfDay(), $now],
            default => [$now->copy()->subDays(29)->startOfDay(), $now],
        };
    }

    /** Francs CFA pour une unité de la monnaie du compte Meta (conversion indicative, réglable sur la page). */
    public function fcfaRate(): float
    {
        return (float) (Setting::get('ops_whatsapp_fcfa_rate') ?: config('ops.whatsapp_fcfa_rate'));
    }

    private function categories(array $meta): array
    {
        $total = (float) array_sum(array_column($meta['categories'], 'cost'));

        return collect($meta['categories'])->map(fn ($v, $k) => [
            'key' => $k, 'label' => self::CATEGORIES[$k] ?? ucfirst(strtolower($k)),
            'volume' => $v['volume'], 'cost' => $v['cost'],
            'unit' => $v['volume'] > 0 ? $v['cost'] / $v['volume'] : null,
            'share' => $total > 0 ? round($v['cost'] / $total * 100, 1) : 0,
        ])->sortByDesc('cost')->keyBy('key')->all();
    }

    private function templates(array $meta, Collection $perTemplate, array $categories): array
    {
        $known = collect($meta['templates'])->keyBy('name');
        $journal = $perTemplate->where('kind', 'template')->whereNotNull('template')->groupBy('template');
        $names = $known->keys()->merge($journal->keys())->unique();

        $rows = $names->map(function (string $name) use ($known, $journal, $meta) {
            $info = $known->get($name, []);
            $counts = $journal->get($name, collect());
            [$usage, $audience] = self::USAGE[$name] ?? ['—', '—'];
            $category = (string) ($info['category'] ?? '');

            return [
                'name' => $name, 'usage' => $usage, 'audience' => $audience,
                'category' => $category, 'category_label' => self::CATEGORIES[$category] ?? ($category ?: '—'),
                'previous_category' => $info['previous_category'] ?? null,
                'status' => $info['status'] ?? null, 'language' => $info['language'] ?? null,
                'accepted' => (int) $counts->where('status', '!=', 'rejected')->sum('n'),
                'rejected' => (int) $counts->where('status', 'rejected')->sum('n'),
                'confirmed' => (int) $counts->whereIn('status', ['delivered', 'read'])->sum('n'),
                'read' => (int) $counts->where('status', 'read')->sum('n'),
                'failed' => (int) $counts->where('status', 'failed')->sum('n'),
                'insights' => $meta['template_insights'][$name] ?? null,
            ];
        });

        $acceptedByCategory = $rows->groupBy('category')->map->sum('accepted');

        return $rows->map(function (array $row) use ($categories, $acceptedByCategory) {
            $category = $categories[$row['category']] ?? null;
            $row['unit'] = $category['unit'] ?? null;
            if ($row['insights']) {
                $row['est_delivered'] = $row['insights']['delivered'];
                $row['est_cost'] = $row['insights']['cost'];
                $row['unit'] = $row['insights']['delivered'] > 0 ? $row['insights']['cost'] / $row['insights']['delivered'] : $row['unit'];
            } elseif ($category && $row['accepted'] > 0) {
                // Ce que Meta a livré dans la catégorie, réparti selon le nombre d'envois de chaque modèle.
                $factor = min(1, $category['volume'] / max(1, $acceptedByCategory[$row['category']]));
                $row['est_delivered'] = $row['accepted'] * $factor;
                $row['est_cost'] = $row['est_delivered'] * $category['unit'];
            } else {
                $row['est_delivered'] = $row['accepted'] > 0 ? null : 0;
                $row['est_cost'] = $row['accepted'] > 0 ? null : 0.0;
            }

            return $row;
        })->sortBy([['est_cost', 'desc'], ['accepted', 'desc'], ['name', 'asc']])->values()->all();
    }

    private function audiences(array $templates): array
    {
        return collect($templates)->filter(fn ($t) => $t['accepted'] > 0)->groupBy('audience')->map(fn ($rows, $name) => [
            'name' => $name, 'accepted' => $rows->sum('accepted'), 'cost' => (float) $rows->sum('est_cost'),
        ])->sortByDesc('cost')->values()->all();
    }

    /** Modèles que Meta a reclassés en marketing : ce que coûterait le même volume au tarif utilitaire. */
    private function savings(array $templates, array $categories): array
    {
        $utility = $categories['UTILITY']['unit'] ?? null;

        return collect($templates)
            ->filter(fn ($t) => $t['category'] === 'MARKETING' && $t['previous_category'] === 'UTILITY')
            ->map(fn ($t) => $t + ['saving' => $utility !== null && $t['unit'] !== null && $t['est_delivered'] ? max(0, ($t['unit'] - $utility) * $t['est_delivered']) : null, 'utility_unit' => $utility])
            ->values()->all();
    }

    private function daily(array $meta, $messages, Carbon $from, Carbon $to): array
    {
        $journal = (clone $messages)->where('status', '!=', 'rejected')->selectRaw('date(sent_at) as day, count(*) as n')->groupBy('day')->pluck('n', 'day');
        $first = collect([array_key_first($meta['daily']), $journal->keys()->min()])->filter()->min();
        if (!$first) {
            return [];
        }
        $days = [];
        for ($d = max(Carbon::parse($first), $from->copy()->startOfDay()); $d <= $to; $d = $d->copy()->addDay()) {
            $key = $d->toDateString();
            $row = $meta['daily'][$key] ?? [];
            $volumes = collect($row['categories'] ?? [])->map(fn ($c) => $c['volume']);
            $days[] = [
                'day' => $key,
                'sent' => $row['sent'] ?? 0,
                'delivered' => $row['delivered'] ?? 0,
                'marketing' => (int) ($volumes['MARKETING'] ?? 0),
                'utility' => (int) ($volumes['UTILITY'] ?? 0),
                'other' => (int) $volumes->except(['MARKETING', 'UTILITY'])->sum(),
                'cost' => (float) collect($row['categories'] ?? [])->sum('cost'),
                'accepted' => (int) ($journal[$key] ?? 0),
            ];
        }

        return $days;
    }

    /** Coût d'un mois au rythme des 7 derniers jours de la période. */
    private function monthlyPace(array $meta, Carbon $to): ?float
    {
        if (!$meta['ok']) {
            return null;
        }
        $since = $to->copy()->subDays(6)->toDateString();
        $cost = collect($meta['daily'])->filter(fn ($row, $day) => $day >= $since)->sum(fn ($row) => collect($row['categories'] ?? [])->sum('cost'));

        return $cost / 7 * 30;
    }

    private function events(Carbon $from, Carbon $to): array
    {
        return DB::table('notification_logs')->where('channel', 'whatsapp')->whereBetween('created_at', [$from, $to])
            ->selectRaw('event, sum(case when success then 1 else 0 end) as ok, sum(case when success then 0 else 1 end) as ko')
            ->groupBy('event')->get()
            ->map(fn ($r) => ['label' => self::EVENTS[$r->event] ?? $r->event, 'ok' => (int) $r->ok, 'ko' => (int) $r->ko])
            ->sortByDesc('ok')->values()->all();
    }

    private function alerts(Carbon $from, Carbon $to): array
    {
        return OpsAlert::where('channel', 'whatsapp')->whereBetween('created_at', [$from, $to])
            ->selectRaw('type, status, count(*) as n')->groupBy('type', 'status')->get()->groupBy('type')
            ->map(fn ($rows, $type) => [
                'label' => self::ALERT_TYPES[$type] ?? $type,
                'sent' => (int) $rows->where('status', 'sent')->sum('n'),
                'skipped' => (int) $rows->where('status', 'skipped')->sum('n'),
                'failed' => (int) $rows->where('status', 'failed')->sum('n'),
            ])->sortByDesc('sent')->values()->all();
    }
}
