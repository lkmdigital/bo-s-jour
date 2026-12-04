import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/accommodations/presentation/accommodation_detail_screen.dart';
import '../../features/accommodations/presentation/explore_screen.dart';
import '../../features/accommodations/presentation/home_screen.dart';
import '../../features/assistant/presentation/bo_screen.dart';
import '../../features/auth/presentation/auth_args.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/otp_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/two_factor_screen.dart';
import '../../features/auth/presentation/welcome_screen.dart';
import '../../features/bookings/presentation/booking_detail_screen.dart';
import '../../features/bookings/presentation/booking_flow_screen.dart';
import '../../features/bookings/presentation/cancel_booking_screen.dart';
import '../../features/payments/presentation/payment_flow_screen.dart';
import '../../features/bookings/presentation/bookings_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../l10n/app_localizations.dart';
import '../../features/support/support_screens.dart';
import '../../features/partner/presentation/calendar_screen.dart';
import '../../features/partner/presentation/partner_bookings_screens.dart';
import '../../features/partner/presentation/partner_home_screen.dart';
import '../../features/partner/presentation/partner_pages.dart';
import '../../features/account/presentation/identity_screen.dart';
import '../../features/account/presentation/loyalty_screen.dart';
import '../../features/account/presentation/profile_edit_screen.dart';
import '../../features/account/presentation/security_screens.dart';
import '../../features/account/presentation/wallet_screen.dart';
import '../../features/favorites/favorites_screen.dart';
import '../../features/messages/safety.dart';
import '../../features/messages/messages_screens.dart';
import '../../features/notifications/notifications_screen.dart';
import '../../features/reviews/reviews_screen.dart';

