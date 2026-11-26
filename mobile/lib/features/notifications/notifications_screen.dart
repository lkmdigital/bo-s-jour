import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/error_text.dart';
import '../../core/theme/brand.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/page.dart';
import 'notifications.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final data = ref.watch(notificationsProvider);
    final repository = ref.read(notificationRepositoryProvider);

    Future<void> run(Future<void> Function() call) async {
      try {
        await call();
        ref.invalidate(notificationsProvider);
      } catch (e) {
        if (context.mounted) showMessage(context, errorText(e, l10n));
      }
    }

    return AppPage(
      title: l10n.notificationsTitle,
      actions: [if ((data.value?.$2 ?? 0) > 0) TextButton(key: const Key('read-all'), onPressed: () => run(repository.markAllRead), child: Text(l10n.notificationsReadAll))],
      onRefresh: () => ref.refresh(notificationsProvider.future),
      children: asyncChildren<(List<AppNotification>, int)>(context, data, onRetry: () => ref.invalidate(notificationsProvider), builder: (d) => [
            if (d.$1.isEmpty) EmptyState(icon: Icons.notifications_none_rounded, message: l10n.notificationsEmpty),
            for (final n in d.$1)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                color: n.read ? null : const Color(0xFFFFF1F1),
                child: ListTile(
                  key: Key('notification-${n.id}'),
                  leading: Icon(n.read ? Icons.notifications_none_rounded : Icons.notifications_active_rounded, color: n.read ? Brand.textMuted : Brand.red),
                  title: Text(n.message, style: theme.textTheme.bodyMedium),
                  subtitle: n.date == null ? null : Text(DateFormat('d MMM, HH:mm', lang).format(n.date!)),
                  onTap: () async {
                    if (!n.read) await run(() => repository.markRead(n.id));
                    if (n.bookingId != null && context.mounted) context.push('/bookings/${n.bookingId}');
                  },
                ),
              ),
          ]),
    );
  }
}
