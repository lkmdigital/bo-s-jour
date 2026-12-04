import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/json.dart';
import '../../core/network/providers.dart';
import '../../l10n/app_localizations.dart';
import '../account/domain/account_models.dart';

class PendingReview {
  const PendingReview({required this.accommodationId, required this.name, this.city, this.checkOut});

  final int accommodationId;
  final String name;
  final String? city;
  final DateTime? checkOut;
}

class PublishedReview {
  const PublishedReview({required this.rating, required this.comment, required this.place, this.hostReply, this.date});

  final int rating;
  final String comment;
  final String place;
  final String? hostReply;
  final DateTime? date;
}

class MyReviews {
  const MyReviews({this.pending = const [], this.submitted = const []});

  final List<PendingReview> pending;
  final List<PublishedReview> submitted;

  factory MyReviews.fromJson(Map<String, dynamic> j) => MyReviews(
        pending: toMaps(j['pending']).where((p) => p['accommodation'] is Map).map((p) {
          final a = p['accommodation'] as Map;

          return PendingReview(accommodationId: toInt(a['id']) ?? 0, name: toText(a['name']) ?? '', city: toText(a['city']), checkOut: toDate(p['check_out']));
        }).toList(),
        submitted: toMaps(j['submitted'])
            .map((r) => PublishedReview(rating: toInt(r['rating']) ?? 0, comment: toText(r['comment']) ?? '', place: toText((r['accommodation'] as Map?)?['name']) ?? '', hostReply: toText(r['host_reply']), date: toDate(r['created_at'])))
            .toList(),
      );
}

abstract class ReviewRepository {
  Future<MyReviews> mine();

  Future<void> submit(int accommodationId, int rating, String comment);

  /// Signale un avis à l'équipe boséjour.
  Future<void> report(int reviewId);
}

class ApiReviewRepository implements ReviewRepository {
  ApiReviewRepository(this._dio, this._l10n);

  final Dio _dio;
  final AppLocalizations _l10n;

  @override
  Future<MyReviews> mine() => guardApi(() async => MyReviews.fromJson((await _dio.get<Map<String, dynamic>>('/me/reviews')).data ?? const {}), _l10n);

  @override
  Future<void> submit(int accommodationId, int rating, String comment) => guardApi(() async {
        await _dio.post<Object?>('/reviews', data: {'accommodation_id': accommodationId, 'rating': rating, 'comment': comment});
      }, _l10n);

  @override
  Future<void> report(int reviewId) => guardApi(() async {
        await _dio.post<Object?>('/reviews/$reviewId/report');
      }, _l10n);
}

final reviewRepositoryProvider = Provider<ReviewRepository>((ref) => ApiReviewRepository(ref.watch(dioProvider), ref.watch(l10nProvider)));

final myReviewsProvider = FutureProvider.autoDispose<MyReviews>((ref) => ref.watch(reviewRepositoryProvider).mine());
