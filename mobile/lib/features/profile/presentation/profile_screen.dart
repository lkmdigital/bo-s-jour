import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../shared/widgets/page.dart';
import '../../notifications/notifications.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/providers.dart';
import '../../../core/theme/brand.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../auth/presentation/login_form.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);

    return SafeArea(
      child: auth.when(
        data: (user) => user == null
            ? SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                child: Column(children: [
                  const LoginForm(),
                  const SizedBox(height: 12),
                  Wrap(alignment: WrapAlignment.center, children: [
                    TextButton(key: const Key('visitor-find'), onPressed: () => context.push('/find-booking'), child: Text(AppLocalizations.of(context).findTitle)),
                    TextButton(key: const Key('visitor-help'), onPressed: () => context.push('/help'), child: Text(AppLocalizations.of(context).accountHelp)),
                  ]),
                ]),
              )
            : _Account(user: user),
        loading: () => const Center(child: CircularProgressIndicator(color: Brand.red)),
        // L'état « erreur » n'existe pas ici (le chargement de session ne lève pas) ; repli sûr : formulaire de connexion.
        error: (_, _) => SingleChildScrollView(padding: const EdgeInsets.fromLTRB(24, 16, 24, 32), child: const LoginForm()),
      ),
    );
  }
}

class _Account extends ConsumerWidget {
  const _Account({required this.user});

  final User user;

  String _role(AppLocalizations l10n) => user.isAdmin ? l10n.roleAdmin : (user.isHost ? l10n.roleHost : l10n.roleTraveler);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final version = ref.watch(appVersionProvider);
    Future<void> open(String path) => launchUrl(AppConfig.sitePage(path), mode: LaunchMode.externalApplication);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        Text(l10n.accountTitle, style: theme.textTheme.headlineMedium),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(children: [
              CircleAvatar(radius: 28, backgroundColor: Brand.red, child: Text(user.name.isEmpty ? '?' : user.name.characters.first.toUpperCase(), style: const TextStyle(fontFamily: Brand.fontText, fontWeight: FontWeight.w700, fontSize: 22, color: Colors.white))),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(user.name, style: theme.textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(user.email, style: theme.textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(color: Brand.surfaceMuted, borderRadius: BorderRadius.circular(20)),
                    child: Text(_role(l10n), style: theme.textTheme.bodySmall?.copyWith(color: Brand.black, fontWeight: FontWeight.w700)),
                  ),
                ]),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(children: [
            _Tile(icon: Icons.badge_outlined, label: l10n.profileTitle, onTap: () => context.push('/me/profile')),
            const Divider(),
            if (user.isHost) ...[
              _Tile(key: const Key('menu-places'), icon: Icons.apartment_rounded, label: l10n.partnerPlaces, onTap: () => context.push('/partner/places')),
              const Divider(),
              _Tile(icon: Icons.account_balance_wallet_outlined, label: l10n.earningsTitle, onTap: () => context.push('/partner/earnings')),
              const Divider(),
              _Tile(icon: Icons.reviews_outlined, label: l10n.partnerReviews, onTap: () => context.push('/partner/reviews')),
              const Divider(),
            ] else ...[
              _Tile(key: const Key('menu-loyalty'), icon: Icons.workspace_premium_outlined, label: l10n.loyaltyTitle, onTap: () => context.push('/me/loyalty')),
              const Divider(),
              _Tile(icon: Icons.favorite_border_rounded, label: l10n.favoritesTitle, onTap: () => context.push('/favorites')),
              const Divider(),
            ],
            _Tile(icon: Icons.forum_outlined, label: l10n.messagesTitle, onTap: () => context.push('/messages')),
            const Divider(),
            _Tile(key: const Key('menu-notifications'), icon: Icons.notifications_none_rounded, label: l10n.notificationsTitle, badge: ref.watch(notificationsProvider).value?.$2 ?? 0, onTap: () => context.push('/notifications')),
            if (!user.isHost) ...[
              const Divider(),
              _Tile(icon: Icons.reviews_outlined, label: l10n.reviewsTitle, onTap: () => context.push('/me/reviews')),
              const Divider(),
              _Tile(icon: Icons.receipt_long_outlined, label: l10n.walletTitle, onTap: () => context.push('/me/wallet')),
            ],
          ]),
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(children: [
            if (!user.isHost) ...[
              _Tile(icon: Icons.verified_user_outlined, label: l10n.identityTitle, onTap: () => context.push('/me/identity')),
              const Divider(),
            ],
            _Tile(icon: Icons.lock_outline_rounded, label: l10n.passwordTitle, onTap: () => context.push('/me/password')),
            const Divider(),
            _Tile(key: const Key('menu-blocked'), icon: Icons.block_rounded, label: l10n.blockedTitle, onTap: () => context.push('/me/blocked')),
          ]),
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(children: [
            _Tile(key: const Key('menu-help'), icon: Icons.help_outline_rounded, label: l10n.accountHelp, onTap: () => context.push('/help')),
            const Divider(),
            _Tile(icon: Icons.description_outlined, label: l10n.accountTerms, onTap: () => open('/cgu')),
            const Divider(),
            _Tile(icon: Icons.privacy_tip_outlined, label: l10n.accountPrivacy, onTap: () => open('/confidentialite')),
          ]),
        ),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          key: const Key('logout'),
          icon: const Icon(Icons.logout_rounded),
          label: Text(l10n.accountLogout),
          onPressed: () => ref.read(authControllerProvider.notifier).logout(),
        ),
        TextButton(key: const Key('delete-account'), onPressed: () => context.push('/me/delete'), child: Text(l10n.deleteTitle, style: const TextStyle(color: Color(0xFFB42318)))),
        const SizedBox(height: 8),
        Center(child: Text(l10n.accountVersion(version), style: theme.textTheme.bodySmall)),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({super.key, required this.icon, required this.label, required this.onTap, this.badge = 0});

  final int badge;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        leading: Icon(icon, color: Brand.grayGreen),
        title: Text(label, style: Theme.of(context).textTheme.bodyLarge),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          if (badge > 0) Pill('$badge', background: Brand.red, color: Colors.white),
          const Icon(Icons.chevron_right_rounded, color: Brand.textMuted),
        ]),
        onTap: onTap,
      );
}
