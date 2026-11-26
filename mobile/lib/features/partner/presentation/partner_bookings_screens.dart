import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/error_text.dart';
import '../../../core/format.dart';
import '../../../core/theme/brand.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/page.dart';
import '../../auth/presentation/auth_scaffold.dart';
import '../../bookings/domain/booking.dart';
import '../../payments/presentation/payment_flow_screen.dart' show urlOpenerProvider;
import '../data/partner_repository.dart';
import '../domain/partner_models.dart';
import 'partner_widgets.dart';

enum PartnerTab { requests, upcoming, past }

PartnerTab tabOf(PartnerBooking b, DateTime now) {
  if (b.awaitingAnswer) return PartnerTab.requests;
  final today = DateTime(now.year, now.month, now.day);
  final live = b.status == BookingStatus.confirmed || b.status == BookingStatus.pending;

  return live && !b.checkOut.isBefore(today) ? PartnerTab.upcoming : PartnerTab.past;
}

/// Onglet « Réservations » du partenaire.
class PartnerBookingsScreen extends ConsumerStatefulWidget {
  const PartnerBookingsScreen({super.key});

  @override
  ConsumerState<PartnerBookingsScreen> createState() => _PartnerBookingsScreenState();
}

class _PartnerBookingsScreenState extends ConsumerState<PartnerBookingsScreen> {
  PartnerTab _tab = PartnerTab.upcoming;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final now = DateTime.now();

    return SafeArea(
      child: RefreshIndicator(
        color: Brand.red,
        onRefresh: () => ref.refresh(partnerBookingsProvider.future),
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 14, 20, 32), children: [
          Text(l10n.navBookings, style: theme.textTheme.headlineMedium),
          const SizedBox(height: 12),
          ...asyncChildren<List<PartnerBooking>>(context, ref.watch(partnerBookingsProvider), onRetry: () => ref.invalidate(partnerBookingsProvider), builder: (all) {
            int count(PartnerTab t) => all.where((b) => tabOf(b, now) == t).length;
            final list = all.where((b) => tabOf(b, now) == _tab).toList()..sort((a, b) => _tab == PartnerTab.past ? b.checkIn.compareTo(a.checkIn) : a.checkIn.compareTo(b.checkIn));

            return [
              SegmentedButton<PartnerTab>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: PartnerTab.requests, label: Text('${l10n.partnerTabRequests} (${count(PartnerTab.requests)})')),
                  ButtonSegment(value: PartnerTab.upcoming, label: Text('${l10n.bookingsTabUpcoming} (${count(PartnerTab.upcoming)})')),
                  ButtonSegment(value: PartnerTab.past, label: Text(l10n.bookingsTabPast)),
                ],
                selected: {_tab},
                onSelectionChanged: (s) => setState(() => _tab = s.first),
                style: SegmentedButton.styleFrom(selectedBackgroundColor: Brand.black, selectedForegroundColor: Colors.white, textStyle: const TextStyle(fontFamily: Brand.fontText, fontSize: 12.5, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 14),
              if (list.isEmpty) EmptyState(icon: Icons.event_available_rounded, message: l10n.partnerNoBooking),
              for (final b in list) PartnerBookingCard(b),
            ];
          }),
        ]),
      ),
    );
  }
}

class PartnerBookingScreen extends ConsumerWidget {
  const PartnerBookingScreen({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final now = DateTime.now();

    Widget line(String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Text(label, style: theme.textTheme.bodySmall)),
            Expanded(flex: 2, child: Text(value, textAlign: TextAlign.right, style: theme.textTheme.bodyMedium)),
          ]),
        );

    return AppPage(
      title: l10n.partnerBookingTitle,
      onRefresh: () => ref.refresh(partnerBookingsProvider.future),
      children: asyncChildren<List<PartnerBooking>>(context, ref.watch(partnerBookingsProvider), onRetry: () => ref.invalidate(partnerBookingsProvider), builder: (all) {
        final b = all.where((x) => x.id == id).firstOrNull;
        if (b == null) return [EmptyState(icon: Icons.search_off_rounded, message: l10n.partnerNoBooking)];
        final phone = b.guestPhone?.replaceAll(RegExp(r'[^0-9+]'), '');

        return [
          PartnerBookingCard(b, opens: false),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                if (b.number != null) line(l10n.partnerNumber, b.number!),
                line(l10n.partnerPlace, [b.place, ?b.room].join(' · ')),
                line(l10n.partnerGuests, l10n.partnerPeopleRooms(b.guests, b.rooms)),
                line(l10n.bookingTotal, '${formatFcfa(b.total, lang)} FCFA'),
                line(l10n.partnerPayment, switch (b.paymentStatus) { 'paid' || 'completed' => l10n.paymentDone, 'partial' || 'partially_paid' => l10n.partnerPaidPartly, _ => l10n.paymentPending }),
                if (b.requests != null) line(l10n.bookingRequests, b.requests!),
              ]),
            ),
          ),
          if (b.canCheckIn(now)) ...[
            const SizedBox(height: 14),
            FilledButton.icon(icon: const Icon(Icons.qr_code_2_rounded), onPressed: () => context.push('/partner/check-in'), label: Text(l10n.checkInTitle)),
          ],
          const SizedBox(height: 10),
          OutlinedButton.icon(icon: const Icon(Icons.forum_outlined, size: 18), onPressed: () => context.push('/messages/booking/${b.id}'), label: Text(l10n.bookingMessage)),
          // Les coordonnées du client ne servent qu'une fois la réservation confirmée.
          if (phone != null && phone.isNotEmpty && b.status == BookingStatus.confirmed) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(key: const Key('call-guest'), icon: const Icon(Icons.call_outlined, size: 18), onPressed: () => ref.read(urlOpenerProvider)(Uri(scheme: 'tel', path: phone)), label: Text(l10n.partnerCall)),
          ],
        ];
      }),
    );
  }
}

/// Saisie du code de réservation présenté par le client à son arrivée.
class CheckInScreen extends ConsumerStatefulWidget {
  const CheckInScreen({super.key});

  @override
  ConsumerState<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends ConsumerState<CheckInScreen> {
  final _code = TextEditingController();
  bool _busy = false;
  String? _error;
  String? _done;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (_code.text.trim().length != 8) {
      setState(() => _error = l10n.checkInLength);

      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final place = await ref.read(partnerRepositoryProvider).checkIn(_code.text);
      ref.invalidate(partnerBookingsProvider);
      if (mounted) setState(() => _done = place);
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e, l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppPage(
      title: l10n.checkInTitle,
      children: _done != null
          ? [EmptyState(icon: Icons.check_circle_rounded, message: '${l10n.checkInDone}\n$_done', action: FilledButton(onPressed: () => context.pop(), child: Text(l10n.checkInFinish)))]
          : [
              Text(l10n.checkInHelp, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 18),
              if (_error != null) AuthErrorBanner(_error!),
              TextField(
                key: const Key('checkin-code'),
                controller: _code,
                textAlign: TextAlign.center,
                textCapitalization: TextCapitalization.characters,
                autocorrect: false,
                maxLength: 8,
                style: const TextStyle(fontFamily: Brand.fontText, fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: 6),
                decoration: const InputDecoration(counterText: ''),
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 18),
              FilledButton(key: const Key('checkin-submit'), onPressed: _busy ? null : _submit, child: Text(_busy ? l10n.saving : l10n.checkInSubmit)),
            ],
    );
  }
}
