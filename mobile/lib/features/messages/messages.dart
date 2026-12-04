import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/json.dart';
import '../../core/network/providers.dart';
import '../../l10n/app_localizations.dart';
import '../account/domain/account_models.dart';
import '../auth/presentation/auth_controller.dart';

class ChatMessage {
  const ChatMessage({required this.id, required this.body, this.senderId, this.senderName, this.date, this.read = true});

  final int id;
  final String body;
  final int? senderId;
  final String? senderName;
  final DateTime? date;
  final bool read;

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
      id: toInt(j['id']) ?? 0,
      body: toText(j['body']) ?? '',
      senderId: toInt(j['sender_id']),
      senderName: toText((j['sender'] as Map?)?['name']),
      date: toDate(j['created_at']),
      read: j['read_at'] != null);
}

/// Personne dont les messages sont masqués.
class BlockedUser {
  const BlockedUser({required this.id, required this.name});

  final int id;
  final String name;
}

/// Une conversation : soit le fil d'une réservation, soit un fil ouvert depuis la messagerie (message racine et réponses).
class Conversation {
  const Conversation({required this.title, required this.messages, this.bookingId, this.rootId, this.with_, this.unread = 0});

  final String title;
  final List<ChatMessage> messages;
  final int? bookingId;
  final int? rootId;
  final String? with_;
  final int unread;

  DateTime? get lastDate => messages.isEmpty ? null : messages.last.date;
}

/// Regroupe les messages racine de la boîte de réception : ceux d'une même réservation forment une seule conversation.
List<Conversation> groupConversations(List<Map<String, dynamic>> roots, int userId) {
  final groups = <String, List<Map<String, dynamic>>>{};
  for (final root in roots) {
    final booking = toInt(root['booking_id']);
    groups.putIfAbsent(booking != null ? 'b$booking' : 'm${root['id']}', () => []).add(root);
  }

  final conversations = groups.values.map((items) {
    final first = items.first;
    final all = <Map<String, dynamic>>[for (final r in items) ...[r, ...toMaps(r['replies'])]];
    final messages = all.map(ChatMessage.fromJson).toList()..sort((a, b) => (a.date ?? DateTime(0)).compareTo(b.date ?? DateTime(0)));
    final other = all.map((m) => toInt(m['sender_id']) != userId ? toText((m['sender'] as Map?)?['name']) : toText((m['recipient'] as Map?)?['name'])).whereType<String>().firstOrNull;
    final booking = toInt(first['booking_id']);

    return Conversation(
      title: toText(first['subject']) ?? '',
      messages: messages,
      bookingId: booking,
      rootId: booking == null ? toInt(first['id']) : null,
      with_: other,
      unread: items.where((r) => r['read_at'] == null && toInt(r['recipient_id']) == userId).length,
    );
  }).toList();
  conversations.sort((a, b) => (b.lastDate ?? DateTime(0)).compareTo(a.lastDate ?? DateTime(0)));

  return conversations;
}

abstract class MessageRepository {
  /// Messages racine de la boîte de réception (le partenaire a la sienne).
  Future<List<Map<String, dynamic>>> inbox({required bool host});

  Future<List<ChatMessage>> bookingThread(int bookingId);

  Future<void> sendToBooking(int bookingId, String body);

  Future<void> reply(int rootId, String body, {required bool host});

  Future<void> markRead(int id, {required bool host});

  /// Signale un message reçu à l'équipe boséjour ; [block] bloque aussi son auteur.
  Future<void> report(int messageId, String reason, {bool block = false});

  /// Bloque l'autre personne de ce message.
  Future<void> block(int messageId);

  Future<List<BlockedUser>> blocked();

  Future<void> unblock(int userId);
}

class ApiMessageRepository implements MessageRepository {
  ApiMessageRepository(this._dio, this._l10n);

  final Dio _dio;
  final AppLocalizations _l10n;

  String _base(bool host) => host ? '/host/inbox' : '/user/inbox';

  @override
  Future<List<Map<String, dynamic>>> inbox({required bool host}) =>
      guardApi(() async => toMaps((await _dio.get<Map<String, dynamic>>(_base(host), queryParameters: {'per_page': 100})).data?['data']), _l10n);

  @override
  Future<List<ChatMessage>> bookingThread(int bookingId) => guardApi(() async => toMaps((await _dio.get<Object?>('/bookings/$bookingId/messages')).data).map(ChatMessage.fromJson).toList(), _l10n);

  @override
  Future<void> sendToBooking(int bookingId, String body) => guardApi(() async {
        await _dio.post<Object?>('/bookings/$bookingId/messages', data: {'body': body});
      }, _l10n);

  @override
  Future<void> reply(int rootId, String body, {required bool host}) => guardApi(() async {
        await _dio.post<Object?>(_base(host), data: {'parent_id': rootId, 'body': body});
      }, _l10n);

  @override
  Future<void> markRead(int id, {required bool host}) => guardApi(() async {
        await _dio.patch<Object?>('${_base(host)}/$id/read');
      }, _l10n);

  @override
  Future<void> report(int messageId, String reason, {bool block = false}) => guardApi(() async {
        await _dio.post<Object?>('/messages/$messageId/report', data: {'reason': reason, 'block': block});
      }, _l10n);

  @override
  Future<void> block(int messageId) => guardApi(() async {
        await _dio.post<Object?>('/me/blocked-users', data: {'message_id': messageId});
      }, _l10n);

  @override
  Future<List<BlockedUser>> blocked() => guardApi(
      () async => toMaps((await _dio.get<Map<String, dynamic>>('/me/blocked-users')).data?['data']).map((j) => BlockedUser(id: toInt(j['user_id']) ?? 0, name: toText(j['name']) ?? '…')).toList(), _l10n);

  @override
  Future<void> unblock(int userId) => guardApi(() async {
        await _dio.delete<Object?>('/me/blocked-users/$userId');
      }, _l10n);
}

final messageRepositoryProvider = Provider<MessageRepository>((ref) => ApiMessageRepository(ref.watch(dioProvider), ref.watch(l10nProvider)));

final blockedUsersProvider = FutureProvider.autoDispose<List<BlockedUser>>((ref) => ref.watch(messageRepositoryProvider).blocked());

final conversationsProvider = FutureProvider.autoDispose<List<Conversation>>((ref) async {
  final user = ref.watch(authControllerProvider).value;
  if (user == null) return const [];

  return groupConversations(await ref.watch(messageRepositoryProvider).inbox(host: user.isHost), user.id);
});
