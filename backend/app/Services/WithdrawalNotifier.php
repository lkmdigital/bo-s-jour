<?php

namespace App\Services;

use App\Models\Message;
use App\Models\User;
use App\Models\WithdrawalRequest;
use App\Services\Ops\OpsMail;
use Illuminate\Support\Facades\Log;

/**
 * Prévient les administrateurs d'une demande de reversement, puis le partenaire de la décision (e-mail et messagerie).
 * Un envoi qui échoue ne remet jamais en cause la demande elle-même.
 */
class WithdrawalNotifier
{
    public function requested(WithdrawalRequest $withdrawal): void
    {
        $host = $withdrawal->host;
        $amount = $this->money($withdrawal->amount);
        $name = $host?->name ?: 'Un partenaire';
        $url = rtrim(config('services.frontend_url', 'https://bosejour.ci'), '/') . '/dashboard/admin/paiements';
        $lines = ["$name demande un reversement de $amount."];
        if ($withdrawal->host_note) {
            $lines[] = 'Son message : ' . $withdrawal->host_note;
        }
        $lines[] = 'La demande attend votre validation. Le virement reste à effectuer par vos soins.';

        $admins = User::where('role', 'admin')->where('email', 'not like', '%@monitor.bosejour.invalid')->get();
        foreach ($admins as $admin) {
            $this->mail($admin->email, "Demande de reversement : $amount", 'Demande de reversement', $lines, 'Voir la demande', $url);
        }
    }

    public function decided(WithdrawalRequest $withdrawal): void
    {
        $host = $withdrawal->host;
        if (!$host) {
            return;
        }
        $amount = $this->money($withdrawal->amount);
        $approved = $withdrawal->status === 'approved';
        $title = $approved ? 'Reversement validé' : 'Reversement refusé';
        $message = $approved
            ? "Votre reversement de $amount est validé. Le virement est effectué par boséjour sur vos coordonnées enregistrées."
            : "Votre demande de reversement de $amount a été refusée.";
        $lines = [$message];
        if ($withdrawal->payment_reference) {
            $lines[] = 'Référence : ' . $withdrawal->payment_reference;
        }
        if ($withdrawal->admin_note) {
            $lines[] = 'Note de boséjour : ' . $withdrawal->admin_note;
        }

        try {
            // Message de la plateforme : il alimente la cloche et la messagerie du partenaire.
            Message::create(['recipient_id' => $host->id, 'sender_id' => null, 'is_from_platform' => true, 'subject' => "$title : $amount", 'body' => implode("\n\n", $lines)]);
        } catch (\Throwable $e) {
            Log::warning('Reversement : message au partenaire impossible', ['withdrawal_id' => $withdrawal->id, 'error' => $e->getMessage()]);
        }
        $url = rtrim(config('services.frontend_url', 'https://bosejour.ci'), '/') . '/dashboard/host/finances?tab=retraits';
        $this->mail($host->email, "$title : $amount", $title, $lines, 'Voir mes finances', $url);
    }

    private function mail(?string $to, string $subject, string $title, array $lines, string $button, string $url): void
    {
        if (!$to) {
            return;
        }
        try {
            $text = implode("\n\n", $lines);
            $html = OpsMail::render([
                'tag' => 'Finances', 'title' => $title, 'content' => OpsMail::textToHtml($text), 'headerLabel' => 'Reversements',
                'preheader' => $lines[0], 'button' => ['label' => $button, 'url' => $url], 'footer' => 'Message automatique de boséjour.',
            ]);
            OpsMail::send($to, '[boséjour] ' . $subject, $html, $text . "\n\n" . $url);
        } catch (\Throwable $e) {
            Log::warning('Reversement : e-mail non envoyé', ['subject' => $subject, 'error' => $e->getMessage()]);
        }
    }

    private function money(mixed $amount): string
    {
        return number_format((float) $amount, 0, ',', ' ') . ' FCFA';
    }
}
