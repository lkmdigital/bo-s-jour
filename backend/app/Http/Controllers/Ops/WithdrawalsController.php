<?php

namespace App\Http\Controllers\Ops;

use App\Http\Controllers\Controller;
use App\Services\Ops\WithdrawalsReport;
use App\Services\WithdrawalDecisionService;
use Illuminate\Http\Request;

/** Page « Reversements » d'Ops : voir et traiter les demandes des partenaires. Le virement reste fait à la main. */
class WithdrawalsController extends Controller
{
    public function index(Request $request, WithdrawalsReport $report)
    {
        $status = (string) $request->query('status', 'all');

        return view('ops.withdrawals.index', ['r' => $report->build(in_array($status, ['pending', 'approved', 'rejected'], true) ? $status : 'all')]);
    }

    public function approve(Request $request, int $withdrawal, WithdrawalDecisionService $decisions)
    {
        $data = $request->validate(['reference' => 'nullable|string|max:255', 'note' => 'nullable|string|max:500']);

        return $this->back($decisions->approve($withdrawal, auth('web')->id(), $data['note'] ?? null, $data['reference'] ?? null), 'Reversement validé. Le partenaire est prévenu ; le virement reste à effectuer s\'il ne l\'est pas déjà.');
    }

    public function reject(Request $request, int $withdrawal, WithdrawalDecisionService $decisions)
    {
        $data = $request->validate(['note' => 'required|string|max:500'], ['note.required' => 'Indiquez le motif du refus : il est transmis au partenaire.']);

        return $this->back($decisions->reject($withdrawal, auth('web')->id(), $data['note']), 'Demande refusée. Le partenaire est prévenu.');
    }

    private function back(array $result, string $success)
    {
        return redirect()->route('ops.withdrawals.index')->with($result['error'] ? 'ops_error' : 'ops_success', $result['error'] ?: $success);
    }
}
