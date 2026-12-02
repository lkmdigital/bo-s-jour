<?php

namespace App\Console\Commands;

use App\Models\Ops\WhatsAppMessage;
use App\Services\Ops\WhatsApp\MessageJournal;
use Illuminate\Console\Command;

/** Reprend dans le journal WhatsApp les envois déjà notés dans les journaux de l'application. Rejouable sans doublon. */
class OpsWhatsAppBackfill extends Command
{
    protected $signature = 'ops:whatsapp-backfill {--path= : dossier des journaux (storage/logs par défaut)} {--dry-run : compter sans écrire}';

    protected $description = 'Supervision : reprend l\'historique des messages WhatsApp à partir des journaux.';

    private const PATTERN = '/^\[(\d{4}-\d\d-\d\d \d\d:\d\d:\d\d)\] \S+: (WhatsApp message accepté par Meta|WhatsApp template send failed|WhatsApp send failed) (\{.*\})/u';

    public function handle(): int
    {
        $files = glob(rtrim($this->option('path') ?: storage_path('logs'), '/') . '/laravel*.log') ?: [];
        $found = ['accepted' => 0, 'rejected' => 0];
        $created = 0;

        foreach ($files as $file) {
            $handle = fopen($file, 'r');
            while (($line = fgets($handle)) !== false) {
                if (!str_contains($line, 'WhatsApp') || !preg_match(self::PATTERN, trim($line), $m)) {
                    continue;
                }
                $context = json_decode($m[3], true);
                if (!is_array($context)) {
                    continue;
                }
                $accepted = $m[2] === 'WhatsApp message accepté par Meta';
                $found[$accepted ? 'accepted' : 'rejected']++;
                if (!$this->option('dry-run') && $this->store($m[1], $accepted, $context)) {
                    $created++;
                }
            }
            fclose($handle);
        }

        $this->info(count($files) . " fichier(s) lu(s) : {$found['accepted']} envois pris en charge par Meta, {$found['rejected']} refusés ; $created ajoutés au journal.");

        return self::SUCCESS;
    }

    private function store(string $time, bool $accepted, array $context): bool
    {
        $template = $context['template'] ?? null;
        $kind = $template || ($context['type'] ?? '') === 'template' ? 'template' : 'text';
        $recipient = MessageJournal::mask($context['to'] ?? null);

        if ($accepted) {
            $wamid = $context['wamid'] ?? null;
            if ($wamid && WhatsAppMessage::where('wamid', $wamid)->exists()) {
                return false;
            }
        } else {
            $wamid = null;
        }

        // Sans identifiant Meta : même seconde, même modèle, même numéro = même envoi.
        if (!$wamid && WhatsAppMessage::where('sent_at', $time)->where('recipient', $recipient)->where('template', $template)->where('status', $accepted ? 'accepted' : 'rejected')->exists()) {
            return false;
        }

        $error = $accepted ? [] : (json_decode((string) ($context['body'] ?? ''), true)['error'] ?? []);
        WhatsAppMessage::create([
            'wamid' => $wamid, 'kind' => $kind, 'template' => $template, 'recipient' => $recipient,
            'status' => $accepted ? 'accepted' : 'rejected',
            'error_code' => $accepted ? null : (string) ($error['code'] ?? $context['status'] ?? 'réseau'),
            'error' => $accepted ? null : (mb_substr((string) ($error['message'] ?? $context['error'] ?? $context['body'] ?? ''), 0, 500) ?: null),
            'source' => 'log', 'sent_at' => $time, 'failed_at' => $accepted ? null : $time,
        ]);

        return true;
    }
}
