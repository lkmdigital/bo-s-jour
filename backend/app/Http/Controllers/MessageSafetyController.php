<?php

namespace App\Http\Controllers;

use App\Models\ContentReport;
use App\Models\Message;
use App\Models\UserBlock;
use App\Services\MessagingSafety;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class MessageSafetyController extends Controller
{
    public function report(Request $request, int $id)
    {
        $data = $request->validate([
            'reason' => ['required', Rule::in(array_keys(ContentReport::REASONS))],
            'details' => 'nullable|string|max:500',
            'block' => 'sometimes|boolean',
        ]);
        $user = $request->user();
        $message = Message::findOrFail($id);
        $other = MessagingSafety::otherParty($message, $user);
        // On ne signale que ce qu'on a reçu.
        abort_if(!$other || $other->id !== $message->sender_id, 403, 'Accès non autorisé.');

        $report = ContentReport::firstOrCreate(
            ['reporter_id' => $user->id, 'message_id' => $message->id],
            ['reported_user_id' => $other->id, 'reason' => $data['reason'], 'details' => $data['details'] ?? null, 'content' => $message->body],
        );
        if ($report->wasRecentlyCreated) {
            MessagingSafety::notifyAdmins($report, $user, $other);
        }
        if (!empty($data['block']) && !$other->isAdmin()) {
            MessagingSafety::block($user, $other);
        }

        return response()->json(['message' => "Message signalé. L'équipe boséjour l'examine."]);
    }

    public function index(Request $request)
    {
        $blocks = UserBlock::with('blocked:id,name')->where('blocker_id', $request->user()->hostScopeId())->latest()->get();

        return response()->json(['data' => $blocks->map(fn (UserBlock $b) => ['user_id' => $b->blocked_id, 'name' => $b->blocked?->name, 'blocked_at' => $b->created_at])]);
    }

    public function store(Request $request)
    {
        $data = $request->validate(['message_id' => 'required|integer|exists:messages,id']);
        $user = $request->user();
        $other = MessagingSafety::otherParty(Message::findOrFail($data['message_id']), $user);
        abort_if(!$other, 403, 'Accès non autorisé.');
        abort_if($other->isAdmin() || $other->hostScopeId() === $user->hostScopeId(), 422, 'Ce compte ne peut pas être bloqué.');

        MessagingSafety::block($user, $other);

        return response()->json(['message' => 'Utilisateur bloqué. Vous ne recevrez plus ses messages.'], 201);
    }

    public function destroy(Request $request, int $userId)
    {
        UserBlock::where('blocker_id', $request->user()->hostScopeId())->where('blocked_id', $userId)->delete();

        return response()->json(['message' => 'Utilisateur débloqué.']);
    }
}
