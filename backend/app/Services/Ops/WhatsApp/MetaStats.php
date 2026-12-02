<?php

namespace App\Services\Ops\WhatsApp;

use App\Models\Setting;
use Carbon\Carbon;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;

/**
 * Statistiques du compte WhatsApp Business lues chez Meta (lecture seule) : volumes envoyés et livrés,
 * coût par jour, catégorie et pays, liste des modèles, et statistiques par modèle si le compte les a activées.
 * Gardées 15 minutes en cache.
 */
class MetaStats
{
    private const API = 'https://graph.facebook.com/v21.0';
    private const CACHE_MINUTES = 15;

    /** @return array{ok:bool,error:?string,currency:string,insights:bool,daily:array,categories:array,countries:array,pricing_types:array,templates:array,template_insights:array,fetched_at:?string} */
    public function fetch(Carbon $from, Carbon $to): array
    {
        $version = (int) Cache::get('ops.whatsapp.version', 0);
        $key = "ops.whatsapp.meta.$version.{$from->toDateString()}.{$to->toDateString()}";
        if ($cached = Cache::get($key)) {
            return $cached;
        }

        try {
            $data = $this->load($from, $to);
        } catch (\Throwable $e) {
            return $this->failure($e->getMessage());
        }
        if ($data['ok']) {
            Cache::put($key, $data, now()->addMinutes(self::CACHE_MINUTES));
        }

        return $data;
    }

    public function refresh(): void
    {
        Cache::forever('ops.whatsapp.version', (int) Cache::get('ops.whatsapp.version', 0) + 1);
    }

    private function load(Carbon $from, Carbon $to): array
    {
        $token = (string) Setting::get('whatsapp_token', '');
        $waba = (string) config('ops.whatsapp_waba_id', '');
        if ($token === '' || $waba === '') {
            return $this->failure('WhatsApp n\'est pas configuré (jeton ou identifiant du compte absent).');
        }
        $get = function (string $url, array $query = []) use ($token) {
            $response = Http::withToken($token)->acceptJson()->timeout(30)->get($url, $query);
            if (!$response->successful()) {
                throw new \RuntimeException('Meta a répondu : ' . mb_substr((string) ($response->json('error.error_user_msg') ?? $response->json('error.message') ?? 'HTTP ' . $response->status()), 0, 200));
            }

            return (array) $response->json();
        };

        $start = $from->copy()->startOfDay()->timestamp;
        $end = max($start + 3600, $to->timestamp);
        $account = $get(self::API . "/$waba", ['fields' => 'currency,is_enabled_for_insights']);
        $pricing = $get(self::API . "/$waba", ['fields' => "pricing_analytics.start($start).end($end).granularity(DAILY).dimensions([\"PRICING_CATEGORY\",\"COUNTRY\",\"PRICING_TYPE\"])"]);
        $volumes = $get(self::API . "/$waba", ['fields' => "analytics.start($start).end($end).granularity(DAY)"]);

        $daily = [];
        $categories = [];
        $countries = [];
        $types = [];
        foreach ((array) data_get($pricing, 'pricing_analytics.data', []) as $block) {
            foreach ((array) ($block['data_points'] ?? []) as $p) {
                $day = gmdate('Y-m-d', (int) $p['start']);
                $category = (string) ($p['pricing_category'] ?? 'AUTRE');
                $volume = (int) ($p['volume'] ?? 0);
                $cost = (float) ($p['cost'] ?? 0);
                $daily[$day]['categories'][$category]['volume'] = ($daily[$day]['categories'][$category]['volume'] ?? 0) + $volume;
                $daily[$day]['categories'][$category]['cost'] = ($daily[$day]['categories'][$category]['cost'] ?? 0) + $cost;
                $categories[$category]['volume'] = ($categories[$category]['volume'] ?? 0) + $volume;
                $categories[$category]['cost'] = ($categories[$category]['cost'] ?? 0) + $cost;
                $country = (string) ($p['country'] ?? '?');
                $countries[$country]['volume'] = ($countries[$country]['volume'] ?? 0) + $volume;
                $countries[$country]['cost'] = ($countries[$country]['cost'] ?? 0) + $cost;
                $type = (string) ($p['pricing_type'] ?? 'REGULAR');
                $types[$type] = ($types[$type] ?? 0) + $volume;
            }
        }
        foreach ((array) data_get($volumes, 'analytics.data_points', []) as $p) {
            $day = gmdate('Y-m-d', (int) $p['start']);
            $daily[$day]['sent'] = ($daily[$day]['sent'] ?? 0) + (int) ($p['sent'] ?? 0);
            $daily[$day]['delivered'] = ($daily[$day]['delivered'] ?? 0) + (int) ($p['delivered'] ?? 0);
        }
        ksort($daily);

        $templates = [];
        $url = self::API . "/$waba/message_templates";
        $query = ['fields' => 'id,name,status,category,previous_category,language,quality_score', 'limit' => 100];
        for ($page = 0; $url && $page < 5; $page++) {
            $list = $get($url, $query);
            $templates = array_merge($templates, (array) ($list['data'] ?? []));
            $url = data_get($list, 'paging.next');
            $query = [];
        }

        $insights = (bool) ($account['is_enabled_for_insights'] ?? false);

        return [
            'ok' => true, 'error' => null,
            'currency' => (string) ($account['currency'] ?? ''),
            'insights' => $insights,
            'daily' => $daily, 'categories' => $categories, 'countries' => $countries, 'pricing_types' => $types,
            'templates' => $templates,
            'template_insights' => $insights ? $this->templateInsights($get, $waba, $templates, $from, $to) : [],
            'fetched_at' => now()->toIso8601String(),
        ];
    }

