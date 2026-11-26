<?php

namespace Tests\Feature;

use App\Models\Setting;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class AppConfigTest extends TestCase
{
    use RefreshDatabase;

    public function test_the_app_gets_safe_defaults_then_the_admin_values(): void
    {
        $this->getJson('/api/app/config')->assertOk()->assertJson(['min_version' => '1.0.0', 'store_url_ios' => null]);

        Setting::set('mobile_min_version', '1.2.0');

        $this->getJson('/api/app/config')->assertOk()->assertJson(['min_version' => '1.2.0']);
    }
}
