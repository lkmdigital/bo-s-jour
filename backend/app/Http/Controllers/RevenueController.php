<?php

namespace App\Http\Controllers;

use App\Models\Commission;
use App\Models\Booking;
use App\Models\Setting;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Carbon\Carbon;
use Symfony\Component\HttpFoundation\StreamedResponse;

class RevenueController extends Controller
{
    /**
     * Obtenir les revenus de l'admin (commissions)
     */
    public function adminRevenue(Request $request)
    {
        if (!$request->user()->isAdmin()) {
            return response()->json(['message' => 'Forbidden'], 403);
        }

        $query = Commission::with(['booking.accommodation', 'host', 'payment']);

        // Filtres
        if ($request->has('status')) {
            $query->where('status', $request->status);
        }

        if ($request->has('from_date')) {
            $query->whereDate('created_at', '>=', $request->from_date);
        }

        if ($request->has('to_date')) {
            $query->whereDate('created_at', '<=', $request->to_date);
        }

        // Retour client 2026-09-18 : les statistiques (et pas seulement la
        // liste) suivent la période from_date/to_date. Les indicateurs "du
        // jour / 7 jours / mois" se calculent à la fin de la période
        // (aujourd'hui sans filtre).
        $inPeriod = function ($q) use ($request) {
            if ($request->has('from_date')) {
                $q->whereDate('created_at', '>=', $request->from_date);
            }
            if ($request->has('to_date')) {
                $q->whereDate('created_at', '<=', $request->to_date);
            }
            return $q;
        };
        $refDate = $request->filled('to_date') ? Carbon::parse($request->to_date) : Carbon::now();

        // Statistiques globales
        $totalCommissions = $inPeriod(Commission::notCancelled())->sum('commission_amount');
        $paidCommissions = $inPeriod(Commission::where('status', 'paid'))->sum('commission_amount');
        $pendingCommissions = $inPeriod(Commission::where('status', 'pending'))->sum('commission_amount');
        $totalBookings = $inPeriod(Commission::notCancelled())->count();

        // Revenus journaliers (jour de référence)
        $dailyCommissions = Commission::notCancelled()->whereDate('created_at', $refDate->toDateString())
            ->sum('commission_amount');
        $dailyBookings = Commission::notCancelled()->whereDate('created_at', $refDate->toDateString())
            ->count();

        // Revenus hebdomadaires (7 jours se terminant au jour de référence)
        $weeklyCommissions = Commission::notCancelled()->whereDate('created_at', '>', $refDate->copy()->subDays(7)->toDateString())
            ->whereDate('created_at', '<=', $refDate->toDateString())
            ->sum('commission_amount');
        $weeklyBookings = Commission::notCancelled()->whereDate('created_at', '>', $refDate->copy()->subDays(7)->toDateString())
            ->whereDate('created_at', '<=', $refDate->toDateString())
            ->count();

        // Revenus mensuels (mois du jour de référence)
        $monthlyCommissions = Commission::notCancelled()->whereMonth('created_at', $refDate->month)
            ->whereYear('created_at', $refDate->year)
            ->sum('commission_amount');
        $monthlyBookings = Commission::notCancelled()->whereMonth('created_at', $refDate->month)
            ->whereYear('created_at', $refDate->year)
            ->count();

        // Revenus par période (tendance mensuelle)
        $monthlyRevenue = $inPeriod(Commission::notCancelled())->select(
            DB::raw('YEAR(created_at) as year'),
            DB::raw('MONTH(created_at) as month'),
            DB::raw('SUM(commission_amount) as total'),
            DB::raw('COUNT(*) as bookings')
        )
        ->groupBy('year', 'month')
        ->orderBy('year', 'desc')
        ->orderBy('month', 'desc')
        ->limit(12)
        ->get();

        // Liste des commissions
        $commissions = $query->orderBy('created_at', 'desc')->paginate(20);

        return response()->json([
            'statistics' => [
                'total_commissions' => (float) $totalCommissions,
                'paid_commissions' => (float) $paidCommissions,
                'pending_commissions' => (float) $pendingCommissions,
                'total_bookings' => $totalBookings,
                'daily_commissions' => (float) $dailyCommissions,
                'daily_bookings' => $dailyBookings,
                'weekly_commissions' => (float) $weeklyCommissions,
                'weekly_bookings' => $weeklyBookings,
                'monthly_commissions' => (float) $monthlyCommissions,
                'monthly_bookings' => $monthlyBookings,
            ],
            'monthly_revenue' => $monthlyRevenue,
            'commissions' => $commissions,
        ]);
    }

    /**
     * Export CSV des commissions filtrées (compatible Excel).
     */
    public function exportCommissionsCsv(Request $request): StreamedResponse
    {
        if (!$request->user()->isAdmin()) {
            abort(403);
        }

        $query = Commission::with(['booking.accommodation', 'host']);

        if ($request->has('status')) {
            $query->where('status', $request->status);
        }
        if ($request->has('from_date')) {
            $query->whereDate('created_at', '>=', $request->from_date);
        }
        if ($request->has('to_date')) {
            $query->whereDate('created_at', '<=', $request->to_date);
        }

        $commissions = $query->orderByDesc('created_at')->get();
        $filename = 'commissions-' . now()->format('Y-m-d') . '.csv';

        return response()->streamDownload(function () use ($commissions) {
            $out = fopen('php://output', 'w');
            fwrite($out, chr(0xEF) . chr(0xBB) . chr(0xBF));
            fputcsv($out, ['Date', 'Établissement', 'Partenaire', 'Montant réservation (FCFA)', 'Commission (FCFA)', 'Montant partenaire (FCFA)', 'Statut']);
            foreach ($commissions as $c) {
                fputcsv($out, [
                    optional($c->created_at)->format('Y-m-d H:i'),
                    $c->booking->accommodation->name ?? '',
                    $c->host->name ?? '',
                    $c->booking_amount,
                    $c->commission_amount,
                    $c->host_amount,
                    $c->status,
                ]);
            }
            fclose($out);
        }, $filename, ['Content-Type' => 'text/csv; charset=UTF-8']);
    }

