import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/json.dart';
import '../../../core/network/providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/media/image_pick.dart';
import '../domain/account_models.dart';

abstract class AccountRepository {
  /// Le compte tel que le serveur le connaît (tous les champs, pour préremplir les formulaires).
  Future<Map<String, dynamic>> profile();

  Future<void> updateProfile(Map<String, dynamic> data);

  Future<void> uploadAvatar(PickedPhoto photo);

  Future<void> changePassword(String current, String next);

  /// Mot de passe pour un compte classique ; mot « SUPPRIMER » pour un compte Google/Microsoft.
  Future<void> deleteAccount({String? password, String? confirmation});

  Future<IdentityStatus> identity();

  Future<IdentityStatus> uploadIdentity({required String type, required String number, required PickedPhoto recto, PickedPhoto? verso});

  Future<Loyalty> loyalty();

  Future<void> claimVoucher(int rewardTierId);

  Future<Wallet> wallet();
}

class ApiAccountRepository implements AccountRepository {
  ApiAccountRepository(this._dio, this._l10n);

  final Dio _dio;
  final AppLocalizations _l10n;

  @override
  Future<Map<String, dynamic>> profile() => guardApi(() async => (await _dio.get<Map<String, dynamic>>('/me')).data ?? const {}, _l10n);

  @override
  Future<void> updateProfile(Map<String, dynamic> data) => guardApi(() async {
        await _dio.put<Object?>('/me/profile', data: data);
      }, _l10n);

  @override
  Future<void> uploadAvatar(PickedPhoto photo) => guardApi(() async {
        await _dio.post<Object?>('/me/avatar', data: FormData.fromMap({'avatar': MultipartFile.fromBytes(photo.bytes, filename: photo.name)}));
      }, _l10n);

  @override
  Future<void> changePassword(String current, String next) => guardApi(() async {
        await _dio.post<Object?>('/me/password', data: {'current_password': current, 'password': next, 'password_confirmation': next});
      }, _l10n);

  @override
  Future<void> deleteAccount({String? password, String? confirmation}) => guardApi(() async {
        await _dio.delete<Object?>('/me', data: {'password': ?password, 'confirmation': ?confirmation});
      }, _l10n);

  @override
  Future<IdentityStatus> identity() => guardApi(() async => IdentityStatus.fromJson((await _dio.get<Map<String, dynamic>>('/me/identity')).data ?? const {}), _l10n);

  @override
  Future<IdentityStatus> uploadIdentity({required String type, required String number, required PickedPhoto recto, PickedPhoto? verso}) => guardApi(() async {
        final response = await _dio.post<Map<String, dynamic>>('/me/identity',
            data: FormData.fromMap({
              'id_type': type,
              'id_number': number,
              'id_document_recto': MultipartFile.fromBytes(recto.bytes, filename: recto.name),
              if (verso != null) 'id_document_verso': MultipartFile.fromBytes(verso.bytes, filename: verso.name),
            }));
        final identity = response.data?['identity'];

        return IdentityStatus.fromJson(identity is Map<String, dynamic> ? identity : const {});
      }, _l10n);

  @override
  Future<Loyalty> loyalty() => guardApi(() async {
        final data = (await _dio.get<Map<String, dynamic>>('/me/loyalty')).data?['data'];

        return Loyalty.fromJson(data is Map<String, dynamic> ? data : const {});
      }, _l10n);

  @override
  Future<void> claimVoucher(int rewardTierId) => guardApi(() async {
        await _dio.post<Object?>('/me/loyalty/claim-voucher', data: {'reward_tier_id': rewardTierId});
      }, _l10n);

  @override
  Future<Wallet> wallet() => guardApi(() async {
        final payments = await _dio.get<Map<String, dynamic>>('/me/payments');
        final credit = await _dio.get<Map<String, dynamic>>('/credits/balance');

        return Wallet(
          payments: toMaps(payments.data?['data']).map(PaymentLine.fromJson).toList(),
          totalPaid: toDouble(payments.data?['total_paid']) ?? 0,
          credit: toDouble(credit.data?['balance']) ?? 0,
        );
      }, _l10n);
}

final accountRepositoryProvider = Provider<AccountRepository>((ref) => ApiAccountRepository(ref.watch(dioProvider), ref.watch(l10nProvider)));

final profileDataProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) => ref.watch(accountRepositoryProvider).profile());
final identityProvider = FutureProvider.autoDispose<IdentityStatus>((ref) => ref.watch(accountRepositoryProvider).identity());
final loyaltyProvider = FutureProvider.autoDispose<Loyalty>((ref) => ref.watch(accountRepositoryProvider).loyalty());
final walletProvider = FutureProvider.autoDispose<Wallet>((ref) => ref.watch(accountRepositoryProvider).wallet());
