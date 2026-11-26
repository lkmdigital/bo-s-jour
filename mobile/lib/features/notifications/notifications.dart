import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/json.dart';
import '../../core/network/providers.dart';
import '../../l10n/app_localizations.dart';
import '../account/domain/account_models.dart';
import '../auth/presentation/auth_controller.dart';

class AppNotification {
  const AppNotification({required this.id, required this.message, this.bookingId, this.read = false, this.date});

  final String id;
  final String message;
  final int? bookingId;
  final bool read;
  final DateTime? date;

  factory AppNotification.fromJson(Map<String, dynamic> j) {
    final data = j['data'] is Map ? j['data'] as Map : const {};

    return AppNotification(
      id: '${j['id']}',
      message: toText(j['message']) ?? toText(data['message']) ?? toText(data['title']) ?? '',
      bookingId: toInt(j['booking_id']) ?? toInt(data['booking_id']),
      read: j['read_at'] != null,
      date: toDate(j['created_at']),
    );
  }
}

abstract class NotificationRepository {
  Future<(List<AppNotification>, int)> list();

  Future<void> markRead(String id);

  Future<void> markAllRead();
}

class ApiNotificationRepository implements NotificationRepository {
  ApiNotificationRepository(this._dio, this._l10n);

  final Dio _dio;
  final AppLocalizations _l10n;

  @override
  Future<(List<AppNotification>, int)> list() => guardApi(() async {
        final body = (await _dio.get<Map<String, dynamic>>('/me/notifications')).data;

        return (toMaps(body?['data']).map(AppNotification.fromJson).toList(), toInt(body?['unread_count']) ?? 0);
      }, _l10n);

  @override
  Future<void> markRead(String id) => guardApi(() async {
        await _dio.post<Object?>('/me/notifications/$id/read');
      }, _l10n);

  @override
  Future<void> markAllRead() => guardApi(() async {
        await _dio.post<Object?>('/me/notifications/read-all');
      }, _l10n);
}

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) => ApiNotificationRepository(ref.watch(dioProvider), ref.watch(l10nProvider)));

/// Notifications du compte connecté (vide pour un visiteur).
final notificationsProvider = FutureProvider.autoDispose<(List<AppNotification>, int)>((ref) async {
  if (ref.watch(authControllerProvider).value == null) return (const <AppNotification>[], 0);

  return ref.watch(notificationRepositoryProvider).list();
});
