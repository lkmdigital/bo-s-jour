import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/json.dart';
import '../../../core/network/providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../account/domain/account_models.dart';
import '../../bookings/domain/booking_request.dart' show apiDate;
import '../domain/partner_models.dart';

abstract class PartnerRepository {
  Future<PartnerStats> stats();

  Future<List<PartnerBooking>> bookings();

  /// « La chambre est disponible » : le client peut alors payer.
  Future<void> approve(int bookingId);

  Future<void> refuse(int bookingId, String reason);

  /// Arrivée du client, prouvée par son code de réservation à 8 caractères.
  Future<String> checkIn(String code);

  Future<List<Establishment>> establishments();

  Future<List<PartnerRoom>> rooms(int accommodationId);

  Future<List<CalendarDay>> calendar(int accommodationId, int roomId, DateTime from, DateTime to);

  Future<void> setDays(int accommodationId, int roomId, DateTime from, DateTime to, {required bool open, double? price});

  Future<List<HostReview>> reviews();

  Future<void> reply(int reviewId, String text);

  Future<Earnings> earnings();

  Future<void> requestWithdrawal(double amount);
}

class ApiPartnerRepository implements PartnerRepository {
  ApiPartnerRepository(this._dio, this._l10n);

  final Dio _dio;
  final AppLocalizations _l10n;

  @override
  Future<PartnerStats> stats() => guardApi(() async => PartnerStats.fromJson((await _dio.get<Map<String, dynamic>>('/analytics/host')).data ?? const {}), _l10n);

  @override
  Future<List<PartnerBooking>> bookings() => guardApi(() async {
        final response = await _dio.get<Map<String, dynamic>>('/bookings', queryParameters: {'per_page': 200});

        return toMaps(response.data?['data']).map(PartnerBooking.fromJson).toList();
      }, _l10n);

  @override
  Future<void> approve(int bookingId) => guardApi(() async {
        await _dio.post<Object?>('/bookings/$bookingId/approve');
      }, _l10n);

  @override
  Future<void> refuse(int bookingId, String reason) => guardApi(() async {
        await _dio.post<Object?>('/bookings/$bookingId/refuse', data: {if (reason.trim().isNotEmpty) 'reason': reason.trim()});
      }, _l10n);

  @override
  Future<String> checkIn(String code) => guardApi(() async {
        final response = await _dio.post<Map<String, dynamic>>('/host/check-in', data: {'confirmation_code': code.trim().toUpperCase()});

        return toText((response.data?['booking'] as Map?)?['accommodation']?['name']) ?? '';
      }, _l10n);

  @override
  Future<List<Establishment>> establishments() => guardApi(() async => toMaps((await _dio.get<Object?>('/accommodations/my')).data).map(Establishment.fromJson).toList(), _l10n);

  @override
  Future<List<PartnerRoom>> rooms(int accommodationId) =>
      guardApi(() async => toMaps((await _dio.get<Object?>('/accommodations/$accommodationId/rooms/manage')).data).map(PartnerRoom.fromJson).toList(), _l10n);

  @override
  Future<List<CalendarDay>> calendar(int accommodationId, int roomId, DateTime from, DateTime to) => guardApi(() async {
        final response = await _dio.get<Map<String, dynamic>>('/accommodations/$accommodationId/rooms/$roomId/calendar', queryParameters: {'start_date': apiDate(from), 'end_date': apiDate(to)});

        return toMaps(response.data?['calendar']).map(CalendarDay.fromJson).toList();
      }, _l10n);

  @override
  Future<void> setDays(int accommodationId, int roomId, DateTime from, DateTime to, {required bool open, double? price}) => guardApi(() async {
        await _dio.post<Object?>('/accommodations/$accommodationId/rooms/$roomId/availability/bulk',
            data: {'start_date': apiDate(from), 'end_date': apiDate(to), 'status': open ? 'available' : 'blocked', 'price_override': ?price});
      }, _l10n);

  @override
  Future<List<HostReview>> reviews() => guardApi(() async {
        final response = await _dio.get<Map<String, dynamic>>('/host/reviews', queryParameters: {'per_page': 100});

        return toMaps(response.data?['data']).map(HostReview.fromJson).toList();
      }, _l10n);

  @override
  Future<void> reply(int reviewId, String text) => guardApi(() async {
        await _dio.patch<Object?>('/host/reviews/$reviewId/reply', data: {'host_reply': text});
      }, _l10n);

  @override
  Future<Earnings> earnings() => guardApi(() async {
        final balance = await _dio.get<Map<String, dynamic>>('/host/withdrawal-requests/balance');
        final list = await _dio.get<Map<String, dynamic>>('/host/withdrawal-requests');

        return Earnings(available: toDouble(balance.data?['available_balance']) ?? 0, withdrawals: toMaps(list.data?['data']).map(Withdrawal.fromJson).toList());
      }, _l10n);

  @override
  Future<void> requestWithdrawal(double amount) => guardApi(() async {
        await _dio.post<Object?>('/host/withdrawal-requests', data: {'amount': amount});
      }, _l10n);
}

final partnerRepositoryProvider = Provider<PartnerRepository>((ref) => ApiPartnerRepository(ref.watch(dioProvider), ref.watch(l10nProvider)));

final partnerStatsProvider = FutureProvider.autoDispose<PartnerStats>((ref) => ref.watch(partnerRepositoryProvider).stats());
final partnerBookingsProvider = FutureProvider.autoDispose<List<PartnerBooking>>((ref) => ref.watch(partnerRepositoryProvider).bookings());
final establishmentsProvider = FutureProvider.autoDispose<List<Establishment>>((ref) => ref.watch(partnerRepositoryProvider).establishments());
final partnerRoomsProvider = FutureProvider.autoDispose.family<List<PartnerRoom>, int>((ref, id) => ref.watch(partnerRepositoryProvider).rooms(id));
final hostReviewsProvider = FutureProvider.autoDispose<List<HostReview>>((ref) => ref.watch(partnerRepositoryProvider).reviews());
final earningsProvider = FutureProvider.autoDispose<Earnings>((ref) => ref.watch(partnerRepositoryProvider).earnings());

/// Un mois du calendrier d'une chambre.
typedef CalendarQuery = ({int accommodation, int room, DateTime month});

final calendarProvider = FutureProvider.autoDispose.family<List<CalendarDay>, CalendarQuery>(
    (ref, q) => ref.watch(partnerRepositoryProvider).calendar(q.accommodation, q.room, q.month, DateTime(q.month.year, q.month.month + 1, 0)));
