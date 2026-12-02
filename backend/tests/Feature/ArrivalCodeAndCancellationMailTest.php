<?php

namespace Tests\Feature;

use App\Jobs\SendBookingCancellation;
use App\Mail\HostNewBooking;
use App\Models\Accommodation;
use App\Models\Booking;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Mail\Events\MessageSending;
use Illuminate\Support\Facades\Event;
use Illuminate\Support\Facades\Http;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

/**
 * Le code d'arrivée n'est connu que du voyageur tant que l'arrivée n'est pas enregistrée, et l'e-mail
 * d'annulation lui parvient réellement (constats du 2026-12-02).
 */
class ArrivalCodeAndCancellationMailTest extends TestCase
{
    use RefreshDatabase;

    private const CODE = 'ZQXW7788';

    private User $host;
    private User $traveler;
    private Booking $booking;

    protected function setUp(): void
    {
        parent::setUp();
        Http::fake();
        $this->host = User::factory()->create(['role' => 'host']);
        $this->traveler = User::factory()->create(['role' => 'user', 'email' => 'voyageur@example.com']);
        $accommodation = Accommodation::factory()->create(['host_id' => $this->host->id]);
        $this->booking = Booking::factory()->create([
            'user_id' => $this->traveler->id, 'accommodation_id' => $accommodation->id, 'status' => 'confirmed', 'payment_status' => 'paid',
            'total_price' => 50000, 'amount_paid' => 50000, 'check_in' => now()->subDay(), 'check_out' => now()->addDay(), 'confirmation_code' => self::CODE,
        ]);
    }

    private function seenBy(User $viewer, string $url): string
    {
        Sanctum::actingAs($viewer);
        $response = $this->get($url)->assertOk();

        return $response->baseResponse instanceof \Symfony\Component\HttpFoundation\StreamedResponse ? $response->streamedContent() : $response->getContent();
    }

    public function test_the_partner_does_not_receive_the_code_before_the_arrival(): void
    {
        foreach (['/api/bookings', "/api/bookings/{$this->booking->id}", '/api/bookings/host/overview', '/api/bookings/host/export'] as $url) {
            $content = $this->seenBy($this->host, $url);
            $this->assertStringNotContainsString(self::CODE, $content, "Le partenaire voit le code sur $url");
        }
    }

    public function test_the_traveller_and_the_admin_still_see_it(): void
    {
        $this->assertStringContainsString(self::CODE, $this->seenBy($this->traveler, "/api/bookings/{$this->booking->id}"));
        $this->assertStringContainsString(self::CODE, $this->seenBy(User::factory()->create(['role' => 'admin']), "/api/bookings/{$this->booking->id}"));
    }

    public function test_the_code_typed_by_the_partner_validates_the_arrival_then_becomes_visible(): void
    {
        Sanctum::actingAs($this->host);
        $this->postJson('/api/host/check-in', ['confirmation_code' => self::CODE])->assertOk()->assertJsonPath('booking.confirmation_code', self::CODE);

        $this->assertStringContainsString(self::CODE, $this->seenBy($this->host, "/api/bookings/{$this->booking->id}"));
    }

    public function test_the_new_booking_email_to_the_partner_carries_no_code(): void
    {
        $mail = new HostNewBooking($this->booking->load(['accommodation', 'user']));
        $html = $mail->render();

        $this->assertStringNotContainsString(self::CODE, $html);
        $this->assertStringNotContainsString(self::CODE, (string) $mail->subject);
        $this->assertStringContainsString('demandez au client son code', $html);
    }

    public function test_the_cancellation_email_reaches_the_traveller(): void
    {
        config(['mail.default' => 'array', 'queue.default' => 'sync']);
        $sent = [];
        Event::listen(MessageSending::class, function (MessageSending $event) use (&$sent) {
            $sent[] = ($event->message->getTo()[0] ?? null)?->getAddress();
        });

        (new SendBookingCancellation($this->booking, 'essai'))->handle();

        $this->assertSame(['voyageur@example.com'], $sent);
    }
}
