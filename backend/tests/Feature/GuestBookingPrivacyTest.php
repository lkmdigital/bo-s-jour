<?php

namespace Tests\Feature;

use App\Models\Accommodation;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Mail;
use Tests\TestCase;

/**
 * Réservation sans compte avec l'adresse d'une personne déjà inscrite : celui qui connaît seulement l'adresse
 * ne doit rien apprendre d'elle (ni dans la réponse de création, ni sur la page ouverte avec le jeton).
 */
class GuestBookingPrivacyTest extends TestCase
{
    use RefreshDatabase;

    private const SECRETS = ['+2250700000001', 'CI00998877', '12 rue des Jardins', '1990-04-17', 'CI93-0000-SECRET', 'VICTIM-REF'];

    private function victim(): User
    {
        return User::factory()->create([
            'role' => 'user', 'email' => 'victime@example.com', 'name' => 'Personne Inscrite', 'phone' => '+2250700000001',
            'whatsapp' => '+2250700000001', 'id_number' => 'CI00998877', 'address_line1' => '12 rue des Jardins',
            'date_of_birth' => '1990-04-17', 'bank_account_number' => 'CI93-0000-SECRET', 'referral_code' => 'VICTIM-REF',
        ]);
    }

    public function test_a_guest_booking_never_reveals_the_existing_account_behind_the_email(): void
    {
        Mail::fake();
        Http::fake();
        $this->victim();
        $accommodation = Accommodation::factory()->create(['status' => 'published', 'max_guests' => 4, 'price_per_night' => 20000]);

        $response = $this->postJson('/api/bookings', [
            'accommodation_id' => $accommodation->id,
            'check_in' => now()->addDays(10)->toDateString(),
            'check_out' => now()->addDays(12)->toDateString(),
            'guests' => 2,
            'name' => 'Un Curieux',
            'email' => 'victime@example.com',
            'phone' => '+2250102030405',
            'residence_country' => 'Côte d\'Ivoire',
        ])->assertCreated();

        $created = $response->getContent();
        $page = $this->getJson('/api/bookings/' . $response->json('access_token'))->assertOk()->getContent();

        foreach (self::SECRETS as $secret) {
            $this->assertStringNotContainsString($secret, $created, "La réponse de création révèle « {$secret} »");
            $this->assertStringNotContainsString($secret, $page, "La page de la réservation révèle « {$secret} »");
        }
    }
}