    /** Chiffres réels par modèle (seulement si « statistiques des modèles » est activé chez Meta ; 90 jours au plus). */
    private function templateInsights(callable $get, string $waba, array $templates, Carbon $from, Carbon $to): array
    {
        $names = array_column($templates, 'name', 'id');
        $start = max($from->copy()->startOfDay()->timestamp, now()->subDays(89)->startOfDay()->timestamp);
        $stats = [];
        try {
            foreach (array_chunk(array_keys($names), 10) as $ids) {
                $result = $get(self::API . "/$waba/template_analytics", [
                    'start' => $start, 'end' => $to->timestamp, 'granularity' => 'DAILY',
                    'template_ids' => '[' . implode(',', $ids) . ']', 'metric_types' => '["SENT","DELIVERED","READ","COST"]', 'limit' => 1000,
                ]);
                foreach ((array) ($result['data'] ?? []) as $block) {
                    foreach ((array) ($block['data_points'] ?? []) as $p) {
                        $name = $names[$p['template_id'] ?? ''] ?? null;
                        if (!$name) {
                            continue;
                        }
                        $stats[$name] ??= ['sent' => 0, 'delivered' => 0, 'read' => 0, 'cost' => 0.0];
                        foreach (['sent', 'delivered', 'read'] as $metric) {
                            $stats[$name][$metric] += (int) ($p[$metric] ?? 0);
                        }
                        foreach ((array) ($p['cost'] ?? []) as $cost) {
                            if (($cost['type'] ?? '') === 'amount_spent') {
                                $stats[$name]['cost'] += (float) ($cost['value'] ?? 0);
                            }
                        }
                    }
                }
            }
        } catch (\Throwable) {
            return []; // le reste de la page reste affiché ; les chiffres par modèle redeviennent des estimations
        }

        return $stats;
    }

    private function failure(string $message): array
    {
        return [
            'ok' => false, 'error' => $message, 'currency' => '', 'insights' => false, 'daily' => [], 'categories' => [],
            'countries' => [], 'pricing_types' => [], 'templates' => [], 'template_insights' => [], 'fetched_at' => null,
        ];
    }
}
