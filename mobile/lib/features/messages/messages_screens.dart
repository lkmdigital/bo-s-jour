import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/error_text.dart';
import '../../core/theme/brand.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/page.dart';
import '../auth/presentation/auth_controller.dart';
import 'messages.dart';
import 'safety.dart';

class InboxScreen extends ConsumerWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;

    return AppPage(
      title: l10n.messagesTitle,
      onRefresh: () => ref.refresh(conversationsProvider.future),
      children: asyncChildren<List<Conversation>>(context, ref.watch(conversationsProvider), onRetry: () => ref.invalidate(conversationsProvider), builder: (list) => [
            if (list.isEmpty) EmptyState(icon: Icons.forum_outlined, message: l10n.messagesEmpty),
            for (final c in list)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                color: c.unread > 0 ? const Color(0xFFFFF1F1) : null,
                child: ListTile(
                  key: Key(c.bookingId != null ? 'thread-booking-${c.bookingId}' : 'thread-${c.rootId}'),
                  leading: const CircleAvatar(backgroundColor: Brand.grayGreen, child: Icon(Icons.chat_bubble_outline_rounded, color: Colors.white, size: 18)),
                  title: Text(c.with_ ?? 'boséjour', maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(c.messages.isEmpty ? c.title : c.messages.last.body, maxLines: 2, overflow: TextOverflow.ellipsis),
                  trailing: c.lastDate == null ? null : Text(DateFormat('d MMM', lang).format(c.lastDate!), style: theme.textTheme.bodySmall),
                  onTap: () => context.push(c.bookingId != null ? '/messages/booking/${c.bookingId}' : '/messages/thread/${c.rootId}'),
                ),
              ),
          ]),
    );
  }
}

/// Fil d'une réservation : tous les messages échangés entre le voyageur et l'établissement.
final bookingThreadProvider = FutureProvider.autoDispose.family<List<ChatMessage>, int>((ref, id) => ref.watch(messageRepositoryProvider).bookingThread(id));

class ThreadScreen extends ConsumerStatefulWidget {
  const ThreadScreen({super.key, this.bookingId, this.rootId});

  final int? bookingId;
  final int? rootId;

  @override
  ConsumerState<ThreadScreen> createState() => _ThreadScreenState();
}

class _ThreadScreenState extends ConsumerState<ThreadScreen> {
  final _input = TextEditingController();
  bool _sending = false;
  final _read = <int>{};

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  /// Les messages reçus et affichés sont signalés comme lus (une seule fois chacun).
  void _markRead(List<ChatMessage> messages) {
    final user = ref.read(authControllerProvider).value;
    if (user == null) return;
    final unread = messages.where((m) => !m.read && m.senderId != user.id && _read.add(m.id)).toList();
    if (unread.isEmpty) return;
    final repository = ref.read(messageRepositoryProvider);
    unawaited(() async {
      for (final m in unread) {
        try {
          await repository.markRead(m.id, host: user.isHost);
        } catch (_) {
          // Sans conséquence : le message restera marqué comme non lu.
        }
      }
    }());
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    final body = _input.text.trim();
    if (body.isEmpty || _sending) return;
    final user = ref.read(authControllerProvider).value;
    setState(() => _sending = true);
    try {
      final repository = ref.read(messageRepositoryProvider);
      if (widget.bookingId != null) {
        await repository.sendToBooking(widget.bookingId!, body);
        ref.invalidate(bookingThreadProvider(widget.bookingId!));
      } else {
        await repository.reply(widget.rootId!, body, host: user?.isHost ?? false);
      }
      ref.invalidate(conversationsProvider);
      _input.clear();
    } catch (e) {
      if (mounted) showMessage(context, errorText(e, l10n));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  /// La personne vient d'être bloquée : ses messages disparaissent et on revient à la liste.
  void _afterBlock() {
    if (!mounted) return;
    if (widget.bookingId != null) ref.invalidate(bookingThreadProvider(widget.bookingId!));
    ref.invalidate(conversationsProvider);
    ref.invalidate(blockedUsersProvider);
    context.canPop() ? context.pop() : context.go('/messages');
  }

  Future<void> _report(ChatMessage message) async {
    if (await showReportSheet(context, ref, message)) _afterBlock();
  }

  Future<void> _block(ChatMessage message) async {
    if (await confirmBlock(context, ref, message)) _afterBlock();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final userId = ref.watch(authControllerProvider).value?.id;
    final AsyncValue<List<ChatMessage>> messages = widget.bookingId != null
        ? ref.watch(bookingThreadProvider(widget.bookingId!))
        : ref.watch(conversationsProvider).whenData((list) => list.where((c) => c.rootId == widget.rootId).expand((c) => c.messages).toList());

    // Dernier message reçu d'une personne (ceux de la plateforme n'ont pas d'auteur).
    final received = messages.value?.where((m) => m.senderId != null && m.senderId != userId).lastOrNull;

    return AppPage(
      title: widget.bookingId != null ? l10n.messagesBooking(widget.bookingId!) : l10n.messagesTitle,
      actions: [
        if (received != null)
          PopupMenuButton<String>(
            key: const Key('thread-menu'),
            tooltip: l10n.msgOptions,
            icon: const Icon(Icons.flag_outlined),
            onSelected: (choice) => choice == 'report' ? _report(received) : _block(received),
            itemBuilder: (_) => [
              PopupMenuItem(key: const Key('menu-report'), value: 'report', child: Text(l10n.msgReportLast)),
              PopupMenuItem(key: const Key('menu-block'), value: 'block', child: Text(l10n.msgBlock)),
            ],
          ),
      ],
      onRefresh: () => widget.bookingId != null ? ref.refresh(bookingThreadProvider(widget.bookingId!).future) : ref.refresh(conversationsProvider.future),
      bottom: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
        child: Row(children: [
          Expanded(child: TextField(key: const Key('message-input'), controller: _input, minLines: 1, maxLines: 4, maxLength: 2000, decoration: InputDecoration(hintText: l10n.messagesHint, counterText: ''))),
          const SizedBox(width: 8),
          IconButton.filled(key: const Key('message-send'), tooltip: l10n.messagesSend, style: IconButton.styleFrom(backgroundColor: Brand.red), onPressed: _sending ? null : _send, icon: const Icon(Icons.send_rounded, color: Colors.white)),
        ]),
      ),
      children: asyncChildren<List<ChatMessage>>(context, messages,
          onRetry: () => widget.bookingId != null ? ref.invalidate(bookingThreadProvider(widget.bookingId!)) : ref.invalidate(conversationsProvider),
          builder: (list) {
            _markRead(list);

            return [
              if (list.isEmpty) EmptyState(icon: Icons.forum_outlined, message: l10n.messagesStart),
              for (final m in list)
                Align(
                  alignment: m.senderId == userId ? Alignment.centerRight : Alignment.centerLeft,
                  child: GestureDetector(
                    // Appui long sur un message reçu : le signaler.
                    onLongPress: m.senderId == null || m.senderId == userId ? null : () => _report(m),
                    child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.78),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(color: m.senderId == userId ? Brand.black : Brand.surfaceMuted, borderRadius: BorderRadius.circular(18)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(m.body, style: theme.textTheme.bodyMedium?.copyWith(color: m.senderId == userId ? Colors.white : Brand.black)),
                      if (m.date != null) Text(DateFormat('d MMM, HH:mm', lang).format(m.date!), style: theme.textTheme.bodySmall?.copyWith(fontSize: 11, color: m.senderId == userId ? Colors.white60 : Brand.textMuted)),
                    ]),
                  ),
                  ),
                ),
            ];
          }),
    );
  }
}
