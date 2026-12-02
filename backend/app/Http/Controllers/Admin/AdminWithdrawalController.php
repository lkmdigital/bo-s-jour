<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Models\WithdrawalRequest;
use App\Services\CommissionPayoutService;
use App\Services\WithdrawalDecisionService;
use App\Services\WithdrawalNotifier;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Symfony\Component\HttpFoundation\StreamedResponse;

class AdminWithdrawalController extends Controller
{
    public function index(Request $request)
    {
        $items = $this->filteredQuery($request)->paginate($request->get('per_page', 20));
        return response()->json($items);
    }

    /**
     * Export CSV des demandes / reversements filtrés.
     */
    public function exportCsv(Request $request): StreamedResponse
    {
        $withdrawals = $this->filteredQuery($request)->get();
        $filename = 'reversements-' . now()->format('Y-m-d') . '.csv';

        return response()->streamDownload(function () use ($withdrawals) {
            $out = fopen('php://output', 'w');
            fwrite($out, chr(0xEF) . chr(0xBB) . chr(0xBF));
            fputcsv($out, ['Date', 'Partenaire', 'Email', 'Montant (FCFA)', 'Méthode', 'Référence', 'Statut', 'Traité le', 'Note admin']);
            foreach ($withdrawals as $w) {
                fputcsv($out, [
                    optional($w->created_at)->format('Y-m-d H:i'),
                    $w->host->name ?? '',
                    $w->host->email ?? '',
                    $w->amount,
                    $w->payment_method,
                    $w->payment_reference,
                    $w->status,
                    optional($w->processed_at)->format('Y-m-d H:i'),
                    $w->admin_note,
                ]);
            }
            fclose($out);
        }, $filename, ['Content-Type' => 'text/csv; charset=UTF-8']);
    }

    private function filteredQuery(Request $request)
    {
        $query = WithdrawalRequest::with(['host:id,name,email', 'processedBy:id,name'])
            ->orderByRaw("CASE status WHEN 'pending' THEN 0 WHEN 'approved' THEN 1 ELSE 2 END")
            ->orderByDesc('created_at');

        if ($request->has('status')) {
            $query->where('status', $request->status);
        }

        return $query;
    }

    /**
     * Créer un reversement à l'initiative de l'admin (sans attendre une
     * demande de l'hôte). Immédiatement marqué "approuvé".
     */
    public function store(Request $request)
    {
        $validated = $request->validate([
            'host_id' => 'required|exists:users,id',
            'amount' => 'required|numeric|min:1',
            'payment_method' => 'required|string|max:50',
            'payment_reference' => 'nullable|string|max:255',
            'admin_note' => 'nullable|string|max:500',
        ]);

        $host = User::findOrFail($validated['host_id']);
        if (!$host->isHost()) {
            return response()->json(['message' => "Cet utilisateur n'est pas un partenaire."], 422);
        }

        $withdrawal = DB::transaction(function () use ($host, $validated, $request) {
            $withdrawal = WithdrawalRequest::create([
                'host_id' => $host->id,
                'amount' => $validated['amount'],
                'status' => 'approved',
                'payment_method' => $validated['payment_method'],
                'payment_reference' => $validated['payment_reference'] ?? null,
                'admin_note' => $validated['admin_note'] ?? null,
                'processed_at' => now(),
                'processed_by' => $request->user()->id,
            ]);

            // Reversement à l'initiative de l'admin : override volontaire, pas conditionné à la couverture par des
            // parts débloquées (contrairement à approve() ci-dessous) ; ce qui est couvert est tout de même imputé.
            app(CommissionPayoutService::class)->allocate($withdrawal, allowPartial: true);

            return $withdrawal;
        });

        app(WithdrawalNotifier::class)->decided($withdrawal->load('host'));

        return response()->json($withdrawal->load('host'), 201);
    }

    public function approve(Request $request, int $id)
    {
        $request->validate(['admin_note' => 'nullable|string|max:500']);

        return $this->answer(app(WithdrawalDecisionService::class)->approve($id, $request->user()->id, $request->admin_note));
    }

    public function reject(Request $request, int $id)
    {
        $request->validate(['admin_note' => 'nullable|string|max:500']);

        return $this->answer(app(WithdrawalDecisionService::class)->reject($id, $request->user()->id, $request->admin_note));
    }

    private function answer(array $result)
    {
        return $result['error']
            ? response()->json(['message' => $result['error']], 422)
            : response()->json($result['withdrawal']->load('host'));
    }
}
