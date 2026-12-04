<?php

namespace App\Services;

use App\Models\ContentReport;
use App\Models\Message;
use App\Models\User;
use App\Models\UserBlock;
use App\Services\Ops\OpsMail;
use Illuminate\Support\Facades\Log;

/**
 * Blocage et signalement dans la messagerie. Un collaborateur partenaire agit pour son établissement :
 * les blocages portent sur le compte propriétaire et valent pour toute son équipe.
 */
class MessagingSafety
{
    public static function isBlockedBetween(int $firstUserId, int $secondUserId): bool
    {
        if (!UserBlock::query()->exists()) {
            return false;
        }
        $a = User::find($firstUserId)?->hostScopeId() ?? $firstUserId;
        $b = User::find($secondUserId)?->hostScopeId() ?? $secondUserId;

        return UserBlock::where(fn ($q) => $q->where('blocker_id', $a)->where('blocked_id', $b))
            ->orWhere(fn ($q) => $q->where('blocker_id', $b)->where('blocked_id', $a))
            ->exists();
    }

    /** Identifiants dont les messages sont masqués à cet utilisateur : les comptes qu'il a bloqués et leurs collaborateurs. */
    public static function hiddenSenderIds(User $viewer): array
    {
        $blocked = UserBlock::where('blocker_id', $viewer->hostScopeId())->pluck('blocked_id')->all();

        return $blocked ? array_values(array_unique(array_merge($blocked, User::whereIn('staff_owner_id', $blocked)->pluck('id')->all()))) : [];
    }

    /** L'autre personne d'un message auquel l'utilisateur participe, ou null (message étranger, ou de la plateforme). */
    public static function otherParty(Message $message, User $user): ?User
    {
        if ($message->is_from_platform || !$message->sender_id) {
            return null;
        }
        $mine = array_unique([$user->id, $user->hostScopeId()]);
        if (in_array($message->recipient_id, $mine) && !in_array($message->sender_id, $mine)) {
            return $message->sender;
        }
        if (in_array($message->sender_id, $mine)) {
            return $message->recipient;
        }

        return null;
    }

    public static function block(User $user, User $other): void
    {
        UserBlock::firstOrCreate(['blocker_id' => $user->hostScopeId(), 'blocked_id' => $other->hostScopeId()]);
    }

    /** E-mail aux administrateurs : un signalement doit être examiné rapidement. Un envoi raté n'annule pas le signalement. */
    public static function notifyAdmins(ContentReport $report, User $reporter, User $reported): void
    {
        $lines = [
            "{$reporter->name} ({$reporter->email}) signale un message de {$reported->name} ({$reported->email}).",
            'Motif : ' . (ContentReport::REASONS[$report->reason] ?? $report->reason),
        ];
        if ($report->details) {
            $lines[] = 'Précisions : ' . $report->details;
        }
        $lines[] = 'Message signalé : « ' . $report->content . ' »';
        $lines[] = 'À examiner sous 24 heures ; suspendez le compte si le signalement est fondé.';
        $text = implode("\n\n", $lines);
        $subject = '[boséjour] Message signalé';

        foreach (User::where('role', 'admin')->where('email', 'not like', '%@monitor.bosejour.invalid')->pluck('email') as $email) {
            try {
                $html = OpsMail::render(['tag' => 'Modération', 'title' => 'Message signalé', 'content' => OpsMail::textToHtml($text), 'headerLabel' => 'Messagerie', 'preheader' => $lines[0], 'footer' => 'Message automatique de boséjour.']);
                OpsMail::send($email, $subject, $html, $text);
            } catch (\Throwable $e) {
                Log::warning('Signalement : e-mail non envoyé', ['report_id' => $report->id, 'error' => $e->getMessage()]);
            }
        }
    }
}
