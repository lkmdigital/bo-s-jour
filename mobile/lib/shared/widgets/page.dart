import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/error_text.dart';
import '../../core/theme/brand.dart';
import '../../l10n/app_localizations.dart';
import 'common.dart';

/// Page secondaire : barre de titre avec retour, contenu défilant.
class AppPage extends StatelessWidget {
  const AppPage({super.key, required this.title, required this.children, this.actions, this.onRefresh, this.bottom});

  final String title;
  final List<Widget> children;
  final List<Widget>? actions;
  final Future<void> Function()? onRefresh;

  /// Zone fixe sous le contenu (saisie d'un message, bouton principal).
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final list = ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: children,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(title, style: Theme.of(context).textTheme.titleLarge),
        leading: IconButton(
          tooltip: AppLocalizations.of(context).authBack,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        actions: actions,
      ),
      body: SafeArea(
        child: Column(children: [
          Expanded(child: onRefresh == null ? list : RefreshIndicator(color: Brand.red, onRefresh: onRefresh!, child: list)),
          ?bottom,
        ]),
      ),
    );
  }
}

/// Les trois états d'une donnée du serveur : en chargement, en erreur (avec « Réessayer »), prête.
List<Widget> asyncChildren<T>(BuildContext context, AsyncValue<T> value, {required VoidCallback onRetry, required List<Widget> Function(T data) builder}) {
  final l10n = AppLocalizations.of(context);

  return value.when(
    skipLoadingOnRefresh: true,
    skipLoadingOnReload: true,
    data: builder,
    loading: () => const [Skeleton(height: 90), SizedBox(height: 12), Skeleton(height: 90)],
    error: (e, _) => [Padding(padding: const EdgeInsets.only(top: 60), child: ErrorView(message: errorText(e, l10n), onRetry: onRetry))],
  );
}

/// Écran vide : une icône et une phrase qui dit quoi faire.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.message, this.action});

  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 70, horizontal: 16),
        child: Column(children: [
          Icon(icon, size: 52, color: Brand.grayGreen),
          const SizedBox(height: 14),
          Text(message, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
          if (action != null) ...[const SizedBox(height: 20), action!],
        ]),
      );
}

class Pill extends StatelessWidget {
  const Pill(this.label, {super.key, this.background = Brand.surfaceMuted, this.color = Brand.black});

  final String label;
  final Color background;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(20)),
        child: Text(label, style: TextStyle(fontFamily: Brand.fontText, fontSize: 12, fontWeight: FontWeight.w700, color: color)),
      );
}

/// Le dernier message remplace le précédent : jamais de file d'attente de bandeaux périmés.
void showMessage(BuildContext context, String message) => ScaffoldMessenger.of(context)
  ..removeCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(message)));
