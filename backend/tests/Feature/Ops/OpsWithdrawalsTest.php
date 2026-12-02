<?php

namespace Tests\Feature\Ops;

use App\Models\Accommodation;
use App\Models\Booking;
use App\Models\Commission;
use App\Models\Payment;
use App\Models\User;
use App\Models\WithdrawalRequest;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Mail;
use Tests\TestCase;

/** Page « Reversements » d'Ops : les demandes sont visibles et traitables, et les blocages des partenaires expliqués. */
class OpsWithdrawalsTest extends TestCase
{
    use RefreshDatabase;

    private User $admin;

    protected function setUp(): void
    {
        parent::setUp();
        Http::fake();
        config(['mail.default' => 'array']);
        $this->admin = User::factory()->create(['role' => 'admin']);
    }

    private function partner(string $name, bool $bank, bool $released, int $total = 100000, array $user = []): User
    {
        $host = User::factory()->create($user + ['role' => 'host', 'name' => $name] + ($bank ? ['bank_name' => 'Banque Essai', 'bank_account_holder' => $name, 'bank_account_number' => 'CI-0001-' . strlen($name)] : []));
        $accommodation = Accommodation::factory()->create(['host_id' => $host->id]);
        $booking = Booking::factory()->create(['accommodation_id' => $accommodation->id, 'status' => 'confirmed', 'payment_status' => 'paid', 'total_price' => $total]);
        $payment = Payment::create(['booking_id' => $booking->id, 'user_id' => $booking->user_id, 'amount' => $total, 'status' => 'completed', 'purpose' => 'full', 'payment_method' => 'wave-ci', 'payment_reference' => 'R' . $booking->id]);
        Commission::create(['booking_id' => $booking->id, 'payment_id' => $payment->id, 'host_id' => $host->id, 'booking_amount' => $total, 'commission_rate' => 10, 'commission_amount' => $total / 10, 'host_amount' => $total * 0.9, 'status' => 'pending', 'released_at' => $released ? now() : null]);

        return $host;
    }

    public function test_only_administrators_see_the_page(): void
    {
        $this->get('/ops/reversements')->assertRedirect('/ops/login');
        $this->actingAs(User::factory()->create(['role' => 'host']), 'web')->get('/ops/reversements')->assertRedirect('/ops/login');
    }

    public function test_each_partner_blockage_is_explained_even_without_any_request(): void
    {
        $this->partner('Sans Banque', bank: false, released: true);
        $this->partner('Arrivee Attendue', bank: true, released: false);
        $this->partner('Pret', bank: true, released: true);
        $this->partner('Compte De Supervision', true, true, 100000, ['email' => 'monitor-partenaire@monitor.bosejour.invalid']);

        $this->actingAs($this->admin, 'web')->get('/ops/reversements')->assertOk()
            ->assertSee('Aucune demande enregistrée')
            ->assertSee('Coordonnées bancaires manquantes')->assertSee('Arrivée(s) à valider')->assertSee('Peut demander son reversement')
            ->assertDontSee('Compte De Supervision');
    }

    public function test_a_request_can_be_approved_or_rejected_from_ops(): void
    {
        $host = $this->partner('Demandeur', bank: true, released: true);
        $first = WithdrawalRequest::create(['host_id' => $host->id, 'amount' => 40000, 'status' => 'pending', 'host_note' => 'Merci']);
        $second = WithdrawalRequest::create(['host_id' => $host->id, 'amount' => 10000, 'status' => 'pending']);

        $this->actingAs($this->admin, 'web')->get('/ops/reversements')->assertOk()->assertSee('40 000 FCFA')->assertSee('Banque Essai')->assertSee('CI-0001-9')->assertSee('Valider le reversement');

        $this->actingAs($this->admin, 'web')->post("/ops/reversements/{$first->id}/valider", ['reference' => 'VIR-123'])->assertRedirect('/ops/reversements')->assertSessionHas('ops_success');
        $this->assertSame(['approved', 'VIR-123', $this->admin->id], [$first->fresh()->status, $first->fresh()->payment_reference, $first->fresh()->processed_by]);
        $this->assertSame(40000.0, (float) Commission::sum('paid_amount'));

        $this->actingAs($this->admin, 'web')->post("/ops/reversements/{$first->id}/valider")->assertSessionHas('ops_error');
        $this->assertSame(40000.0, (float) Commission::sum('paid_amount'), 'une seconde validation n\'impute rien');

        $this->actingAs($this->admin, 'web')->post("/ops/reversements/{$second->id}/refuser", [])->assertSessionHasErrors('note');
        $this->actingAs($this->admin, 'web')->post("/ops/reversements/{$second->id}/refuser", ['note' => 'RIB illisible'])->assertSessionHas('ops_success');
        $this->assertSame('rejected', $second->fresh()->status);
    }
}
