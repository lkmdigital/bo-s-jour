<?php

namespace App\Http\Controllers;

use App\Models\Setting;

/**
 * Réglages lus par l'application mobile au démarrage : version minimale acceptée (mise à jour forcée) et liens des stores.
 */
class AppConfigController extends Controller
{
    public function show()
    {
        return response()->json([
            'min_version' => (string) Setting::get('mobile_min_version', '1.0.0'),
            'latest_version' => (string) Setting::get('mobile_latest_version', '1.0.0'),
            'store_url_ios' => Setting::get('mobile_store_url_ios') ?: null,
            'store_url_android' => Setting::get('mobile_store_url_android') ?: null,
        ]);
    }
}