    /**
     * Obtenir les revenus de l'hôte
     */
    public function hostRevenue(Request $request)
    {
        if (!$request->user()->isHost()) {
            return response()->json(['message' => 'Forbidden'], 403);
        }

        $hostId = $request->user()->hostScopeId();

        $query = Commission::with(['booking.accommodation', 'payment'])
            ->where('host_id', $hostId);

        // Filtres
        if ($request->has('status')) {
            $query->where('status', $request->status);
        }

        if ($request->has('from_date')) {
            $query->whereDate('created_at', '>=', $request->from_date);
        }

        if ($request->has('to_date')) {
            $query->whereDate('created_at', '<=', $request->to_date);
        }

        $inPeriod = function ($q) use ($request) {
            if ($request->has('from_date')) {
                $q->whereDate('created_at', '>=', $request->from_date);
            }
            if ($request->has('to_date')) {
                $q->whereDate('created_at', '<=', $request->to_date);
            }
            return $q;
        };

        // Statistiques globales (retour client 2026-09-18 : suivent la période ;
        // le solde disponible pour retrait et les montants en attente de
        // check-in restent des SOLDES à l'instant T, jamais filtrés)
        // Solde disponible pour retrait = commissions dont le séjour a commencé (released_at) et pas encore versées
        // Un reversement peut être partiel : « payé » additionne ce qui a été versé, « en attente » ce qui reste.
        $availableBalance = Commission::sumRemaining(Commission::where('host_id', $hostId)->whereNotNull('released_at'));
        $totalRevenue = $inPeriod(Commission::notCancelled()->where('host_id', $hostId))->sum('host_amount');
        $paidRevenue = $inPeriod(Commission::notCancelled()->where('host_id', $hostId))->sum('paid_amount');
        $pendingRevenue = Commission::sumRemaining($inPeriod(Commission::where('host_id', $hostId)));
        $awaitingCheckin = Commission::sumRemaining(Commission::where('host_id', $hostId)->whereNull('released_at'));
        $totalBookings = $inPeriod(Commission::notCancelled()->where('host_id', $hostId))->count();

        // Revenus par période
        $monthlyRevenue = $inPeriod(Commission::notCancelled())->select(
            DB::raw('YEAR(created_at) as year'),
            DB::raw('MONTH(created_at) as month'),
            DB::raw('SUM(host_amount) as total')
        )
        ->where('host_id', $hostId)
        ->groupBy('year', 'month')
        ->orderBy('year', 'desc')
        ->orderBy('month', 'desc')
        ->limit(12)
        ->get();

        // Liste des revenus
        $revenues = $query->orderBy('created_at', 'desc')->paginate(20);

        return response()->json([
            'statistics' => [
                'total_revenue' => (float) $totalRevenue,
                'available_balance' => $availableBalance,
                'awaiting_checkin' => $awaitingCheckin,
                'paid_revenue' => (float) $paidRevenue,
                'pending_revenue' => (float) $pendingRevenue,
                'total_bookings' => $totalBookings,
            ],
            'monthly_revenue' => $monthlyRevenue,
            'revenues' => $revenues,
        ]);
    }

    /**
     * Mettre à jour le taux de commission (admin uniquement)
     */
    public function updateCommissionRate(Request $request)
    {
        if (!$request->user()->isAdmin()) {
            return response()->json(['message' => 'Forbidden'], 403);
        }

        $request->validate([
            'commission_rate' => 'required|numeric|min:8|max:10',
        ]);

        $rate = round((float) $request->commission_rate, 2);
        Setting::set(
            'commission_rate',
            $rate,
            'number',
            'Taux de commission plateforme (8 à 10 %)'
        );

        return response()->json([
            'message' => 'Taux de commission mis à jour',
            'commission_rate' => $rate,
        ]);
    }

    /**
     * Obtenir le taux de commission actuel (borné entre 8 % et 10 %)
     */
    public function getCommissionRate(Request $request)
    {
        $rate = (float) Setting::get('commission_rate', 10.00);
        $rate = max(8.0, min(10.0, $rate));
        return response()->json(['commission_rate' => $rate]);
    }

    /**
     * Marquer une ou plusieurs commissions comme reversées (payées aux hôtels)
     */
    public function markCommissionsPaid(Request $request)
    {
        if (!$request->user()->isAdmin()) {
            return response()->json(['message' => 'Forbidden'], 403);
        }

        $request->validate([
            'commission_ids' => 'required|array',
            'commission_ids.*' => 'integer|exists:commissions,id',
        ]);

        $updated = Commission::whereIn('id', $request->commission_ids)
            ->where('status', 'pending')
            ->update([
                'status' => 'paid',
                'paid_at' => now(),
                'paid_amount' => DB::raw('host_amount'),
            ]);

        return response()->json([
            'message' => $updated . ' commission(s) marquée(s) comme reversée(s).',
            'updated_count' => $updated,
        ]);
    }
    }


