import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/error_text.dart';
import '../../../core/format.dart';
import '../../../core/theme/brand.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/page.dart';
import '../../account/presentation/loyalty_screen.dart' show formatDay;
import '../../account/presentation/photo_source.dart';
import '../../accommodations/presentation/accommodation_card.dart';
import '../../auth/presentation/auth_scaffold.dart';
import '../../payments/presentation/payment_flow_screen.dart' show urlOpenerProvider;
import '../../reviews/reviews_screen.dart' show Stars;
import '../data/partner_repository.dart';
import '../domain/partner_models.dart';

/// Mes établissements : état de publication ; la création et la modification détaillée restent sur le site.
class EstablishmentsScreen extends ConsumerWidget {
  const EstablishmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    void open(String path) => ref.read(urlOpenerProvider)(AppConfig.sitePage(path));

    return AppPage(
      title: l10n.partnerPlaces,
      onRefresh: () => ref.refresh(establishmentsProvider.future),
      children: asyncChildren<List<Establishment>>(context, ref.watch(establishmentsProvider), onRetry: () => ref.invalidate(establishmentsProvider), builder: (list) => [
            if (list.isEmpty) EmptyState(icon: Icons.add_business_outlined, message: l10n.partnerNoPlace),
            for (final p in list)
              Card(
                margin: const EdgeInsets.only(bottom: 12),
                clipBehavior: Clip.antiAlias,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  SizedBox(height: 120, child: RemoteImage(url: p.image == null ? null : mediaUrl(p.image!))),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Expanded(child: Text(p.name, style: theme.textTheme.titleMedium)),
                        switch (p.status) {
                          'approved' || 'published' => Pill(l10n.placePublished, background: const Color(0xFFDCFCE7)),
                          'pending' => Pill(l10n.placeReview, background: const Color(0xFFFFF1D6)),
                          'rejected' => Pill(l10n.placeRejected, background: const Color(0xFFFFE4E4)),
                          _ => Pill(l10n.placeDraft),
                        },
                      ]),
                      Text([?p.city, l10n.placeRooms(p.activeRooms, p.rooms)].join(' · '), style: theme.textTheme.bodySmall),
                      TextButton.icon(icon: const Icon(Icons.open_in_new_rounded, size: 16), onPressed: () => open('/dashboard/host/accommodations/${p.id}/edit'), label: Text(l10n.placeEdit)),
                    ]),
                  ),
                ]),
              ),
            const SizedBox(height: 6),
            OutlinedButton.icon(key: const Key('place-add'), icon: const Icon(Icons.add_business_outlined), onPressed: () => open('/dashboard/host/accommodations/new'), label: Text(l10n.placeAdd)),
            const SizedBox(height: 6),
            Text(l10n.placeSiteHint, textAlign: TextAlign.center, style: theme.textTheme.bodySmall?.copyWith(color: Brand.textMuted)),
          ]),
    );
  }
}

class HostReviewsScreen extends ConsumerWidget {
  const HostReviewsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return AppPage(
      title: l10n.partnerReviews,
      onRefresh: () => ref.refresh(hostReviewsProvider.future),
      children: asyncChildren<List<HostReview>>(context, ref.watch(hostReviewsProvider), onRetry: () => ref.invalidate(hostReviewsProvider), builder: (list) => [
            if (list.isEmpty) EmptyState(icon: Icons.reviews_outlined, message: l10n.partnerNoReview),
            for (final r in list)
              Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text([?r.author, r.place].join(' · '), style: theme.textTheme.titleMedium),
                    Stars(rating: r.rating),
                    Text(r.comment),
                    if (r.reply != null)
                      Container(margin: const EdgeInsets.only(top: 8), padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Brand.surfaceMuted, borderRadius: BorderRadius.circular(12)), child: Text(r.reply!))
                    else
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          key: Key('reply-${r.id}'),
                          onPressed: () => showModalBottomSheet<void>(context: context, isScrollControlled: true, showDragHandle: true, builder: (_) => _ReplySheet(r)),
                          child: Text(l10n.partnerReply),
                        ),
                      ),
                  ]),
                ),
              ),
          ]),
    );
  }
}

