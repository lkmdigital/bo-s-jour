import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/json.dart';
import '../../core/network/providers.dart';
import '../../l10n/app_localizations.dart';

abstract class SupportRepository {
  /// Numéro de l'assistance réglé par l'administration (vide s'il n'y en a pas).
  Future<String?> supportPhone();

  /// Formulaire « Contactez-nous » : le message part par e-mail à l'équipe.
  Future<void> contact({required String name, required String email, required String message});

  /// Retrouve une réservation par son numéro et l'e-mail ; rend le jeton de sa page.
  Future<String> findBooking(String reference, String email);
}

class ApiSupportRepository implements SupportRepository {
  ApiSupportRepository(this._dio, this._l10n);

  final Dio _dio;
  final AppLocalizations _l10n;

  @override
  Future<String?> supportPhone() => guardApi(() async => toText((await _dio.get<Map<String, dynamic>>('/settings/public')).data?['app_support_phone']), _l10n);

  @override
  Future<void> contact({required String name, required String email, required String message}) => guardApi(() async {
        await _dio.post<Object?>('/contact', data: {'name': name, 'email': email, 'subject': 'Application mobile', 'message': message});
      }, _l10n);

  @override
  Future<String> findBooking(String reference, String email) => guardApi(() async {
        final response = await _dio.post<Map<String, dynamic>>('/bookings/lookup', data: {'reference': reference, 'email': email});

        return toText(response.data?['access_token']) ?? '';
      }, _l10n);
}

final supportRepositoryProvider = Provider<SupportRepository>((ref) => ApiSupportRepository(ref.watch(dioProvider), ref.watch(l10nProvider)));

final supportPhoneProvider = FutureProvider.autoDispose<String?>((ref) => ref.watch(supportRepositoryProvider).supportPhone());
