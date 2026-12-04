import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/error_text.dart';
import '../../core/theme/brand.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/page.dart';
import 'messages.dart';

/// Signalement et blocage dans la messagerie (exigés par l'App Store pour tout contenu entre utilisateurs).
const reportReasons = ['harassment', 'scam', 'spam', 'inappropriate', 'other'];

String reportReasonLabel(AppLocalizations l10n, String reason) => switch (reason) {
      'harassment' => l10n.msgReasonHarassment,
      'scam' => l10n.msgReasonScam,
      'spam' => l10n.msgReasonSpam,
      'inappropriate' => l10n.msgReasonInappropriate,
      _ => l10n.msgReasonOther,
    };

/// Feuille de signalement d'un message reçu. Renvoie `true` si la personne a aussi été bloquée.
Future<bool> showReportSheet(BuildContext context, WidgetRef ref, ChatMessage message) async {
  final l10n = AppLocalizations.of(context);
  final choice = await showModalBottomSheet<({String reason, bool block})>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => const _ReportSheet(),
  );
  if (choice == null || !context.mounted) return false;
  try {
    await ref.read(messageRepositoryProvider).report(message.id, choice.reason, block: choice.block);
    if (context.mounted) showMessage(context, l10n.msgReported);

    return choice.block;
  } catch (e) {
    if (context.mounted) showMessage(context, errorText(e, l10n));

    return false;
  }
}

/// Confirmation puis blocage de l'auteur d'un message. Renvoie `true` si le blocage est fait.
Future<bool> confirmBlock(BuildContext context, WidgetRef ref, ChatMessage message) async {
  final l10n = AppLocalizations.of(context);
  final yes = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(l10n.msgBlockTitle(message.senderName ?? '…')),
      content: Text(l10n.msgBlockText),
      actions: [
        TextButton(onPressed: () => Navigator.of(dialog).pop(false), child: Text(l10n.msgDialogCancel)),
        TextButton(key: const Key('block-confirm'), onPressed: () => Navigator.of(dialog).pop(true), child: Text(l10n.msgBlockConfirm, style: const TextStyle(color: Color(0xFFB42318)))),
      ],
    ),
  );
  if (yes != true || !context.mounted) return false;
  try {
    await ref.read(messageRepositoryProvider).block(message.id);
    if (context.mounted) showMessage(context, l10n.msgBlocked);

    return true;
  } catch (e) {
    if (context.mounted) showMessage(context, errorText(e, l10n));

    return false;
  }
}

class _ReportSheet extends StatefulWidget {
  const _ReportSheet();

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  String _reason = reportReasons.first;
  bool _block = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(l10n.msgReportTitle, style: Theme.of(context).textTheme.titleMedium),
          for (final reason in reportReasons)
            ListTile(
              key: Key('reason-$reason'),
              contentPadding: EdgeInsets.zero,
              leading: Icon(reason == _reason ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, color: reason == _reason ? Brand.red : Brand.textMuted),
              title: Text(reportReasonLabel(l10n, reason)),
              selected: reason == _reason,
              selectedColor: Brand.black,
              onTap: () => setState(() => _reason = reason),
            ),
          SwitchListTile(key: const Key('report-block'), contentPadding: EdgeInsets.zero, activeThumbColor: Brand.red, title: Text(l10n.msgReportAlsoBlock), value: _block, onChanged: (v) => setState(() => _block = v)),
          const SizedBox(height: 8),
          FilledButton(key: const Key('report-send'), onPressed: () => Navigator.of(context).pop((reason: _reason, block: _block)), child: Text(l10n.msgReportSend)),
        ]),
      ),
    );
  }
}

class BlockedScreen extends ConsumerWidget {
  const BlockedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return AppPage(
      title: l10n.blockedTitle,
      onRefresh: () => ref.refresh(blockedUsersProvider.future),
      children: asyncChildren<List<BlockedUser>>(context, ref.watch(blockedUsersProvider), onRetry: () => ref.invalidate(blockedUsersProvider), builder: (list) => [
            if (list.isEmpty) EmptyState(icon: Icons.block_rounded, message: l10n.blockedEmpty),
            for (final u in list)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(u.name),
                  trailing: TextButton(
                    key: Key('unblock-${u.id}'),
                    onPressed: () async {
                      try {
                        await ref.read(messageRepositoryProvider).unblock(u.id);
                        ref.invalidate(blockedUsersProvider);
                        ref.invalidate(conversationsProvider);
                      } catch (e) {
                        if (context.mounted) showMessage(context, errorText(e, l10n));
                      }
                    },
                    child: Text(l10n.blockedUnblock),
                  ),
                ),
              ),
          ]),
    );
  }
}