/// Les quatre onglets de l'appli. Chaque onglet garde son propre état quand on passe de l'un à l'autre.
final routerProvider = Provider<GoRouter>((ref) => GoRouter(
      initialLocation: '/',
      routes: [
        // Hors des onglets : la fiche couvre tout l'écran (barre de navigation comprise) et le retour ramène à l'onglet d'origine.
        GoRoute(path: '/accommodations/:id', builder: (_, state) => AccommodationDetailScreen(id: int.tryParse(state.pathParameters['id'] ?? '') ?? 0)),
        GoRoute(path: '/accommodations/:id/book', builder: (_, state) {
          // Lien du type /accommodations/16/book?check_in=2026-12-12&check_out=2026-12-14&guests=2&room=5
          final q = state.uri.queryParameters;
          final from = DateTime.tryParse(q['check_in'] ?? '');
          final to = DateTime.tryParse(q['check_out'] ?? '');
          final today = DateTime.now();
          final valid = from != null && to != null && to.isAfter(from) && !from.isBefore(DateTime(today.year, today.month, today.day));

          return BookingFlowScreen(
            id: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
            initialRange: valid ? DateTimeRange(start: from, end: to) : null,
            initialGuests: int.tryParse(q['guests'] ?? ''),
            initialRoom: int.tryParse(q['room'] ?? ''),
          );
        }),
        GoRoute(path: '/bookings/:id', builder: (_, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;

          // Le même lien (notification, message) ouvre la vue adaptée au compte connecté.
          return _ByRole(traveler: BookingDetailScreen(id: id), partner: PartnerBookingScreen(id: id));
        }),
        GoRoute(path: '/bookings/:id/pay', builder: (_, state) => PaymentFlowScreen(bookingId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0)),
        GoRoute(path: '/bookings/:id/cancel', builder: (_, state) => CancelBookingScreen(id: int.tryParse(state.pathParameters['id'] ?? '') ?? 0)),
        GoRoute(path: '/bo', builder: (_, _) => const BoScreen()),
        GoRoute(path: '/help', builder: (_, _) => const HelpScreen()),
        GoRoute(path: '/find-booking', builder: (_, _) => const FindBookingScreen()),
        // Pages du compte : réservées à une session ouverte (un visiteur revient au formulaire de connexion).
        for (final (path, page) in <(String, Widget Function(GoRouterState))>[
          ('/me/profile', (_) => const ProfileEditScreen()),
          ('/me/password', (_) => const PasswordScreen()),
          ('/me/delete', (_) => const DeleteAccountScreen()),
          ('/me/identity', (_) => const IdentityScreen()),
          ('/me/loyalty', (_) => const LoyaltyScreen()),
          ('/me/wallet', (_) => const WalletScreen()),
          ('/me/reviews', (_) => const ReviewsScreen()),
          ('/favorites', (_) => const FavoritesScreen()),
          ('/notifications', (_) => const NotificationsScreen()),
          ('/messages', (_) => const InboxScreen()),
          ('/me/blocked', (_) => const BlockedScreen()),
          ('/messages/booking/:id', (s) => ThreadScreen(bookingId: int.tryParse(s.pathParameters['id'] ?? '') ?? 0)),
          ('/messages/thread/:id', (s) => ThreadScreen(rootId: int.tryParse(s.pathParameters['id'] ?? '') ?? 0)),
          ('/partner/check-in', (_) => const CheckInScreen()),
          ('/partner/bookings/:id', (s) => PartnerBookingScreen(id: int.tryParse(s.pathParameters['id'] ?? '') ?? 0)),
          ('/partner/places', (_) => const EstablishmentsScreen()),
          ('/partner/reviews', (_) => const HostReviewsScreen()),
          ('/partner/earnings', (_) => const EarningsScreen()),
        ])
          GoRoute(path: path, redirect: (_, _) => ref.read(authControllerProvider).value == null ? '/account' : null, builder: (_, state) => page(state)),
        GoRoute(path: '/auth/register', builder: (_, state) => RegisterScreen(referral: state.uri.queryParameters['ref'], next: state.uri.queryParameters['next'])),
        GoRoute(path: '/auth/login', builder: (_, state) => LoginScreen(next: state.uri.queryParameters['next'])),
        // Les écrans suivants n'ont de sens qu'avec les données de l'étape précédente : sans elles (retour à froid), on revient au compte.
        GoRoute(path: '/auth/otp', redirect: (_, state) => state.extra is OtpArgs ? null : '/account', builder: (_, state) => OtpScreen(args: state.extra! as OtpArgs)),
        GoRoute(path: '/auth/2fa', redirect: (_, state) => state.extra is TwoFactorArgs ? null : '/account', builder: (_, state) => TwoFactorScreen(args: state.extra! as TwoFactorArgs)),
        GoRoute(path: '/auth/forgot', builder: (_, _) => const ForgotPasswordScreen()),
        GoRoute(path: '/auth/welcome', builder: (_, state) => WelcomeScreen(args: state.extra is WelcomeArgs ? state.extra! as WelcomeArgs : const WelcomeArgs())),
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => AppShell(shell: shell),
          branches: [
            StatefulShellBranch(routes: [GoRoute(path: '/', builder: (_, _) => const _ByRole(traveler: HomeScreen(), partner: PartnerHomeScreen()))]),
            StatefulShellBranch(routes: [GoRoute(path: '/explore', builder: (_, _) => const _ByRole(traveler: ExploreScreen(), partner: CalendarScreen()))]),
            StatefulShellBranch(routes: [GoRoute(path: '/bookings', builder: (_, _) => const _ByRole(traveler: BookingsScreen(), partner: PartnerBookingsScreen()))]),
            StatefulShellBranch(routes: [GoRoute(path: '/account', builder: (_, _) => const ProfileScreen())]),
          ],
        ),
      ],
    ));

/// Un compte partenaire voit son espace à la place des écrans du voyageur, aux mêmes adresses.
class _ByRole extends ConsumerWidget {
  const _ByRole({required this.traveler, required this.partner});

  final Widget traveler;
  final Widget partner;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref.watch(authControllerProvider).value?.isHost == true ? partner : traveler;
}

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final host = ref.watch(authControllerProvider).value?.isHost == true;

    return Scaffold(
      body: Stack(children: [
        Positioned.fill(child: shell),
        // Bo : assistant du voyageur, présent sur tous ses onglets, au-dessus de la barre de navigation.
        if (!host) const Positioned(right: 16, bottom: 16, child: BoLauncher()),
      ]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          NavigationDestination(icon: Icon(host ? Icons.dashboard_outlined : Icons.home_outlined), selectedIcon: Icon(host ? Icons.dashboard_rounded : Icons.home_rounded), label: host ? l10n.navDashboard : l10n.navHome),
          NavigationDestination(icon: Icon(host ? Icons.edit_calendar_outlined : Icons.search_rounded), selectedIcon: Icon(host ? Icons.edit_calendar_rounded : Icons.search_rounded), label: host ? l10n.navCalendar : l10n.navExplore),
          NavigationDestination(icon: const Icon(Icons.calendar_month_outlined), selectedIcon: const Icon(Icons.calendar_month_rounded), label: l10n.navBookings),
          NavigationDestination(icon: const Icon(Icons.person_outline_rounded), selectedIcon: const Icon(Icons.person_rounded), label: l10n.navAccount),
        ],
      ),
    );
  }
}
