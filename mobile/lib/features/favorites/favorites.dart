import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/app_config.dart';
import '../../core/error_text.dart';
import '../../core/json.dart';
import '../../core/network/providers.dart';
import '../../core/theme/brand.dart';
import '../../l10n/app_localizations.dart';
import '../account/domain/account_models.dart';
import '../auth/presentation/auth_controller.dart';

class Favorite {
  const Favorite({required this.id, required this.name, this.city, this.price, this.image});

  final int id;
  final String name;
  final String? city;
  final double? price;
  final String? image;

  factory Favorite.fromJson(Map<String, dynamic> j) {
    final image = toText(j['image']);

    return Favorite(
      id: toInt(j['id']) ?? 0,
      name: toText(j['name']) ?? '',
      city: toText(j['city']),
      price: toDouble(j['effective_price_per_night']) ?? toDouble(j['price_per_night']),
      image: image == null || image.startsWith('http') ? image : '${AppConfig.apiOrigin}${image.startsWith('/') ? '' : '/'}$image',
    );
  }
}

abstract class FavoriteRepository {
  Future<List<Favorite>> list();

  Future<Set<int>> ids();

  Future<void> set(int accommodationId, bool favorite);
}

class ApiFavoriteRepository implements FavoriteRepository {
  ApiFavoriteRepository(this._dio, this._l10n);

  final Dio _dio;
  final AppLocalizations _l10n;

  @override
  Future<List<Favorite>> list() => guardApi(() async => toMaps((await _dio.get<Map<String, dynamic>>('/favorites')).data?['data']).map(Favorite.fromJson).toList(), _l10n);

  @override
  Future<Set<int>> ids() => guardApi(() async {
        final ids = (await _dio.get<Map<String, dynamic>>('/favorites/ids')).data?['ids'];

        return ids is List ? ids.map(toInt).whereType<int>().toSet() : <int>{};
      }, _l10n);

  @override
  Future<void> set(int accommodationId, bool favorite) => guardApi(() async {
        if (favorite) {
          await _dio.post<Object?>('/favorites', data: {'accommodation_id': accommodationId});
        } else {
          await _dio.delete<Object?>('/favorites/$accommodationId');
        }
      }, _l10n);
}

final favoriteRepositoryProvider = Provider<FavoriteRepository>((ref) => ApiFavoriteRepository(ref.watch(dioProvider), ref.watch(l10nProvider)));

class FavoriteIds extends AsyncNotifier<Set<int>> {
  @override
  Future<Set<int>> build() async {
    if (ref.watch(authControllerProvider).value == null) return <int>{};

    return ref.read(favoriteRepositoryProvider).ids();
  }

  /// Le cœur change tout de suite ; il revient en arrière si le serveur refuse.
  Future<void> toggle(int id) async {
    final before = state.value ?? <int>{};
    final add = !before.contains(id);
    state = AsyncData(add ? {...before, id} : before.difference({id}));
    try {
      await ref.read(favoriteRepositoryProvider).set(id, add);
      ref.invalidate(favoritesProvider);
    } catch (_) {
      state = AsyncData(before);
      rethrow;
    }
  }
}

final favoriteIdsProvider = AsyncNotifierProvider<FavoriteIds, Set<int>>(FavoriteIds.new);

final favoritesProvider = FutureProvider.autoDispose<List<Favorite>>((ref) => ref.watch(favoriteRepositoryProvider).list());

/// Cœur « favori » : un visiteur est invité à se connecter.
class FavoriteButton extends ConsumerWidget {
  const FavoriteButton({super.key, required this.accommodationId, this.elevation = 2});

  final int accommodationId;
  final double elevation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final on = ref.watch(favoriteIdsProvider).value?.contains(accommodationId) ?? false;

    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: elevation,
      child: IconButton(
        key: Key('favorite-$accommodationId'),
        tooltip: on ? l10n.favoriteRemove : l10n.favoriteAdd,
        icon: Icon(on ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: on ? Brand.red : Brand.black),
        onPressed: () async {
          final messenger = ScaffoldMessenger.of(context);
          if (ref.read(authControllerProvider).value == null) {
            messenger.showSnackBar(SnackBar(content: Text(l10n.favoriteLogin), action: SnackBarAction(label: l10n.loginSubmit, onPressed: () => context.go('/account'))));

            return;
          }
          try {
            await ref.read(favoriteIdsProvider.notifier).toggle(accommodationId);
          } catch (e) {
            messenger.showSnackBar(SnackBar(content: Text(errorText(e, l10n))));
          }
        },
      ),
    );
  }
}
