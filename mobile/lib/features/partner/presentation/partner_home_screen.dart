import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/format.dart';
import '../../../core/theme/brand.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/page.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../messages/messages.dart';
import '../../notifications/notifications.dart';
import '../data/partner_repository.dart';
import '../domain/partner_models.dart';
import 'partner_widgets.dart';

/// Tableau de bord du partenaire : ce qui attend une réponse, les arrivées du jour, les chiffres du mois.
class PartnerHomeScreen extends ConsumerWidget {
  const PartnerHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final user = ref.watch(authControllerProvider).value;
    final bookings = ref.watch(partnerBookingsProvider);
    final stats = ref.watch(partnerStatsProvider);
    final unreadNotifications = ref.watch(notificationsProvider).value?.$2 ?? 0;
    final unreadMessages = (ref.watch(conversationsProvider).value ?? const <Conversation>[]).fold<int>(0, (n, c) => n + c.unread);
    final now = DateTime.now();

    return SafeArea(
      child: RefreshIndicator(
        color: Brand.red,
        onRefresh: () async {
          ref.invalidate(partnerStatsProvider);
          ref.invalidate(conversationsProvider);
          ref.invalidate(notificationsProvider);
          ref.invalidate(partnerBookingsProvider);
          await ref.read(partnerBookingsProvider.future);
        },
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 32), children: [
          Row(children: [
            const BoSejourLogo(),
            const Spacer(),
            IconButton(key: const Key('partner-messages'), tooltip: l10n.messagesTitle, onPressed: () => context.push('/messages'), icon: Badge(isLabelVisible: unreadMessages > 0, label: Text('$unreadMessages'), child: const Icon(Icons.forum_outlined))),
            IconButton(tooltip: l10n.notificationsTitle, onPressed: () => context.push('/notifications'), icon: Badge(isLabelVisible: unreadNotifications > 0, label: Text('$unreadNotifications'), child: const Icon(Icons.notifications_none_rounded))),
          ]),
          const SizedBox(height: 16),
          Text(l10n.partnerHello((user?.name ?? '').split(' ').first), style: theme.textTheme.headlineMedium),
          const SizedBox(height: 14),
          FilledButton.icon(key: const Key('partner-checkin'), icon: const Icon(Icons.qr_code_2_rounded), label: Text(l10n.checkInTitle), style: FilledButton.styleFrom(backgroundColor: Brand.black), onPressed: () => context.push('/partner/check-in')),
          const SizedBox(height: 20),
          ...asyncChildren<List<PartnerBooking>>(context, bookings, onRetry: () => ref.invalidate(partnerBookingsProvider), builder: (all) {
            final requests = all.where((b) => b.awaitingAnswer).toList()..sort((a, b) => (a.expiresAt ?? a.checkIn).compareTo(b.expiresAt ?? b.checkIn));
            final arrivals = all.where((b) => b.arrivesOn(now)).toList();

            return [
              Text(l10n.partnerRequests(requests.length), key: const Key('partner-requests'), style: theme.textTheme.titleLarge),
              const SizedBox(height: 10),
              if (requests.isEmpty) Text(l10n.partnerNoRequest, style: theme.textTheme.bodyMedium?.copyWith(color: Brand.textMuted)),
              for (final b in requests) PartnerBookingCard(b),
              if (arrivals.isNotEmpty) ...[
                const SizedBox(height: 18),
                Text(l10n.partnerArrivals, style: theme.textTheme.titleLarge),
                const SizedBox(height: 10),
                for (final b in arrivals) PartnerBookingCard(b),
              ],
            ];
          }),
          const SizedBox(height: 20),
          Text(l10n.partnerThisMonth, style: theme.textTheme.titleLarge),
          const SizedBox(height: 10),
          ...asyncChildren<PartnerStats>(context, stats, onRetry: () => ref.invalidate(partnerStatsProvider), builder: (s) => [
                Row(children: [
                  Expanded(child: _Kpi(l10n.partnerRevenue, '${formatFcfa(s.revenueMonth, lang)} FCFA', onTap: () => context.push('/partner/earnings'))),
                  const SizedBox(width: 10),
                  Expanded(child: _Kpi(l10n.partnerBookingsCount, '${s.bookingsMonth}')),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: _Kpi(l10n.partnerOccupancy, '${s.occupancy.round()} %')),
                  const SizedBox(width: 10),
                  Expanded(child: _Kpi(l10n.partnerRating, s.rating > 0 ? '${formatRating(s.rating, lang)} / 5' : '—', onTap: () => context.push('/partner/reviews'))),
                ]),
              ]),
        ]),
      ),
    );
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi(this.label, this.value, {this.onTap});

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 4),
              FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(value, style: Theme.of(context).textTheme.titleLarge)),
            ]),
          ),
        ),
      );
}
