<?php

namespace Tests\Feature\Ops;

use App\Models\Ops\WhatsAppMessage;
use App\Models\Setting;
use App\Models\User;
use App\Services\Ops\WhatsApp\MessageJournal;
use App\Services\Ops\WhatsApp\WhatsAppReport;
use App\Services\WhatsAppService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Tests\TestCase;

/** Page « WhatsApp » d'Ops : journal des envois, accusés de Meta, reprise de l'historique et calcul des coûts. */
class OpsWhatsAppTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Setting::set('whatsapp_enabled', true, 'boolean');
        Setting::set('whatsapp_token', 'jeton-secret-meta');
        Setting::set('whatsapp_phone_id', '111');
        Setting::set('whatsapp_use_templates', true, 'boolean');
        config(['ops.whatsapp_waba_id' => '999', 'ops.whatsapp_fcfa_rate' => 160]);
    }

    private function fakeMeta(bool $insights = false): void
    {
        $day = now()->subDay()->startOfDay()->timestamp;
        Http::fake(function ($request) use ($day, $insights) {
            $url = urldecode($request->url());
            if (str_contains($url, 'pricing_analytics')) {
                return Http::response(['pricing_analytics' => ['data' => [['data_points' => [
                    ['start' => $day, 'country' => 'CI', 'pricing_type' => 'REGULAR', 'pricing_category' => 'MARKETING', 'volume' => 10, 'cost' => 0.8],
                    ['start' => $day, 'country' => 'CI', 'pricing_type' => 'REGULAR', 'pricing_category' => 'UTILITY', 'volume' => 20, 'cost' => 0.3],
                ]]]]]);
            }
            if (str_contains($url, 'fields=analytics')) {
                return Http::response(['analytics' => ['data_points' => [['start' => $day, 'sent' => 32, 'delivered' => 30]]]]);
            }
            if (str_contains($url, 'message_templates')) {
                return Http::response(['data' => [
                    ['id' => '1', 'name' => 'bosejour_alerte_supervision', 'status' => 'APPROVED', 'category' => 'MARKETING', 'previous_category' => 'UTILITY', 'language' => 'fr'],
                    ['id' => '2', 'name' => 'bosejour_rapport_megabo', 'status' => 'APPROVED', 'category' => 'UTILITY', 'language' => 'fr'],
                    ['id' => '3', 'name' => 'bosejour_demande_recue', 'status' => 'APPROVED', 'category' => 'UTILITY', 'language' => 'fr'],
                ]]);
            }
            if (str_contains($url, 'template_analytics')) {
                return Http::response(['data' => [['data_points' => [['template_id' => '1', 'sent' => 12, 'delivered' => 9, 'read' => 4, 'cost' => [['type' => 'amount_spent', 'value' => 0.72]]]]]]]);
            }

            return Http::response(['currency' => 'AED', 'is_enabled_for_insights' => $insights]);
        });
    }

    private function journal(string $template, int $times): void
    {
        for ($i = 0; $i < $times; $i++) {
            app(MessageJournal::class)->accepted('template', $template, '2250709779922', "wamid.$template.$i");
        }
    }

    public function test_each_send_is_recorded_with_a_masked_number(): void
    {
        Http::fake(['*' => Http::sequence()
            ->push(['messages' => [['id' => 'wamid.A']]])
            ->push(['error' => ['code' => 132001, 'message' => 'Template name does not exist']], 404)]);

        $service = app(WhatsAppService::class);
        $this->assertTrue($service->sendTemplate('0709779922', 'bosejour_demande_recue'));
        $this->assertFalse($service->sendTemplate('0709779922', 'bosejour_inconnu'));
        $this->assertTrue($service->sendTemplate('2250000000001', 'bosejour_demande_recue'), 'numéro de test : rien ne part');

        $this->assertSame(2, WhatsAppMessage::count());
        $first = WhatsAppMessage::where('wamid', 'wamid.A')->firstOrFail();
        $this->assertSame(['template', 'bosejour_demande_recue', '2250…922', 'accepted'], [$first->kind, $first->template, $first->recipient, $first->status]);
        $rejected = WhatsAppMessage::where('status', 'rejected')->firstOrFail();
        $this->assertSame('132001', $rejected->error_code);
        $this->assertStringNotContainsString('0709779922', (string) json_encode(WhatsAppMessage::all()));
    }

    public function test_meta_receipts_update_the_message_and_never_move_it_backwards(): void
    {
        app(MessageJournal::class)->accepted('template', 'bosejour_demande_recue', '2250709779922', 'wamid.B');
        $journal = app(MessageJournal::class);

        $journal->status(['id' => 'wamid.B', 'status' => 'read', 'timestamp' => (string) time()]);
        $journal->status(['id' => 'wamid.B', 'status' => 'delivered', 'timestamp' => (string) time(), 'pricing' => ['category' => 'utility', 'billable' => true]]);
        $journal->status(['id' => 'wamid.B', 'status' => 'failed', 'errors' => [['code' => 131049]]]);

        $message = WhatsAppMessage::where('wamid', 'wamid.B')->firstOrFail();
        $this->assertSame('read', $message->status);
        $this->assertSame('UTILITY', $message->pricing_category);
        $this->assertTrue($message->billable);
        $this->assertNotNull($message->delivered_at);

        $journal->status(['id' => 'wamid.C', 'status' => 'failed', 'recipient_id' => '2250102030405', 'errors' => [['code' => 131049, 'title' => 'Non livré pour préserver la qualité']]]);
        $lost = WhatsAppMessage::where('wamid', 'wamid.C')->firstOrFail();
        $this->assertSame(['failed', '131049', 'webhook'], [$lost->status, $lost->error_code, $lost->source]);
    }

    public function test_a_signed_webhook_call_feeds_the_journal(): void
    {
        Setting::set('whatsapp_app_secret', 'secret-app');
        app(MessageJournal::class)->accepted('template', 'bosejour_demande_recue', '2250709779922', 'wamid.D');
        $body = json_encode(['entry' => [['changes' => [['value' => ['statuses' => [['id' => 'wamid.D', 'status' => 'delivered', 'timestamp' => (string) time()]]]]]]]]);

        $this->call('POST', '/api/whatsapp/webhook', [], [], [], ['CONTENT_TYPE' => 'application/json', 'HTTP_X_HUB_SIGNATURE_256' => 'sha256=' . hash_hmac('sha256', $body, 'secret-app')], $body)->assertOk();

        $this->assertSame('delivered', WhatsAppMessage::where('wamid', 'wamid.D')->value('status'));
    }

    public function test_the_history_is_recovered_from_the_logs_without_duplicates(): void
    {
        $dir = sys_get_temp_dir() . '/wa-logs-' . uniqid();
        mkdir($dir);
        file_put_contents("$dir/laravel.log", implode("\n", [
            '[2026-10-27 08:00:01] production.INFO: WhatsApp message accepté par Meta {"type":"template","template":"bosejour_alerte_supervision","to":"2250709779922","wamid":"wamid.L1"} ',
            '[2026-09-24 16:29:40] production.INFO: WhatsApp message accepté par Meta {"type":"text","to":"2250709779922","wamid":"wamid.L2"} ',
            '[2026-10-27 08:00:00] production.WARNING: WhatsApp template send failed {"template":"bosejour_rapport_megabo","status":404,"body":"{\"error\":{\"message\":\"Template name does not exist\",\"code\":132001}}","to":"2250709779922"} ',
            '[2026-10-27 08:00:02] production.INFO: Autre chose sans rapport {"x":1} ',
        ]) . "\n");

        $this->artisan('ops:whatsapp-backfill', ['--path' => $dir, '--dry-run' => true])->assertSuccessful();
        $this->assertSame(0, WhatsAppMessage::count());

        $this->artisan('ops:whatsapp-backfill', ['--path' => $dir])->assertSuccessful();
        $this->artisan('ops:whatsapp-backfill', ['--path' => $dir])->assertSuccessful();

        $this->assertSame(3, WhatsAppMessage::count());
        $this->assertSame('132001', WhatsAppMessage::where('status', 'rejected')->value('error_code'));
        $this->assertSame('2026-10-27 08:00:01', WhatsAppMessage::where('wamid', 'wamid.L1')->first()->sent_at->format('Y-m-d H:i:s'));
        $this->assertSame('text', WhatsAppMessage::where('wamid', 'wamid.L2')->value('kind'));
        array_map('unlink', glob("$dir/*"));
        rmdir($dir);
    }

    public function test_costs_are_split_between_templates_of_the_same_category(): void
    {
        $this->fakeMeta();
        $this->journal('bosejour_alerte_supervision', 16);   // 10 livrés et facturés en marketing
        $this->journal('bosejour_rapport_megabo', 15);       // les deux modèles utilitaires : 20 facturés pour 20 envois
        $this->journal('bosejour_demande_recue', 5);

        $report = app(WhatsAppReport::class)->build('7j');
        $templates = collect($report['templates'])->keyBy('name');

        $this->assertSame(32, $report['totals']['sent']);
        $this->assertSame(30, $report['totals']['delivered']);
        $this->assertEqualsWithDelta(1.1, $report['totals']['cost'], 0.0001);
        $this->assertEqualsWithDelta(0.08, $templates['bosejour_alerte_supervision']['unit'], 0.0001);
        $this->assertEqualsWithDelta(10, $templates['bosejour_alerte_supervision']['est_delivered'], 0.001);
        $this->assertEqualsWithDelta(0.8, $templates['bosejour_alerte_supervision']['est_cost'], 0.0001);
        $this->assertEqualsWithDelta(0.225, $templates['bosejour_rapport_megabo']['est_cost'], 0.0001);
        $this->assertEqualsWithDelta(0.075, $templates['bosejour_demande_recue']['est_cost'], 0.0001);
        $this->assertEqualsWithDelta(0.65, $report['savings'][0]['saving'], 0.0001);   // (0,08 − 0,015) × 10
        $this->assertSame(['Interne', 'Voyageurs'], array_column($report['audiences'], 'name'));
    }

    public function test_real_figures_per_template_are_used_when_meta_provides_them(): void
    {
        $this->fakeMeta(insights: true);
        $this->journal('bosejour_alerte_supervision', 12);

        $alert = collect(app(WhatsAppReport::class)->build('7j')['templates'])->firstWhere('name', 'bosejour_alerte_supervision');

        $this->assertSame(9, $alert['est_delivered']);
        $this->assertEqualsWithDelta(0.72, $alert['est_cost'], 0.0001);
        $this->assertSame(4, $alert['insights']['read']);
    }

    public function test_the_page_is_reserved_to_administrators_and_shows_everything(): void
    {
        $this->fakeMeta();
        $this->journal('bosejour_alerte_supervision', 3);
        $this->get('/ops/whatsapp')->assertRedirect('/ops/login');
        $this->actingAs(User::factory()->create(['role' => 'user']), 'web')->get('/ops/whatsapp')->assertRedirect('/ops/login');

        $admin = User::factory()->create(['role' => 'admin']);
        foreach (array_keys(WhatsAppReport::PERIODS) as $period) {
            $this->actingAs($admin, 'web')->get("/ops/whatsapp?period=$period")->assertOk()
                ->assertSee('bosejour_alerte_supervision')->assertSee('Reclassé')->assertSee('0,0800 AED')->assertSee('1,10')
                ->assertSee('ne sait pas si ses messages arrivent')->assertDontSee('jeton-secret-meta');
        }

        $csv = $this->actingAs($admin, 'web')->get('/ops/whatsapp/export?period=7j')->assertOk()->streamedContent();
        $this->assertStringContainsString('bosejour_alerte_supervision', $csv);
        $this->actingAs($admin, 'web')->post('/ops/whatsapp/taux', ['rate' => 168.5])->assertRedirect();
        $this->assertSame(168.5, app(WhatsAppReport::class)->fcfaRate());
    }

    public function test_the_page_still_works_when_meta_cannot_be_read(): void
    {
        Http::fake(['*' => Http::response(['error' => ['message' => 'Invalid OAuth access token.', 'code' => 190]], 401)]);
        $this->journal('bosejour_demande_recue', 2);

        $this->actingAs(User::factory()->create(['role' => 'admin']), 'web')->get('/ops/whatsapp')->assertOk()
            ->assertSee('Chiffres Meta indisponibles')->assertSee('Invalid OAuth access token')->assertSee('bosejour_demande_recue')->assertDontSee('jeton-secret-meta');
    }
}
