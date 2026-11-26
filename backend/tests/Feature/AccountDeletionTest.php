<?php

namespace Tests\Feature;

use App\Models\Accommodation;
use App\Models\Booking;
use App\Models\Favorite;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class AccountDeletionTest extends TestCase
{
    use RefreshDatabase;

    private function traveler(array $attributes = []): User
    {
        return User::factory()->create($attributes + ['role' => 'user', 'password' => Hash::make('Secret-123'), 'status' => 'active']);
    }

    public function test_a_traveler_can_delete_the_account_and_personal_data_is_erased(): void
    {
        Storage::fake('local');
        Storage::disk('local')->put('user-documents/id.png', 'x');
        $user = $this->traveler(['email' => 'ama@example.com', 'phone' => '+2250700000000', 'id_document_recto_path' => 'user-documents/id.png']);
        $past = Booking::factory()->for($user)->create(['status' => 'completed', 'check_in' => now()->subDays(10), 'check_out' => now()->subDays(8)]);
        Favorite::create(['user_id' => $user->id, 'accommodation_id' => $past->accommodation_id]);
        $user->createToken('auth_token');
        Sanctum::actingAs($user);

        $this->deleteJson('/api/me', ['password' => 'Secret-123'])->assertOk();

        $user->refresh();
        $this->assertSame('Compte supprimé', $user->name);
        $this->assertStringEndsWith('@compte-supprime.invalid', $user->email);
        $this->assertNull($user->phone);
        $this->assertNull($user->id_document_recto_path);
        $this->assertNull($user->referral_code);
        $this->assertFalse($user->isActive());
        $this->assertSame(0, $user->tokens()->count());
        $this->assertSame(0, Favorite::where('user_id', $user->id)->count());
        Storage::disk('local')->assertMissing('user-documents/id.png');
        $this->assertDatabaseHas('bookings', ['id' => $past->id, 'user_id' => $user->id]);

        $this->postJson('/api/login', ['email' => 'ama@example.com', 'password' => 'Secret-123'])->assertStatus(422);
    }

    public function test_a_wrong_password_deletes_nothing(): void
    {
        $user = $this->traveler(['email' => 'koffi@example.com']);
        Sanctum::actingAs($user);

        $this->deleteJson('/api/me', ['password' => 'mauvais'])->assertStatus(422)->assertJsonValidationErrors('password');
        $this->assertSame('koffi@example.com', $user->fresh()->email);
    }

    public function test_an_upcoming_stay_blocks_the_deletion(): void
    {
        $user = $this->traveler();
        Booking::factory()->for($user)->create(['status' => 'confirmed', 'check_in' => now()->addDays(3), 'check_out' => now()->addDays(5)]);
        Sanctum::actingAs($user);

        $this->deleteJson('/api/me', ['password' => 'Secret-123'])->assertStatus(422)->assertJsonPath('message', fn ($m) => str_contains($m, 'réservation'));
        $this->assertTrue($user->fresh()->isActive());
    }

    public function test_a_partner_with_establishments_is_sent_to_the_team(): void
    {
        $host = $this->traveler(['role' => 'host']);
        Accommodation::factory()->create(['host_id' => $host->id]);
        Sanctum::actingAs($host);

        $this->deleteJson('/api/me', ['password' => 'Secret-123'])->assertStatus(422);
        $this->assertTrue($host->fresh()->isActive());
    }

    public function test_an_account_created_with_google_confirms_by_typing_the_word(): void
    {
        $user = $this->traveler(['oauth_provider' => 'google', 'google_id' => 'g-1']);
        Sanctum::actingAs($user);

        $this->deleteJson('/api/me', ['confirmation' => 'non'])->assertStatus(422)->assertJsonValidationErrors('confirmation');
        $this->deleteJson('/api/me', ['confirmation' => 'supprimer'])->assertOk();
        $this->assertNull($user->fresh()->google_id);
    }

    public function test_a_visitor_cannot_call_it(): void
    {
        $this->deleteJson('/api/me')->assertUnauthorized();
    }
}
