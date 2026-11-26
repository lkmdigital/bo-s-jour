import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/error_text.dart';
import '../../../core/theme/brand.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/page.dart';
import '../../payments/presentation/payment_flow_screen.dart' show urlOpenerProvider;
import '../data/account_repository.dart';
import '../domain/account_models.dart';

String formatDay(DateTime? date, String lang) => date == null ? '' : DateFormat('d MMM y', lang).format(date);

/// Programme Membre : niveau, points, récompenses, parrainage (code, QR, partage) et espace ambassadeur.
class LoyaltyScreen extends ConsumerWidget {
  const LoyaltyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final loyalty = ref.watch(loyaltyProvider);

    return AppPage(
      title: l10n.loyaltyTitle,
      onRefresh: () => ref.refresh(loyaltyProvider.future),
      children: asyncChildren<Loyalty>(context, loyalty, onRetry: () => ref.invalidate(loyaltyProvider), builder: (l) => [
            _TierCard(l),
            if (l.ambassador != null) ...[const SizedBox(height: 16), _AmbassadorCard(l.ambassador!)],
            if (l.referralCode != null) ...[const SizedBox(height: 16), _ReferralCard(l)],
            for (final d in l.welcomeDiscounts)
              Card(margin: const EdgeInsets.only(top: 12), child: ListTile(leading: const Icon(Icons.card_giftcard_rounded, color: Brand.red), title: Text(l10n.loyaltyWelcome(d.$2.round(), d.$1)))),
            if (l.rewards.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text(l10n.loyaltyRewards, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              for (final r in l.rewards) _RewardRow(r),
            ],
            if (l.vouchers.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text(l10n.loyaltyVouchers, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              for (final v in l.vouchers) _VoucherRow(v),
            ],
          ]),
    );
  }
}

class _TierCard extends StatelessWidget {
  const _TierCard(this.l);

  final Loyalty l;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const white = TextStyle(fontFamily: Brand.fontText, color: Colors.white);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Brand.black, borderRadius: BorderRadius.circular(22)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l.tier ?? l10n.loyaltyMember, style: white.copyWith(fontSize: 15, fontWeight: FontWeight.w700, color: Brand.beige)),
        const SizedBox(height: 6),
        Text(l10n.loyaltyPoints(l.pointsBalance), style: white.copyWith(fontSize: 30, fontWeight: FontWeight.w700)),
        const SizedBox(height: 14),
        ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: l.progress, minHeight: 8, color: Brand.red, backgroundColor: Colors.white24)),
        const SizedBox(height: 8),
        Text(l.nextTier == null ? l10n.loyaltyTopTier : l10n.loyaltyNext(l.pointsToNext ?? 0, l.nextTier!), style: white.copyWith(fontSize: 13, color: Colors.white70)),
      ]),
    );
  }
}

/// Partage d'un lien : copie, ou WhatsApp (très utilisé en Côte d'Ivoire).
class _ShareRow extends ConsumerWidget {
  const _ShareRow({required this.link, required this.message});

  final String link;
  final String message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return Row(children: [
      Expanded(
        child: FilledButton.icon(
          key: const Key('share-whatsapp'),
          icon: const Icon(Icons.chat_rounded, size: 18),
          label: const Text('WhatsApp'),
          style: FilledButton.styleFrom(backgroundColor: const Color(0xFF128C7E), minimumSize: const Size(0, 46)),
          onPressed: () => ref.read(urlOpenerProvider)(Uri.https('wa.me', '/', {'text': '$message $link'})),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: OutlinedButton.icon(
          key: const Key('share-copy'),
          icon: const Icon(Icons.copy_rounded, size: 18),
          label: Text(l10n.copyLink),
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 46)),
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: link));
            if (context.mounted) showMessage(context, l10n.linkCopied);
          },
        ),
      ),
    ]);
  }
}

class _ReferralCard extends StatelessWidget {
  const _ReferralCard(this.l);

  final Loyalty l;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final link = l.referralLink;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(l10n.referralTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(l10n.referralText(l.bonusSponsor, l.bonusGodchild), style: theme.textTheme.bodyMedium),
          const SizedBox(height: 14),
          Center(child: Text(l.referralCode!, key: const Key('referral-code'), style: const TextStyle(fontFamily: Brand.fontText, fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: 3))),
          if (link != null && l.ambassador == null) ...[
            const SizedBox(height: 10),
            Center(child: QrImageView(data: link, size: 170, semanticsLabel: l10n.referralQr)),
            const SizedBox(height: 10),
            _ShareRow(link: link, message: l10n.referralShare(l.referralCode!)),
          ],
        ]),
      ),
    );
  }
}

class _AmbassadorCard extends StatelessWidget {
  const _AmbassadorCard(this.a);

  final Ambassador a;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    Widget stat(int value, String label) => Expanded(
          child: Column(children: [Text('$value', style: theme.textTheme.titleLarge), Text(label, textAlign: TextAlign.center, style: theme.textTheme.bodySmall)]),
        );

    return Card(
      color: Brand.beige,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(l10n.ambassadorTitle, style: theme.textTheme.titleMedium),
          Text(l10n.ambassadorInvite(a.name), style: theme.textTheme.bodySmall),
          const SizedBox(height: 12),
          Center(child: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)), child: QrImageView(data: a.link, size: 180, semanticsLabel: l10n.referralQr))),
          const SizedBox(height: 14),
          Row(children: [stat(a.clicks, l10n.ambassadorClicks), stat(a.signups, l10n.ambassadorSignups), stat(a.bookings, l10n.ambassadorBookings), stat(a.points, l10n.ambassadorPoints)]),
          const SizedBox(height: 14),
          _ShareRow(link: a.link, message: l10n.referralShare(a.code)),
        ]),
      ),
    );
  }
}

class _RewardRow extends ConsumerStatefulWidget {
  const _RewardRow(this.reward);

  final RewardTier reward;

  @override
  ConsumerState<_RewardRow> createState() => _RewardRowState();
}

class _RewardRowState extends ConsumerState<_RewardRow> {
  bool _busy = false;

  Future<void> _claim() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(accountRepositoryProvider).claimVoucher(widget.reward.id);
      ref.invalidate(loyaltyProvider);
      if (mounted) showMessage(context, l10n.loyaltyClaimed);
    } catch (e) {
      if (mounted) showMessage(context, errorText(e, l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final r = widget.reward;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(l10n.loyaltyDiscount(r.percent.round())),
        subtitle: Text(l10n.loyaltyPoints(r.points)),
        trailing: FilledButton(key: Key('claim-${r.id}'), style: FilledButton.styleFrom(minimumSize: const Size(0, 38)), onPressed: r.claimable && !_busy ? _claim : null, child: Text(l10n.loyaltyClaim)),
      ),
    );
  }
}

class _VoucherRow extends StatelessWidget {
  const _VoucherRow(this.v);

  final Voucher v;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final available = v.status == 'available';
    final label = available ? l10n.voucherAvailable : (v.status == 'used' ? l10n.voucherUsed : l10n.voucherExpired);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text('${v.code} · −${v.percent.round()} %'),
        subtitle: v.expiresAt == null ? null : Text(l10n.voucherUntil(formatDay(v.expiresAt, lang))),
        trailing: Pill(label, background: available ? const Color(0xFFDCFCE7) : Brand.surfaceMuted),
        onTap: !available
            ? null
            : () async {
                await Clipboard.setData(ClipboardData(text: v.code));
                if (context.mounted) showMessage(context, l10n.codeCopied);
              },
      ),
    );
  }
}
