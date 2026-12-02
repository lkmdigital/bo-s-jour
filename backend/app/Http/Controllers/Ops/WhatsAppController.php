<?php

namespace App\Http\Controllers\Ops;

use App\Http\Controllers\Controller;
use App\Models\Ops\WhatsAppMessage;
use App\Models\Setting;
use App\Services\Ops\WhatsApp\MetaStats;
use App\Services\Ops\WhatsApp\WhatsAppReport;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\StreamedResponse;

/** Page « WhatsApp » d'Ops : messages envoyés, modèles, livraisons et coûts. */
class WhatsAppController extends Controller
{
    public function index(Request $request, WhatsAppReport $report)
    {
        return view('ops.whatsapp.index', ['r' => $report->build((string) $request->query('period', '30j')), 'periods' => WhatsAppReport::PERIODS]);
    }

    public function refresh(Request $request, MetaStats $meta)
    {
        $meta->refresh();

        return redirect()->route('ops.whatsapp.index', ['period' => $request->input('period', '30j')])->with('ops_success', 'Chiffres relus chez Meta.');
    }

    public function rate(Request $request)
    {
        $data = $request->validate(['rate' => 'required|numeric|min:1|max:2000']);
        Setting::set('ops_whatsapp_fcfa_rate', (string) $data['rate'], 'number', 'Francs CFA pour une unité de la monnaie du compte WhatsApp (page Ops)');

        return redirect()->route('ops.whatsapp.index', ['period' => $request->input('period', '30j')])->with('ops_success', 'Taux de conversion enregistré.');
    }

    /** Journal des messages de la période, au format CSV (ouvrable dans un tableur). */
    public function export(Request $request, WhatsAppReport $report): StreamedResponse
    {
        [$from, $to] = $report->range((string) $request->query('period', '30j'));

        return response()->streamDownload(function () use ($from, $to) {
            $out = fopen('php://output', 'w');
            fwrite($out, "\xEF\xBB\xBF");
            fputcsv($out, ['Date', 'Type', 'Modèle', 'Destinataire (masqué)', 'État', 'Livré le', 'Lu le', 'Catégorie facturée', 'Code erreur', 'Erreur'], ';', '"', '');
            WhatsAppMessage::whereBetween('sent_at', [$from, $to])->orderBy('sent_at')->orderBy('id')->chunk(500, function ($messages) use ($out) {
                foreach ($messages as $m) {
                    $error = (string) $m->error;
                    fputcsv($out, [
                        $m->sent_at?->format('Y-m-d H:i:s'), $m->kind, $m->template, $m->recipient, $m->status,
                        $m->delivered_at?->format('Y-m-d H:i:s'), $m->read_at?->format('Y-m-d H:i:s'), $m->pricing_category, $m->error_code,
                        // Un texte venu de l'extérieur ne doit pas être lu comme une formule par le tableur.
                        preg_match('/^[=+\-@]/', $error) ? "'" . $error : $error,
                    ], ';', '"', '');
                }
            });
            fclose($out);
        }, 'whatsapp-' . $from->format('Ymd') . '-' . $to->format('Ymd') . '.csv', ['Content-Type' => 'text/csv; charset=UTF-8']);
    }
}
