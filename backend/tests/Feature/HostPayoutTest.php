<?php

namespace Tests\Feature;

use App\Jobs\SendBookingCancellation;
use App\Models\Accommodation;
use App\Models\Booking;
use App\Models\Commission;
use App\Models\Message;
use App\Models\Payment;
use App\Models\User;
use App\Models\WithdrawalRequest;
use App\Services\BookingService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Bus;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Event;
use Illuminate\Support\Facades\Http;
use Illuminate\Mail\Events\MessageSending;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

/**
 * Reversements aux partenaires (constats du 2026-12-02) : un retrait partiel ne consomme que le montant versé,
 * une réservation annulée ne reste pas due, une arrivée se valide même après le séjour, et chacun est prévenu.
 */
class HostPayoutTest extends TestCase
{
    use RefreshDatabase;

    private User $host;
    private User $admin;
    private Accommodation $accommodation;
    /** @var array<int,array{to:string,subject:string,html:string}> */
    private array $mails = [];

    protected function setUp(): void
    {
        parent::setUp();
        Http::fake();
        config(['mail.default' => 'array']);
        Bus::fake([SendBookingCancellation::class]);   // l'e-mail d'annulation n'est pas l'objet de ces tests
        // La tendance mensuelle utilise des fonctions MySQL, absentes de la base de test.
        DB::connection()->getPdo()->sqliteCreateFunction('YEAR', fn ($d) => (int) substr((string) $d, 0, 4), 1);
        DB::connection()->getPdo()->sqliteCreateFunction('MONTH', fn ($d) => (int) substr((string) $d, 5, 2), 1);
        Event::listen(MessageSending::class, function (MessageSending $event) {
            $this->mails[] = ['to' => ($event->message->getTo()[0] ?? null)?->getAddress() ?? '', 'subject' => $event->message->getSubject(), 'html' => (string) $event->message->getHtmlBody()];
        });
        $this->host = User::factory()->create(['role' => 'host', 'name' => 'Partenaire Essai', 'bank_name' => 'B', 'bank_account_holder' => 'H', 'bank_account_number' => '1']);
        $this->admin = User::factory()->create(['role' => 'admin', 'email' => 'admin@example.com']);
        User::factory()->create(['role' => 'admin', 'email' => 'monitor-admin@monitor.bosejour.invalid']);
        $this->accommodation = Accommodation::factory()->create(['host_id' => $this->host->id]);
    }

    private function sale(int $total = 100000, bool $released = true, array $booking = []): Commission
    {
        $b = Booking::factory()->create($booking + ['accommodation_id' => $this->accommodation->id, 'status' => 'confirmed', 'payment_status' => 'paid', 'total_price' => $total, 'amount_paid' => $total, 'check_in' => now()->addDays(20), 'check_out' => now()->addDays(22), 'cancellation_policy_hours_snapshot' => 48]);
        $p = Payment::create(['booking_id' => $b->id, 'user_id' => $b->user_id, 'amount' => $total, 'status' => 'completed', 'purpose' => 'full', 'payment_method' => 'wave-ci', 'payment_reference' => 'R' . $b->id]);

        return Commission::create(['booking_id' => $b->id, 'payment_id' => $p->id, 'host_id' => $this->host->id, 'booking_amount' => $total, 'commission_rate' => 10, 'commission_amount' => $total / 10, 'host_amount' => $total * 0.9, 'status' => 'pending', 'released_at' => $released ? now() : null]);
    }

    private function balance(): float
    {
        Sanctum::actingAs($this->host);

        return (float) $this->getJson('/api/host/withdrawal-requests/balance')->assertOk()->json('available_balance');
    }

    private function ask(int $amount): WithdrawalRequest
    {
        Sanctum::actingAs($this->host);
        $id = $this->postJson('/api/host/withdrawal-requests', ['amount' => $amount])->assertCreated()->assertJsonMissingPath('host')->json('id');

        return WithdrawalRequest::findOrFail($id);
    }

    private function approve(WithdrawalRequest $w): void
    {
        Sanctum::actingAs($this->admin);
        $this->postJson("/api/admin/withdrawal-requests/{$w->id}/approve")->assertOk();
    }

    public function test_a_partial_payout_only_consumes_what_is_paid(): void
    {
        $first = $this->sale(100000);   // 90 000
        $second = $this->sale(50000);   // 45 000

        $this->approve($this->ask(50000));

        $this->assertSame(85000.0, $this->balance());
        $this->assertSame(['pending', 50000.0], [$first->fresh()->status, (float) $first->fresh()->paid_amount]);
        $stats = $this->getJson('/api/revenue/host?from_date=' . now()->subDay()->toDateString())->json('statistics');
        $this->assertEquals([135000, 50000, 85000, 85000], [$stats['total_revenue'], $stats['paid_revenue'], $stats['pending_revenue'], $stats['available_balance']]);

        $this->approve($this->ask(85000));

        $this->assertSame(0.0, $this->balance());
        $this->assertSame(['paid', 'paid'], [$first->fresh()->status, $second->fresh()->status]);
        $this->assertSame(135000.0, (float) Commission::sum('paid_amount'));
    }

