'use client';

import { useEffect, useState } from 'react';
import { useSearchParams } from 'next/navigation';
import Link from 'next/link';
import api from '@/lib/api';
import LoadingSpinner from '@/components/common/LoadingSpinner';
import Brand from '@/components/common/Brand';
import ErrorDisplay from '@/components/common/ErrorDisplay';
import { formatPrice } from '@/lib/utils';
import DateRangeFilter, { useDefaultDateRange } from '@/components/common/DateRangeFilter';
import { DollarSign, TrendingUp, Calendar, Wallet, Clock, Send, CheckCircle, XCircle, Landmark, Loader2 } from 'lucide-react';
import { format } from 'date-fns';
import { fr } from 'date-fns/locale';

interface Revenue {
  id: number;
  booking_amount: number;
  commission_rate: number;
  commission_amount: number;
  host_amount: number;
  paid_amount?: number;
  status: string;
  created_at: string;
  booking: { id: number; accommodation: { name: string } };
}

interface RevenueData {
  statistics: {
    total_revenue: number;
    available_balance?: number;
    awaiting_checkin?: number;
    paid_revenue: number;
    pending_revenue: number;
    total_bookings: number;
  };
  revenues: { data: Revenue[] };
}

interface WithdrawalRequest {
  id: number;
  amount: number;
  status: 'pending' | 'approved' | 'rejected';
  payment_reference: string | null;
  admin_note: string | null;
  created_at: string;
  processed_at: string | null;
}

const statusConfig = {
  pending: { label: 'En attente', color: 'bg-yellow-100 text-yellow-800 dark:bg-yellow-900/20 dark:text-yellow-400', Icon: Clock },
  approved: { label: 'Approuvée', color: 'bg-green-100 text-green-800 dark:bg-green-900/20 dark:text-green-400', Icon: CheckCircle },
  rejected: { label: 'Refusée', color: 'bg-red-100 text-red-800 dark:bg-red-900/20 dark:text-red-400', Icon: XCircle },
};

