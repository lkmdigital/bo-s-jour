import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/page.dart';
import '../accommodations/presentation/accommodation_card.dart';
import 'favorites.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final ids = ref.watch(favoriteIdsProvider).value;

    return AppPage(
      title: l10n.favoritesTitle,
      onRefresh: () => ref.refresh(favoritesProvider.future),
      children: asyncChildren<List<Favorite>>(context, ref.watch(favoritesProvider), onRetry: () => ref.invalidate(favoritesProvider), builder: (all) {
        // Un cœur retiré disparaît tout de suite, sans attendre le serveur.
        final list = ids == null ? all : all.where((f) => ids.contains(f.id)).toList();

        return [
          if (list.isEmpty) EmptyState(icon: Icons.favorite_border_rounded, message: l10n.favoritesEmpty, action: FilledButton(onPressed: () => context.go('/explore'), child: Text(l10n.favoritesExplore))),
          for (final f in list)
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => context.push('/accommodations/${f.id}'),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Stack(children: [
                    AspectRatio(aspectRatio: 16 / 9, child: RemoteImage(url: f.image)),
                    Positioned(top: 8, right: 8, child: FavoriteButton(accommodationId: f.id)),
                  ]),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(f.name, style: theme.textTheme.titleMedium),
                      if (f.city != null) Text(f.city!, style: theme.textTheme.bodySmall),
                      if (f.price != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(l10n.explorePerNight(formatFcfa(f.price!, lang)), style: theme.textTheme.titleMedium)),
                    ]),
                  ),
                ]),
              ),
            ),
        ];
      }),
    );
  }
}
