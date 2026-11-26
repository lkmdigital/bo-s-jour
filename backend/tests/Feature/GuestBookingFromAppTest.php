<?php

namespace Tests\Feature;

use App\Models\Accommodation;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Mail;
use Tests\TestCase;

/** Le contrat de la réservation sans compte tel que l'appli mobile l'utilise : créer, relire et annuler avec le jeton. */
class GuestBookingFromAppTest extends TestCase
{
    use RefreshDatabase;

    public function test_the_app_can_book_read_back_and_cancel_without_an_account(): void
    {
        Mail::fake();
        Http::fake();
        $accommodation = Accommodation::factory()->create(['status' => 'published', 'max_guests' => 4, 'price_per_night' => 20000]);

        $created = $this->postJson('/api/bookings', [
            'accommodation_id' => $accommodation->id,
            'check_in' => now()->addDays(10)->toDateString(),
            'check_out' => now()->addDays(12)->toDateString(),
            'guests' => 2,
            'traveler_type' => 'individual',
            'residence_country' => 'Côte d\'Ivoire',
            'phone' => '+2250707000000',
            'name' => 'Awa N\'Guessan Koné',
            'email' => 'awa@example.com',
            'booked_for_third_party' => false,
        ])->assertCreated()->assertJsonPath('status', 'awaiting_host_confirmation');

        $token = $created->json('access_token');
        $this->assertNotEmpty($token);

        // Le visiteur revoit ses propres coordonnées : c'est cette réservation qui a créé son compte invité.
        $this->getJson("/api/bookings/{$token}")->assertOk()
            ->assertJsonPath('id', $created->json('id'))
            ->assertJsonPath('user.name', 'Awa N\'Guessan Koné')
            ->assertJsonPath('user.phone', '+2250707000000');
        $this->getJson('/api/bookings/' . $created->json('id'))->assertNotFound();

        $this->postJson("/api/bookings/{$token}/guest-cancel", ['email' => 'autre@example.com'])->assertForbidden();
        $this->postJson("/api/bookings/{$token}/guest-cancel", ['email' => 'awa@example.com'])->assertOk();
        $this->getJson("/api/bookings/{$token}")->assertOk()->assertJsonPath('status', 'cancelled');
    }
}