    public function test_a_pending_request_reserves_its_amount(): void
    {
        $this->sale(100000);
        $this->ask(60000);

        $this->assertSame(30000.0, $this->balance());
        $this->postJson('/api/host/withdrawal-requests', ['amount' => 40000])->assertStatus(422);
    }

    public function test_admins_are_told_of_a_request_and_the_partner_of_the_decision(): void
    {
        $this->sale(100000);

        $request = $this->ask(20000);
        $this->assertSame(['admin@example.com'], array_column($this->mails, 'to'), 'les administrateurs, pas le compte de supervision');
        $this->assertStringContainsString('20 000 FCFA', $this->mails[0]['subject']);
        $this->assertStringContainsString('Partenaire Essai', $this->mails[0]['html']);
        $this->assertStringNotContainsString("l'espace Ops", html_entity_decode($this->mails[0]['html'], ENT_QUOTES));

        $this->mails = [];
        $this->approve($request);
        $this->assertSame([$this->host->email], array_column($this->mails, 'to'));
        $this->assertStringContainsString('Reversement validé', $this->mails[0]['subject']);

        $this->mails = [];
        $second = $this->ask(10000);
        $this->mails = [];
        Sanctum::actingAs($this->admin);
        $this->postJson("/api/admin/withdrawal-requests/{$second->id}/reject", ['admin_note' => 'RIB à vérifier'])->assertOk();
        $this->assertStringContainsString('Reversement refusé', $this->mails[0]['subject']);
        $this->assertStringContainsString('RIB à vérifier', $this->mails[0]['html']);
        $this->assertSame(2, Message::where('recipient_id', $this->host->id)->where('is_from_platform', true)->count());
    }

    public function test_a_mail_failure_does_not_lose_the_request(): void
    {
        $this->sale(100000);
        Event::listen(MessageSending::class, fn () => throw new \RuntimeException('serveur d\'e-mails injoignable'));

        $this->ask(10000);

        $this->assertSame(1, WithdrawalRequest::count());
    }

    public function test_a_cancelled_booking_with_a_credit_is_no_longer_owed(): void
    {
        $commission = $this->sale(100000, false);

        app(BookingService::class)->cancel($commission->booking, 'essai', $commission->booking->user_id);

        $this->assertSame('cancelled', $commission->fresh()->status);
        Sanctum::actingAs($this->host);
        $stats = $this->getJson('/api/revenue/host')->json('statistics');
        $this->assertEquals([0, 0, 0], [$stats['total_revenue'], $stats['pending_revenue'], $stats['awaiting_checkin']]);
    }

    public function test_a_traveller_cancelling_a_non_refundable_stay_leaves_the_partner_share_due(): void
    {
        $commission = $this->sale(100000, false, ['is_non_refundable' => true]);
        $this->assertTrue($commission->booking->isNonRefundable());

        app(BookingService::class)->cancel($commission->booking, 'essai', $commission->booking->user_id);
        $this->assertSame('pending', $commission->fresh()->status);

        $byHost = $this->sale(60000, false, ['is_non_refundable' => true]);
        app(BookingService::class)->cancel($byHost->booking, 'surbooking', $this->host->id);
        $this->assertSame('cancelled', $byHost->fresh()->status);
    }

    public function test_a_share_already_paid_is_not_erased_by_a_later_cancellation(): void
    {
        $commission = $this->sale(100000);
        $this->approve($this->ask(30000));

        app(BookingService::class)->cancel($commission->booking->fresh(), 'essai', $commission->booking->user_id);

        $this->assertSame(['pending', 30000.0], [$commission->fresh()->status, (float) $commission->fresh()->paid_amount]);
    }

    public function test_the_arrival_can_be_confirmed_after_the_stay_has_ended(): void
    {
        $commission = $this->sale(100000, false, ['check_in' => now()->subDays(19), 'check_out' => now()->subDays(18), 'confirmation_code' => 'ABCD1234']);

        Sanctum::actingAs($this->host);
        $this->postJson('/api/host/check-in', ['confirmation_code' => 'abcd1234'])->assertOk();

        $this->assertNotNull($commission->fresh()->released_at);
        $this->assertSame(90000.0, $this->balance());
    }
}
