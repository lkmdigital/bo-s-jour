import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/json.dart';
import '../../core/network/providers.dart';
import '../../core/theme/brand.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/common.dart';
import '../payments/presentation/payment_flow_screen.dart' show urlOpenerProvider;

class AppRemoteConfig {
  const AppRemoteConfig({this.minVersion = '0.0.0', this.storeIos, this.storeAndroid});

  final String minVersion;
  final String? storeIos;
  final String? storeAndroid;

  factory AppRemoteConfig.fromJson(Map<String, dynamic> j) =>
      AppRemoteConfig(minVersion: toText(j['min_version']) ?? '0.0.0', storeIos: toText(j['store_url_ios']), storeAndroid: toText(j['store_url_android']));
}

/// Vrai si [current] (« 1.2.0+4 ») est plus ancienne que [minimum]. Le numéro de compilation est ignoré.
bool isOlderVersion(String current, String minimum) {
  List<int> parts(String v) => [for (final p in v.split('+').first.split('.')) int.tryParse(p) ?? 0, 0, 0, 0].sublist(0, 3);
  final a = parts(current), b = parts(minimum);
  for (var i = 0; i < 3; i++) {
    if (a[i] != b[i]) return a[i] < b[i];
  }

  return false;
}

/// Réglages lus au démarrage. En cas d'échec (hors ligne, serveur ancien) : aucun blocage.
final appRemoteConfigProvider = FutureProvider<AppRemoteConfig>((ref) async {
  try {
    final response = await ref.watch(dioProvider).get<Map<String, dynamic>>('/app/config');

    return AppRemoteConfig.fromJson(response.data ?? const {});
  } on DioException {
    return const AppRemoteConfig();
  }
});

/// Remplace toute l'appli par une invitation à la mettre à jour quand le serveur n'accepte plus cette version.
class UpdateGate extends ConsumerWidget {
  const UpdateGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(appRemoteConfigProvider).value;
    if (config == null || !isOlderVersion(ref.watch(appVersionProvider), config.minVersion)) return child;
    final l10n = AppLocalizations.of(context);
    final store = defaultTargetPlatform == TargetPlatform.iOS ? config.storeIos : config.storeAndroid;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Center(child: BoSejourLogo(height: 54)),
            const SizedBox(height: 28),
            const Icon(Icons.system_update_rounded, size: 52, color: Brand.red),
            const SizedBox(height: 16),
            Text(l10n.updateTitle, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(l10n.updateText, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
            if (store != null) ...[
              const SizedBox(height: 24),
              FilledButton(key: const Key('update-store'), onPressed: () => ref.read(urlOpenerProvider)(Uri.parse(store)), child: Text(l10n.updateButton)),
            ],
          ]),
        ),
      ),
    );
  }
}
