<?php

namespace Tests\Feature;

use App\Models\Accommodation;
use App\Models\Room;
use App\Models\RoomAvailability;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class HostRoomCalendarTest extends TestCase
{
    use RefreshDatabase;

    /** Un jour fermé par le partenaire doit ressortir fermé dans son calendrier (il ressortait « disponible »). */
    public function test_a_blocked_day_is_shown_as_blocked_in_the_partner_calendar(): void
    {
        $host = User::factory()->create(['role' => 'host']);
        $accommodation = Accommodation::factory()->create(['host_id' => $host->id]);
        $room = Room::create(['accommodation_id' => $accommodation->id, 'name' => 'Chambre standard', 'type' => 'double', 'capacity' => 2, 'price_per_night' => 20000, 'is_active' => true, 'quantity' => 1]);
        $day = now()->addDays(5)->toDateString();
        RoomAvailability::create(['room_id' => $room->id, 'date' => $day, 'status' => 'maintenance']);
        Sanctum::actingAs($host);

        $calendar = $this->getJson("/api/accommodations/{$accommodation->id}/rooms/{$room->id}/calendar?start_date={$day}&end_date=" . now()->addDays(6)->toDateString())
            ->assertOk()->json('calendar');

        $this->assertSame('maintenance', $calendar[0]['status']);
    }
}
