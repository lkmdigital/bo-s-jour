<?php

namespace Tests\Feature;

use App\Models\Accommodation;
use App\Models\ContentReport;
use App\Models\Message;
use App\Models\User;
use App\Models\UserBlock;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Mail\Events\MessageSending;
use Illuminate\Support\Facades\Event;
use Illuminate\Support\Facades\Http;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

/** Signalement et blocage dans la messagerie (exigence des boutiques d'applications). */
class MessagingSafetyTest extends TestCase
{
    use RefreshDatabase;

    private User $traveler;
    private User $host;
    private Accommodation $accommodation;
    private Message $received;
    private array $mails = [];

    protected function setUp(): void
    {
        parent::setUp();
        Http::fake();
        config(['mail.default' => 'array']);
        Event::listen(MessageSending::class, function (MessageSending $event) {
            $this->mails[] = ($event->message->getTo()[0] ?? null)?->getAddress();
        });
        $this->traveler = User::factory()->create(['role' => 'user']);
        $this->host = User::factory()->create(['role' => 'host']);
        User::factory()->create(['role' => 'admin', 'email' => 'admin@example.com']);
        User::factory()->create(['role' => 'admin', 'email' => 'm@monitor.bosejour.invalid']);
        $this->accommodation = Accommodation::factory()->create(['host_id' => $this->host->id, 'status' => 'published']);
        $this->received = Message::create(['recipient_id' => $this->traveler->id, 'sender_id' => $this->host->id, 'is_from_platform' => false, 'subject' => 'Bonjour', 'body' => 'Message gênant']);
    }

    public function test_un_message_recu_peut_etre_signale_une_fois_et_les_administrateurs_sont_prevenus(): void
    {
        Sanctum::actingAs($this->traveler);
        $this->postJson("/api/messages/{$this->received->id}/report", ['reason' => 'harassment'])->assertOk();
        $this->postJson("/api/messages/{$this->received->id}/report", ['reason' => 'spam'])->assertOk();

        $this->assertSame(1, ContentReport::count());
        $this->assertSame('Message gênant', ContentReport::first()->content);
        $this->assertSame(['admin@example.com'], $this->mails);
        $this->assertSame(0, UserBlock::count());
    }

    public function test_on_ne_signale_ni_son_propre_message_ni_celui_des_autres(): void
    {
        Sanctum::actingAs($this->host);
        $this->postJson("/api/messages/{$this->received->id}/report", ['reason' => 'spam'])->assertForbidden();
        Sanctum::actingAs(User::factory()->create(['role' => 'user']));
        $this->postJson("/api/messages/{$this->received->id}/report", ['reason' => 'spam'])->assertForbidden();
        $this->postJson('/api/me/blocked-users', ['message_id' => $this->received->id])->assertForbidden();
    }

    public function test_le_blocage_masque_les_messages_et_empeche_les_deux_sens(): void
    {
        Sanctum::actingAs($this->traveler);
        $this->postJson("/api/messages/{$this->received->id}/report", ['reason' => 'scam', 'block' => true])->assertOk();

        $this->assertSame([], $this->getJson('/api/user/inbox')->assertOk()->json('data'));
        $this->assertSame(0, $this->getJson('/api/user/inbox/unread-count')->json('unread_count'));
        $this->assertSame($this->host->id, $this->getJson('/api/me/blocked-users')->json('data.0.user_id'));
        $this->postJson("/api/accommodations/{$this->accommodation->id}/contact", ['body' => 'Encore'])->assertStatus(422);

        Sanctum::actingAs($this->host);
        $this->postJson('/api/host/inbox', ['parent_id' => $this->received->id, 'body' => 'x'])->assertStatus(404);
        $this->postJson('/api/user/inbox', ['parent_id' => $this->received->id, 'body' => 'x'])->assertStatus(422);
        $this->assertSame(1, Message::count());

        Sanctum::actingAs($this->traveler);
        $this->deleteJson("/api/me/blocked-users/{$this->host->id}")->assertOk();
        $this->assertCount(1, $this->getJson('/api/user/inbox')->json('data'));
        $this->postJson("/api/accommodations/{$this->accommodation->id}/contact", ['body' => 'De retour'])->assertCreated();
    }

    public function test_les_messages_de_la_plateforme_ne_se_bloquent_pas(): void
    {
        $platform = Message::create(['recipient_id' => $this->traveler->id, 'is_from_platform' => true, 'subject' => 'Info', 'body' => 'Plateforme']);
        Sanctum::actingAs($this->traveler);
        $this->postJson('/api/me/blocked-users', ['message_id' => $platform->id])->assertForbidden();
    }
}
