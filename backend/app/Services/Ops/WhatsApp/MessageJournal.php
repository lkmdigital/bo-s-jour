<?php

namespace App\Services\Ops\WhatsApp;

use App\Models\Ops\WhatsAppMessage;
use Carbon\Carbon;
use Illuminate\Support\Facades\Log;

/**
 * Journal des messages WhatsApp. Chaque méthode avale ses erreurs : tenir des statistiques ne doit
 * jamais empêcher un message de partir ni faire échouer le webhook de Meta.
 */
class MessageJournal
{
    /** Ordre des états : un accusé arrivé en retard ne fait jamais reculer un message. */
    private const RANK = ['accepted' => 0, 'sent' => 1, 'delivered' => 2, 'read' => 3];

    public static function mask(?string $number): ?string
    {
        $digits = preg_replace('/\D/', '', (string) $number);

        return $digits === '' ? null : substr($digits, 0, 4) . '…' . substr($digits, -3);
    }

    /** Message pris en charge par Meta (l'envoi réel est confirmé ensuite par le webhook). */
    public function accepted(string $kind, ?string $template, ?string $to, ?string $wamid): void
    {
        $this->safely(fn () => WhatsAppMessage::create([
            'wamid' => $wamid ?: null, 'kind' => $kind, 'template' => $template, 'recipient' => self::mask($to),
            'status' => 'accepted', 'sent_at' => now(),
        ]));
    }

    /** Message refusé par Meta dès l'envoi. */
    public function rejected(string $kind, ?string $template, ?string $to, ?int $httpStatus, ?string $body): void
    {
        $error = json_decode((string) $body, true)['error'] ?? [];

        $this->safely(fn () => WhatsAppMessage::create([
            'kind' => $kind, 'template' => $template, 'recipient' => self::mask($to), 'status' => 'rejected',
            'error_code' => (string) ($error['code'] ?? ($httpStatus ?: 'réseau')),
            'error' => mb_substr((string) ($error['message'] ?? $body), 0, 500),
            'sent_at' => now(), 'failed_at' => now(),
        ]));
    }

    /** Accusé reçu par le webhook de Meta : envoyé, livré, lu ou non livré, avec la catégorie facturée. */
    public function status(array $status): void
    {
        $this->safely(function () use ($status) {
            $wamid = (string) ($status['id'] ?? '');
            $state = (string) ($status['status'] ?? '');
            if ($wamid === '' || !in_array($state, ['sent', 'delivered', 'read', 'failed'], true)) {
                return;
            }
            $at = isset($status['timestamp']) ? Carbon::createFromTimestampUTC((int) $status['timestamp']) : now();

            // Message parti avant la mise en place du journal : on le crée à partir de l'accusé.
            $message = WhatsAppMessage::firstOrNew(['wamid' => $wamid], [
                'kind' => 'template', 'recipient' => self::mask($status['recipient_id'] ?? null),
                'status' => 'accepted', 'source' => 'webhook', 'sent_at' => $at,
            ]);

            if ($state === 'failed') {
                // Un message déjà livré ou lu ne redevient pas « non livré ».
                if (!in_array($message->status, ['delivered', 'read'], true)) {
                    $error = $status['errors'][0] ?? [];
                    $message->status = 'failed';
                    $message->failed_at = $at;
                    $message->error_code = isset($error['code']) ? (string) $error['code'] : null;
                    $message->error = mb_substr((string) ($error['error_data']['details'] ?? $error['title'] ?? $error['message'] ?? ''), 0, 500) ?: null;
                }
            } else {
                if ($state === 'delivered') {
                    $message->delivered_at ??= $at;
                }
                if ($state === 'read') {
                    $message->read_at ??= $at;
                    $message->delivered_at ??= $at;
                }
                if ($message->status === 'failed' ? $state !== 'sent' : self::RANK[$state] > (self::RANK[$message->status] ?? -1)) {
                    $message->status = $state;
                }
            }

            if (isset($status['pricing'])) {
                $message->pricing_category = strtoupper((string) ($status['pricing']['category'] ?? '')) ?: null;
                $message->billable = isset($status['pricing']['billable']) ? (bool) $status['pricing']['billable'] : null;
            }
            $message->save();
        });
    }

    private function safely(callable $write): void
    {
        try {
            $write();
        } catch (\Throwable $e) {
            Log::warning('Journal WhatsApp : écriture impossible', ['error' => mb_substr($e->getMessage(), 0, 300)]);
        }
    }
}
