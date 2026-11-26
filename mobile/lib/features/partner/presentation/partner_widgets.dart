import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/error_text.dart';
import '../../../core/format.dart';
import '../../../core/theme/brand.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/page.dart';
import '../../bookings/domain/booking.dart';
import '../data/partner_repository.dart';
import '../domain/partner_models.dart';

String stayLabel(PartnerBooking b, String lang) => '${DateFormat('d MMM', lang).format(b.checkIn)} → ${DateFormat('d MMM', lang).format(b.checkOut)}';

class PartnerStatusPill extends StatelessWidget {
  const PartnerStatusPill(this.booking, {super.key});

  final PartnerBooking booking;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (label, background) = switch (booking.status) {
      BookingStatus.awaitingHost => (l10n.partnerToAnswer, const Color(0xFFFFF1D6)),
      BookingStatus.pending => (l10n.partnerAwaitingPayment, Brand.surfaceMuted),
      BookingStatus.confirmed when booking.checkedInAt != null => (l10n.partnerArrived, const Color(0xFFDCFCE7)),
      BookingStatus.confirmed => (l10n.partnerConfirmed, const Color(0xFFDCFCE7)),
      BookingStatus.cancelled => (l10n.partnerCancelled, const Color(0xFFFFE4E4)),
      _ => (l10n.partnerDone, Brand.surfaceMuted),
    };

    return Pill(label, background: background);
  }
}

/// Accepte la demande après confirmation (le client est alors invité à payer).
Future<void> approveBooking(BuildContext context, WidgetRef ref, PartnerBooking b) async {
  final l10n = AppLocalizations.of(context);
  final sure = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(l10n.partnerApproveTitle),
      content: Text(l10n.partnerApproveText),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(l10n.authBack)),
        FilledButton(key: const Key('approve-confirm'), style: FilledButton.styleFrom(minimumSize: const Size(0, 44)), onPressed: () => Navigator.pop(dialog, true), child: Text(l10n.partnerAccept)),
      ],
    ),
  );
  if (sure != true || !context.mounted) return;
  await _run(context, ref, () => ref.read(partnerRepositoryProvider).approve(b.id), l10n.partnerApproved);
}

Future<void> refuseBooking(BuildContext context, WidgetRef ref, PartnerBooking b) async {
  final l10n = AppLocalizations.of(context);
  final reason = await showDialog<String>(context: context, builder: (_) => const _RefuseDialog());
  if (reason == null || !context.mounted) return;
  await _run(context, ref, () => ref.read(partnerRepositoryProvider).refuse(b.id, reason), l10n.partnerRefused);
}

Future<void> _run(BuildContext context, WidgetRef ref, Future<void> Function() call, String done) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final container = ProviderScope.containerOf(context, listen: false);
  try {
    await call();
    messenger
      ..removeCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(done)));
  } catch (e) {
    messenger
      ..removeCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(errorText(e, l10n))));
  } finally {
    // Qu'il ait réussi ou non, la liste doit refléter le serveur (demande déjà traitée, délai dépassé…).
    container.invalidate(partnerBookingsProvider);
    container.invalidate(partnerStatsProvider);
  }
}

class _RefuseDialog extends StatefulWidget {
  const _RefuseDialog();

  @override
  State<_RefuseDialog> createState() => _RefuseDialogState();
}

class _RefuseDialogState extends State<_RefuseDialog> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(l10n.partnerRefuseTitle),
      content: TextField(key: const Key('refuse-reason'), controller: _reason, maxLength: 500, minLines: 2, maxLines: 4, decoration: InputDecoration(hintText: l10n.partnerRefuseHint)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.authBack)),
        FilledButton(key: const Key('refuse-confirm'), style: FilledButton.styleFrom(minimumSize: const Size(0, 44), backgroundColor: const Color(0xFFB42318)), onPressed: () => Navigator.pop(context, _reason.text), child: Text(l10n.partnerRefuse)),
      ],
    );
  }
}

/// Carte d'une réservation côté partenaire ; les demandes en attente portent les deux réponses possibles.
class PartnerBookingCard extends ConsumerWidget {
  const PartnerBookingCard(this.booking, {super.key, this.opens = true});

  final PartnerBooking booking;

  /// Faux sur la page de la réservation elle-même.
  final bool opens;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final b = booking;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('partner-booking-${b.id}'),
        onTap: opens ? () => context.push('/partner/bookings/${b.id}') : null,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Expanded(child: Text(b.guestName.isEmpty ? l10n.partnerGuest : b.guestName, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleMedium)),
              const SizedBox(width: 8),
              PartnerStatusPill(b),
            ]),
            const SizedBox(height: 4),
            Text([b.place, ?b.room].join(' · '), maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall),
            const SizedBox(height: 6),
            Text('${stayLabel(b, lang)} · ${l10n.partnerNights(b.nights)} · ${formatFcfa(b.total, lang)} FCFA', style: theme.textTheme.bodyMedium),
            if (b.awaitingAnswer) ...[
              if (b.expiresAt != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(l10n.partnerAnswerBefore(DateFormat('d MMM, HH:mm', lang).format(b.expiresAt!)), style: theme.textTheme.bodySmall?.copyWith(color: const Color(0xFFB45309)))),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: OutlinedButton(key: Key('refuse-${b.id}'), style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)), onPressed: () => refuseBooking(context, ref, b), child: Text(l10n.partnerRefuse))),
                const SizedBox(width: 10),
                Expanded(child: FilledButton(key: Key('accept-${b.id}'), style: FilledButton.styleFrom(minimumSize: const Size(0, 44)), onPressed: () => approveBooking(context, ref, b), child: Text(l10n.partnerAccept))),
              ]),
            ],
          ]),
        ),
      ),
    );
  }
}