class _ReplySheet extends ConsumerStatefulWidget {
  const _ReplySheet(this.review);

  final HostReview review;

  @override
  ConsumerState<_ReplySheet> createState() => _ReplySheetState();
}

class _ReplySheetState extends ConsumerState<_ReplySheet> {
  final _text = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    if (_text.text.trim().isEmpty) return;
    setState(() => _busy = true);
    try {
      await ref.read(partnerRepositoryProvider).reply(widget.review.id, _text.text.trim());
      ref.invalidate(hostReviewsProvider);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = errorText(e, l10n);
          _busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(context).bottom + 24),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (_error != null) AuthErrorBanner(_error!),
          TextField(key: const Key('reply-text'), controller: _text, minLines: 3, maxLines: 6, maxLength: 2000, decoration: InputDecoration(hintText: l10n.partnerReplyHint)),
          const SizedBox(height: 8),
          FilledButton(key: const Key('reply-send'), onPressed: _busy ? null : _send, child: Text(_busy ? l10n.saving : l10n.partnerReply)),
        ]),
      ),
    );
  }
}

/// Revenus : solde disponible, demande de reversement et historique.
class EarningsScreen extends ConsumerStatefulWidget {
  const EarningsScreen({super.key});

  @override
  ConsumerState<EarningsScreen> createState() => _EarningsScreenState();
}

class _EarningsScreenState extends ConsumerState<EarningsScreen> {
  final _amount = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _request(double available) async {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final amount = double.tryParse(_amount.text.replaceAll(RegExp(r'\s'), ''));
    if (amount == null || amount < 1000 || amount > available) {
      setState(() => _error = l10n.earningsAmountError);

      return;
    }
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l10n.earningsConfirm('${formatFcfa(amount, lang)} FCFA')),
        content: Text(l10n.earningsConfirmText),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(l10n.authBack)),
          FilledButton(key: const Key('withdraw-confirm'), style: FilledButton.styleFrom(minimumSize: const Size(0, 44)), onPressed: () => Navigator.pop(dialog, true), child: Text(l10n.earningsRequest)),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(partnerRepositoryProvider).requestWithdrawal(amount);
      ref.invalidate(earningsProvider);
      if (mounted) {
        _amount.clear();
        showMessage(context, l10n.earningsRequested);
      }
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e, l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;

    return AppPage(
      title: l10n.earningsTitle,
      onRefresh: () => ref.refresh(earningsProvider.future),
      children: asyncChildren<Earnings>(context, ref.watch(earningsProvider), onRetry: () => ref.invalidate(earningsProvider), builder: (e) => [
            Card(
              color: Brand.beige,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l10n.earningsAvailable, style: theme.textTheme.bodySmall),
                  Text('${formatFcfa(e.available, lang)} FCFA', key: const Key('earnings-available'), style: theme.textTheme.headlineMedium),
                ]),
              ),
            ),
            const SizedBox(height: 14),
            if (_error != null) AuthErrorBanner(_error!),
            if (e.available >= 1000) ...[
              TextField(key: const Key('withdraw-amount'), controller: _amount, keyboardType: TextInputType.number, decoration: InputDecoration(hintText: l10n.earningsAmount)),
              const SizedBox(height: 10),
              FilledButton(key: const Key('withdraw-submit'), onPressed: _busy ? null : () => _request(e.available), child: Text(_busy ? l10n.saving : l10n.earningsRequest)),
            ] else
              Text(l10n.earningsNothing, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 22),
            for (final w in e.withdrawals)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text('${formatFcfa(w.amount, lang)} FCFA'),
                  subtitle: Text(formatDay(w.date, lang)),
                  trailing: Pill(switch (w.status) { 'approved' || 'paid' || 'completed' => l10n.withdrawalPaid, 'rejected' => l10n.withdrawalRejected, _ => l10n.withdrawalPending }),
                ),
              ),
          ]),
    );
  }
}
