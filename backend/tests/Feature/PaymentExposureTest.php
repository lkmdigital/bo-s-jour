<?php

namespace Tests\Feature;

use App\Models\Booking;
use App\Models\Payment;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Config;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Mail;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

/**
 * Le numéro d'un paiement se devine (1, 2, 3…) : sans connexion ni jeton de réservation, il ne doit rien
 * apprendre sur personne, ni permettre d'agir sur le paiement d'autrui (constaté le 2026-11-26).
 */
class PaymentExposureTest extends TestCase
{
    use RefreshDatabase;

    private const SECRETS = ['payeur@example.com', '+2250700000002', '12 rue des Jardins', 'Personne Payeuse', 'https://pay.example/secret'];

    protected function setUp(): void
    {
        parent::setUp();
        Config::set('services.malia_pay.api_key', 'sk_test_fake');
        Config::set('services.malia_pay.require_signature', false);
        Mail::fake();
        Http::fake(['*' => Http::response(['status' => 'pending'], 200)]);
    }

    private function payment(array $booking = [], string $status = 'pending'): Payment
    {
        $payer = User::factory()->create([
            'email' => 'payeur' . (User::where('email', 'payeur@example.com')->exists() ? uniqid() : '') . '@example.com',
            'name' => 'Personne Payeuse', 'phone' => '+2250700000002', 'address_line1' => '12 rue des Jardins',
        ]);
        $reservation = Booking::factory()->for($payer)->create($booking + ['status' => 'pending', 'payment_status' => 'pending', 'total_price' => 40000]);

        return Payment::create([
            'booking_id' => $reservation->id, 'user_id' => $payer->id, 'amount' => 40000, 'status' => $status, 'purpose' => 'full',
            'payment_method' => 'wave-ci', 'payment_reference' => 'REF-' . uniqid(), 'transaction_id' => 'TX-' . uniqid(),
            'payment_data' => ['payment_link' => 'https://pay.example/secret'],
        ]);
    }

    private function assertRevealsNothing(string $content): void
    {
        foreach (self::SECRETS as $secret) {
            $this->assertStringNotContainsString($secret, str_replace('\/', '/', $content), "La réponse révèle « {$secret} »");
        }
    }

    public function test_a_visitor_only_learns_the_status_of_a_payment(): void
    {
        $payment = $this->payment();

        $response = $this->getJson("/api/payments/{$payment->id}")->assertOk()
            ->assertExactJson(['id' => $payment->id, 'status' => 'pending']);

        $this->assertRevealsNothing($response->getContent());
    }

    public function test_the_traveller_keeps_the_details_and_another_account_gets_nothing(): void
    {
        $payment = $this->payment();

        Sanctum::actingAs($payment->user);
        $this->getJson("/api/payments/{$payment->id}")->assertOk()->assertJsonPath('booking.id', $payment->booking_id);

        Sanctum::actingAs(User::factory()->create(['role' => 'user']));
        $this->getJson("/api/payments/{$payment->id}")->assertForbidden();
        $this->postJson("/api/payments/{$payment->id}/process")->assertForbidden();
    }

    public function test_a_visitor_cannot_use_a_payment_without_the_token_of_its_booking(): void
    {
        $payment = $this->payment();
        $other = $this->payment();
        $url = "/api/payments/{$payment->id}/process";

        foreach ([[], ['booking_token' => 'jeton-invente'], ['booking_token' => (string) $payment->booking_id], ['booking_token' => $other->booking->access_token]] as $body) {
            $this->assertRevealsNothing($this->postJson($url, $body)->assertNotFound()->getContent());
        }
        $this->postJson($url, ['booking_token' => ['tableau']])->assertStatus(422);

        Http::assertNothingSent();
    }

    public function test_a_visitor_holding_the_booking_token_gets_the_gateway_link_and_nothing_else(): void
    {
        $payment = $this->payment();

        $response = $this->postJson("/api/payments/{$payment->id}/process", ['booking_token' => $payment->booking->access_token])
            ->assertOk()
            ->assertJsonPath('link', 'https://pay.example/secret')
            ->assertJsonPath('payment', ['id' => $payment->id, 'status' => 'pending']);

        $this->assertStringNotContainsString('payeur', $response->getContent());
        $this->assertStringNotContainsString('+2250700000002', $response->getContent());
    }

    public function test_a_paid_booking_link_does_not_show_the_account_behind_it(): void
    {
        $payment = $this->payment(['status' => 'confirmed', 'payment_status' => 'paid', 'amount_paid' => 40000], 'completed');

        $response = $this->postJson("/api/bookings/{$payment->booking->access_token}/payment/initiate", ['payment_method' => 'wave-ci'])
            ->assertStatus(400);

        $response->assertJsonMissingPath('booking.user');
        $this->assertRevealsNothing($response->getContent());
    }

    public function test_the_gateway_notification_reply_does_not_echo_the_payment(): void
    {
        $payment = $this->payment();

        $response = $this->postJson('/api/payments/webhook', ['reference' => $payment->payment_reference, 'status' => 'processing'])
            ->assertOk()
            ->assertJsonPath('payment', ['id' => $payment->id, 'status' => 'pending']);

        $this->assertRevealsNothing($response->getContent());
    }

    public function test_a_review_left_from_the_emailed_link_does_not_return_the_account(): void
    {
        $payment = $this->payment(['status' => 'confirmed', 'check_in' => now()->subDays(4), 'check_out' => now()->subDays(2)], 'completed');
        $token = str_repeat('a', 64);
        $payment->booking->update(['review_token' => $token]);

        $response = $this->postJson('/api/reviews/submit-by-token', ['token' => $token, 'rating' => 4, 'comment' => 'Un séjour très agréable.'])
            ->assertCreated()
            ->assertJsonPath('review.user.name', 'Personne Payeuse');

        $response->assertJsonMissingPath('review.user.email')->assertJsonMissingPath('review.user.phone');
        $this->assertStringNotContainsString('+2250700000002', $response->getContent());
    }
}
