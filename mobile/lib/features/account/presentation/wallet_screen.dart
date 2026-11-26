import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/format.dart';
import '../../../core/theme/brand.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/page.dart';
import '../data/account_repository.dart';
import '../domain/account_models.dart';
import 'loyalty_screen.dart' show formatDay;

/// Paiements et avoirs.
class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;

    return AppPage(
      title: l10n.walletTitle,
      onRefresh: () => ref.refresh(walletProvider.future),
      children: asyncChildren<Wallet>(context, ref.watch(walletProvider), onRetry: () => ref.invalidate(walletProvider), builder: (w) => [
            Card(
              color: Brand.beige,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l10n.walletCredit, style: theme.textTheme.bodySmall),
                  Text('${formatFcfa(w.credit, lang)} FCFA', key: const Key('wallet-credit'), style: theme.textTheme.headlineMedium),
                  Text(l10n.walletCreditHelp, style: theme.textTheme.bodySmall),
                ]),
              ),
            ),
            const SizedBox(height: 18),
            if (w.payments.isEmpty) EmptyState(icon: Icons.receipt_long_rounded, message: l10n.walletEmpty),
            for (final p in w.payments)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(p.place ?? l10n.walletPayment, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text([formatDay(p.date, lang), p.method].whereType<String>().where((s) => s.isNotEmpty).join(' · ')),
                  trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text('${formatFcfa(p.amount, lang)} FCFA', style: theme.textTheme.titleMedium),
                    Text(switch (p.status) { 'completed' => l10n.paymentDone, 'failed' => l10n.paymentFailed, 'refunded' => l10n.paymentRefunded, _ => l10n.paymentPending },
                        style: theme.textTheme.bodySmall?.copyWith(color: p.status == 'completed' ? const Color(0xFF15803D) : Brand.textMuted)),
                  ]),
                  onTap: p.bookingId == null ? null : () => context.push('/bookings/${p.bookingId}'),
                ),
              ),
          ]),
    );
  }
}