export default function HostFinancesPage() {
  const searchParams = useSearchParams();
  const initialTab = searchParams.get('tab') === 'retraits' ? 'retraits' : 'revenus';
  const [tab, setTab] = useState<'revenus' | 'retraits'>(initialTab);

  const [revenueData, setRevenueData] = useState<RevenueData | null>(null);
  const [balance, setBalance] = useState<{ available_balance: number } | null>(null);
  const [requests, setRequests] = useState<WithdrawalRequest[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const defaultRange = useDefaultDateRange(30);
  const [dateRange, setDateRange] = useState(defaultRange);

  const [amount, setAmount] = useState('');
  const [hostNote, setHostNote] = useState('');
  const [submitting, setSubmitting] = useState(false);
  const [submitError, setSubmitError] = useState<string | null>(null);

  const [bankName, setBankName] = useState('');
  const [bankHolder, setBankHolder] = useState('');
  const [bankNumber, setBankNumber] = useState('');
  const [bankSaving, setBankSaving] = useState(false);
  const [bankSaved, setBankSaved] = useState(false);
  const [bankLoaded, setBankLoaded] = useState(false);
  const hasBankDetails = !!(bankName.trim() && bankHolder.trim() && bankNumber.trim());

  const fetchAll = async () => {
    try {
      setLoading(true);
      setError(null);
      const [revenueRes, balanceRes, requestsRes, profileRes] = await Promise.all([
        api.get('/revenue/host', { params: { from_date: dateRange.from, to_date: dateRange.to } }),
        api.get('/host/withdrawal-requests/balance'),
        api.get('/host/withdrawal-requests'),
        api.get('/host/profile'),
      ]);
      setRevenueData(revenueRes.data);
      setBalance(balanceRes.data);
      setRequests(Array.isArray(requestsRes.data?.data) ? requestsRes.data.data : requestsRes.data ?? []);
      const u = profileRes.data?.user;
      if (u) {
        setBankName(u.bank_name || '');
        setBankHolder(u.bank_account_holder || '');
        setBankNumber(u.bank_account_number || '');
      }
      setBankLoaded(true);
    } catch (err: any) {
      setError(err.response?.data?.message || 'Erreur lors du chargement des données financières');
    } finally {
      setLoading(false);
    }
  };

  const saveBankDetails = async (e: React.FormEvent) => {
    e.preventDefault();
    setBankSaving(true);
    setBankSaved(false);
    try {
      await api.post('/host/profile', {
        bank_name: bankName.trim(),
        bank_account_holder: bankHolder.trim(),
        bank_account_number: bankNumber.trim(),
      });
      setBankSaved(true);
      setTimeout(() => setBankSaved(false), 3000);
    } catch (err: any) {
      setSubmitError(err.response?.data?.message || "Erreur lors de l'enregistrement des coordonnées bancaires");
    } finally {
      setBankSaving(false);
    }
  };

  useEffect(() => {
    fetchAll();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [dateRange.from, dateRange.to]);

  const available = balance?.available_balance ?? 0;

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    const num = parseInt(amount.replace(/\s/g, ''), 10);
    if (isNaN(num) || num <= 0) {
      setSubmitError('Montant invalide');
      return;
    }
    if (num > available) {
      setSubmitError('Le montant ne peut pas dépasser le solde disponible');
      return;
    }
    setSubmitting(true);
    setSubmitError(null);
    try {
      await api.post('/host/withdrawal-requests', { amount: num, host_note: hostNote.trim() || undefined });
      setAmount('');
      setHostNote('');
      await fetchAll();
    } catch (err: any) {
      setSubmitError(err.response?.data?.message || 'Erreur lors de la demande');
    } finally {
      setSubmitting(false);
    }
  };

  if (loading) {
    return (
      <div className="py-16">
        <LoadingSpinner />
      </div>
    );
  }

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-start justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-gray-900 dark:text-white">Finances</h1>
          <p className="text-gray-500 dark:text-gray-400 mt-1">Revenus, commissions et demandes de retrait</p>
        </div>
        {tab === 'revenus' && (
          <DateRangeFilter
            from={dateRange.from}
            to={dateRange.to}
            onRangeChange={(from, to) => setDateRange({ from, to })}
            onReset={() => setDateRange(defaultRange)}
            label="Période"
          />
        )}
      </div>

      {error && <ErrorDisplay error={error} onDismiss={() => setError(null)} />}

      <div className="flex gap-2 border-b border-gray-200 dark:border-gray-700">
        {(['revenus', 'retraits'] as const).map((t) => (
          <button
            key={t}
            onClick={() => setTab(t)}
            className={`px-4 py-2 text-sm font-semibold border-b-2 -mb-px transition-colors ${
              tab === t
                ? 'border-bosejour-red text-bosejour-red'
                : 'border-transparent text-gray-500 hover:text-gray-700 dark:text-gray-400'
            }`}
          >
            {t === 'revenus' ? 'Revenus' : 'Demandes de retrait'}
          </button>
        ))}
      </div>

      {tab === 'revenus' && revenueData && (
        <>
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
            <div className="bg-white dark:bg-gray-800 rounded-xl border border-gray-100 dark:border-gray-700 p-5">
              <div className="flex items-center justify-between">
                <div>
                  <p className="text-sm text-gray-500 dark:text-gray-400 mb-1">Revenus nets</p>
                  <p className="text-2xl font-bold text-bosejour-red">{formatPrice(revenueData.statistics.total_revenue)} FCFA</p>
                  <p className="text-xs text-gray-400 mt-1">Sur la période, commission <Brand /> déduite</p>
                </div>
                <DollarSign className="w-8 h-8 text-bosejour-red opacity-50" />
              </div>
            </div>
            <div className="bg-white dark:bg-gray-800 rounded-xl border border-gray-100 dark:border-gray-700 p-5">
              <div className="flex items-center justify-between">
                <div>
                  <p className="text-sm text-gray-500 dark:text-gray-400 mb-1">Déjà reversés</p>
                  <p className="text-2xl font-bold text-green-600">{formatPrice(revenueData.statistics.paid_revenue)} FCFA</p>
                  <p className="text-xs text-gray-400 mt-1">Sur la période</p>
                </div>
                <TrendingUp className="w-8 h-8 text-green-600 opacity-50" />
              </div>
            </div>
            <div className="bg-white dark:bg-gray-800 rounded-xl border border-gray-100 dark:border-gray-700 p-5">
              <div className="flex items-center justify-between">
                <div>
                  <p className="text-sm text-gray-500 dark:text-gray-400 mb-1">Reste à reverser</p>
                  <p className="text-2xl font-bold text-yellow-600">{formatPrice(revenueData.statistics.pending_revenue)} FCFA</p>
                  <p className="text-xs text-gray-400 mt-1">Sur la période, disponible ou non</p>
                </div>
                <Calendar className="w-8 h-8 text-yellow-600 opacity-50" />
              </div>
            </div>
            <div className="bg-white dark:bg-gray-800 rounded-xl border border-gray-100 dark:border-gray-700 p-5">
              <div className="flex items-center justify-between">
                <div>
                  <p className="text-sm text-gray-500 dark:text-gray-400 mb-1">Solde disponible</p>
                  <p className="text-2xl font-bold text-bosejour-red">{formatPrice(available)} FCFA</p>
                  <p className="text-xs text-gray-400 mt-1">Demandable maintenant</p>
                </div>
                <Wallet className="w-8 h-8 text-bosejour-red opacity-50" />
              </div>
            </div>
          </div>

          {available >= 1000 && (
            <div className="flex flex-wrap items-center justify-between gap-3 rounded-xl border border-green-300 dark:border-green-700 bg-green-50 dark:bg-green-900/20 p-4">
              <p className="text-sm text-green-900 dark:text-green-300">
                <strong>{formatPrice(available)} FCFA</strong> disponibles.
                {hasBankDetails
                  ? ' Votre reversement n\'est demandé qu\'après envoi de votre demande.'
                  : ' Enregistrez d\'abord vos coordonnées bancaires, puis envoyez votre demande.'}
              </p>
              <button type="button" onClick={() => setTab('retraits')} className="inline-flex items-center px-4 py-2 rounded-lg bg-bosejour-red text-white font-medium text-sm hover:opacity-90">
                Demander mon reversement
              </button>
            </div>
          )}

          {(revenueData.statistics.awaiting_checkin ?? 0) > 0 && (
            <div className="flex flex-wrap items-center justify-between gap-3 rounded-xl border border-amber-300 dark:border-amber-700 bg-amber-50 dark:bg-amber-900/20 p-4">
              <p className="text-sm text-amber-900 dark:text-amber-300">
                <strong>{formatPrice(revenueData.statistics.awaiting_checkin ?? 0)} FCFA</strong> attendent la validation de l&apos;arrivée de vos clients.
                Saisissez leur code réservation pour les rendre disponibles.
              </p>
              <Link href="/dashboard/host/reservations" className="inline-flex items-center px-4 py-2 rounded-lg bg-bosejour-red text-white font-medium text-sm hover:opacity-90">
                Voir mes réservations
              </Link>
            </div>
          )}

          <div className="bg-white dark:bg-gray-800 rounded-xl border border-gray-100 dark:border-gray-700 p-5">
            <h2 className="text-lg font-bold mb-4 text-gray-900 dark:text-white">Historique des revenus</h2>
            {revenueData.revenues.data.length === 0 ? (
              <p className="text-gray-500 dark:text-gray-400">Aucun revenu pour cette période</p>
            ) : (
              <div className="overflow-x-auto">
                <table className="w-full text-sm">
                  <thead>
                    <tr className="border-b border-gray-200 dark:border-gray-700 text-gray-500 dark:text-gray-400">
                      <th className="text-left py-2 px-3">Date</th>
                      <th className="text-left py-2 px-3">Hébergement</th>
                      <th className="text-right py-2 px-3">Montant brut</th>
                      <th className="text-right py-2 px-3">Commission <Brand /></th>
                      <th className="text-right py-2 px-3">Net à reverser</th>
                      <th className="text-center py-2 px-3">Statut</th>
                    </tr>
                  </thead>
                  <tbody>
                    {revenueData.revenues.data.map((r) => (
                      <tr key={r.id} className="border-b border-gray-100 dark:border-gray-800">
                        <td className="py-2 px-3">{format(new Date(r.created_at), 'dd MMM yyyy', { locale: fr })}</td>
                        <td className="py-2 px-3">{r.booking.accommodation.name}</td>
                        <td className="py-2 px-3 text-right">{formatPrice(r.booking_amount)} FCFA</td>
                        <td className="py-2 px-3 text-right text-red-600">-{formatPrice(r.commission_amount)} FCFA ({r.commission_rate}%)</td>
                        <td className="py-2 px-3 text-right font-semibold text-bosejour-red">{formatPrice(r.host_amount)} FCFA</td>
                        <td className="py-2 px-3 text-center">
                          <span
                            className={`px-2 py-0.5 rounded-full text-xs ${
                              r.status === 'paid'
                                ? 'bg-green-100 text-green-800 dark:bg-green-900/20 dark:text-green-400'
                                : r.status === 'pending'
                                ? 'bg-yellow-100 text-yellow-800 dark:bg-yellow-900/20 dark:text-yellow-400'
                                : 'bg-red-100 text-red-800 dark:bg-red-900/20 dark:text-red-400'
                            }`}
                          >
                            {r.status === 'paid' ? 'Payé' : r.status === 'pending' ? (Number(r.paid_amount) > 0 ? `Reversé ${formatPrice(Number(r.paid_amount))} FCFA` : 'En attente') : 'Annulé'}
                          </span>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            )}
          </div>
        </>
      )}

      {tab === 'retraits' && (
        <>
          <div className="bg-white dark:bg-gray-800 rounded-xl border border-gray-100 dark:border-gray-700 p-5">
            <h2 className="text-lg font-bold mb-1 flex items-center gap-2 text-gray-900 dark:text-white">
              <Landmark className="w-5 h-5" />
              Coordonnées bancaires
            </h2>
            <p className="text-sm text-gray-500 dark:text-gray-400 mb-4">
              Utilisées pour vos reversements. Enregistrées une fois, réutilisées pour chaque demande de retrait.
            </p>
            {bankLoaded && (
              <form onSubmit={saveBankDetails} className="space-y-4">
                <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
                  <div>
                    <label className="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-1">Banque</label>
                    <input
                      type="text"
                      value={bankName}
                      onChange={(e) => setBankName(e.target.value)}
                      placeholder="Ex: NSIA Banque"
                      className="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-900"
                    />
                  </div>
                  <div>
                    <label className="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-1">Titulaire du compte</label>
                    <input
                      type="text"
                      value={bankHolder}
                      onChange={(e) => setBankHolder(e.target.value)}
                      placeholder="Nom du titulaire"
                      className="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-900"
                    />
                  </div>
                </div>
                <div>
                  <label className="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-1">IBAN / Numéro de compte (RIB)</label>
                  <input
                    type="text"
                    value={bankNumber}
                    onChange={(e) => setBankNumber(e.target.value)}
                    placeholder="CI93 CI08 0000 0000 0000 0000 0000 0"
                    className="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-900"
                  />
                </div>
                <div className="flex items-center gap-3">
                  <button
                    type="submit"
                    disabled={bankSaving}
                    className="btn-outline text-sm inline-flex items-center gap-2 disabled:opacity-50"
                  >
                    {bankSaving ? <Loader2 className="w-4 h-4 animate-spin" /> : <Landmark className="w-4 h-4" />}
                    {bankSaving ? 'Enregistrement...' : 'Enregistrer'}
                  </button>
                  {bankSaved && <span className="text-sm text-green-600 dark:text-green-400">Enregistré ✓</span>}
                </div>
              </form>
            )}
          </div>

          <div className="bg-white dark:bg-gray-800 rounded-xl border border-gray-100 dark:border-gray-700 p-5">
            <h2 className="text-lg font-bold mb-4 flex items-center gap-2 text-gray-900 dark:text-white">
              <Send className="w-5 h-5" />
              Nouvelle demande de retrait
            </h2>
            <p className="text-sm text-gray-500 dark:text-gray-400 -mt-2 mb-4">Enregistrer vos coordonnées bancaires n&apos;envoie aucune demande : elle part seulement avec le bouton « Demander un retrait ».</p>
            {available <= 0 ? (
              <p className="text-gray-500 dark:text-gray-400">
                Votre solde disponible est de 0 FCFA. Les montants sont débloqués après l&apos;enregistrement de l&apos;arrivée du client (code réservation).
              </p>
            ) : !hasBankDetails ? (
              <p className="text-sm text-amber-600 dark:text-amber-400">
                Renseignez d&apos;abord vos coordonnées bancaires ci-dessus pour pouvoir demander un retrait.
              </p>
            ) : (
              <form onSubmit={handleSubmit} className="space-y-4">
                <div>
                  <label htmlFor="amount" className="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-1">
                    Montant (FCFA)
                  </label>
                  <input
                    id="amount"
                    type="text"
                    value={amount}
                    onChange={(e) => setAmount(e.target.value.replace(/\D/g, ''))}
                    placeholder="Ex: 50000"
                    className="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-900"
                  />
                </div>
                <div>
                  <label htmlFor="host_note" className="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-1">
                    Note (optionnel)
                  </label>
                  <textarea
                    id="host_note"
                    value={hostNote}
                    onChange={(e) => setHostNote(e.target.value)}
                    rows={2}
                    placeholder="Coordonnées bancaires ou précision..."
                    className="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-900"
                  />
                </div>
                {submitError && <p className="text-sm text-red-600">{submitError}</p>}
                <button
                  type="submit"
                  disabled={submitting || available <= 0}
                  className="bg-bosejour-red hover:opacity-90 text-white font-semibold py-2 px-4 rounded-lg inline-flex items-center gap-2 disabled:opacity-50"
                >
                  <Send className="w-4 h-4" />
                  {submitting ? 'Envoi...' : 'Demander un retrait'}
                </button>
              </form>
            )}
          </div>

          <div className="bg-white dark:bg-gray-800 rounded-xl border border-gray-100 dark:border-gray-700 p-5">
            <h2 className="text-lg font-bold mb-4 text-gray-900 dark:text-white">Historique des demandes</h2>
            {requests.length === 0 ? (
              <p className="text-gray-500 dark:text-gray-400">Aucune demande de retrait</p>
            ) : (
              <ul className="space-y-3">
                {requests.map((req) => {
                  const config = statusConfig[req.status];
                  const Icon = config.Icon;
                  return (
                    <li
                      key={req.id}
                      className="flex flex-wrap items-center justify-between gap-2 p-3 rounded-lg border border-gray-100 dark:border-gray-700"
                    >
                      <div className="flex items-center gap-3">
                        <Icon className="w-5 h-5 text-gray-400" />
                        <span className="font-semibold">{formatPrice(req.amount)} FCFA</span>
                        <span className={`px-2 py-0.5 rounded-full text-xs ${config.color}`}>{config.label}</span>
                      </div>
                      <div className="text-sm text-gray-500 dark:text-gray-400">
                        {format(new Date(req.created_at), 'dd MMM yyyy à HH:mm', { locale: fr })}
                        {req.processed_at && <> · Traitée le {format(new Date(req.processed_at), 'dd MMM yyyy', { locale: fr })}</>}
                      </div>
                    </li>
                  );
                })}
              </ul>
            )}
          </div>
        </>
      )}
    </div>
  );
}
