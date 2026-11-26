import 'package:bosejour/core/network/api_exception.dart';
import 'package:bosejour/core/router/app_router.dart';
import 'package:bosejour/features/account/data/account_repository.dart';
import 'package:bosejour/features/account/domain/account_models.dart';
import 'package:bosejour/features/favorites/favorites.dart';
import 'package:bosejour/features/messages/messages.dart';
import 'package:bosejour/features/notifications/notifications.dart';
import 'package:bosejour/features/reviews/reviews.dart';
import 'package:bosejour/l10n/app_localizations.dart';
import 'package:bosejour/shared/media/image_pick.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('fr'));

  group('Modèles et réseau simulé', () {
    Dio dio(FakeAdapter a) => Dio(BaseOptions(baseUrl: 'https://api.test/api'))..httpClientAdapter = a;

    test('la fidélité lit le niveau, la progression, les bons et l\'espace ambassadeur', () async {
      final adapter = FakeAdapter({
        'GET /me/loyalty': ok({
          'data': {
            'tier': {'key': 'silver', 'label': 'Argent'},
            'next_tier': {'label': 'Or', 'min_points': 400, 'points_remaining': 300},
            'points_lifetime': 100,
            'points_balance': 80,
            'referral_code': 'AWA123',
            'referral_link': 'https://bosejour.ci/auth/register?ref=AWA123',
            'referral_bonus_parrain': 50,
            'ambassador': {'code': 'AMB1', 'link': 'https://bosejour.ci/i/AMB1', 'poster_name': 'Awa', 'stats': {'clicks': 12, 'signups': 3}},
            'reward_tiers': [{'id': 2, 'points_required': 50, 'discount_percent': '5.00', 'claimable': true}],
            'vouchers': [{'code': 'BON5', 'discount_percent': 5, 'status': 'available', 'expires_at': '2027-01-01T00:00:00Z'}],
          }
        })
      });

      final l = await ApiAccountRepository(dio(adapter), l10n).loyalty();

      expect(l.tier, 'Argent');
      expect(l.progress, 0.25);
      expect(l.ambassador!.clicks, 12);
      expect(l.rewards.single.claimable, isTrue);
      expect(l.vouchers.single.code, 'BON5');
    });

    test('la suppression de compte envoie le mot de passe, la pièce d\'identité part en pièces jointes', () async {
      final adapter = FakeAdapter({'DELETE /me': ok({'message': 'ok'}), 'POST /me/identity': ok({'identity': {'submitted': true, 'id_type': 'CNI'}})});
      final repository = ApiAccountRepository(dio(adapter), l10n);

      await repository.deleteAccount(password: 'Secret-123');
      final status = await repository.uploadIdentity(type: 'CNI', number: 'C1', recto: const PickedPhoto(bytes: [1], name: 'r.jpg'), verso: const PickedPhoto(bytes: [2], name: 'v.jpg'));

      expect(adapter.requests.first.data, {'password': 'Secret-123'});
      final form = adapter.requests.last.data as FormData;
      expect(form.files.map((f) => f.key), ['id_document_recto', 'id_document_verso']);
      expect(status.submitted, isTrue);
    });

    test('un mot de passe refusé garde le message du serveur', () async {
      final adapter = FakeAdapter({'DELETE /me': status(422, {'message': 'x', 'errors': {'password': ['Le mot de passe est incorrect.']}})});

      expect(() => ApiAccountRepository(dio(adapter), l10n).deleteAccount(password: 'non'), throwsA(isA<ApiException>().having((e) => e.message, 'message', 'Le mot de passe est incorrect.')));
    });

    test('les messages d\'une même réservation forment une seule conversation, la plus récente d\'abord', () {
      final list = groupConversations([
        {'id': 3, 'booking_id': 7, 'subject': 'Réservation #7', 'body': 'Bonjour', 'sender_id': 1, 'recipient_id': 9, 'created_at': '2026-11-01T10:00:00Z', 'recipient': {'name': 'Hôtel'}, 'replies': []},
        {'id': 4, 'booking_id': 7, 'subject': 'Réservation #7', 'body': 'Bienvenue', 'sender_id': 9, 'recipient_id': 1, 'created_at': '2026-11-02T10:00:00Z', 'sender': {'name': 'Hôtel'}, 'replies': []},
        {'id': 5, 'booking_id': null, 'subject': 'Question', 'body': 'Parking ?', 'sender_id': 1, 'recipient_id': 8, 'created_at': '2026-10-01T10:00:00Z', 'recipient': {'name': 'Lodge'}, 'replies': [{'id': 6, 'body': 'Oui', 'sender_id': 8, 'created_at': '2026-10-02T10:00:00Z'}]},
      ], 1);

      expect(list.map((c) => c.bookingId), [7, null]);
      expect(list.first.messages.map((m) => m.body), ['Bonjour', 'Bienvenue']);
      expect(list.first.unread, 1);
      expect(list.last.messages.last.body, 'Oui');
      expect(list.last.rootId, 5);
    });
  });

  Future<void> go(WidgetTester tester, dynamic container, String path) async {
    container.read(routerProvider).go(path);
    await tester.pumpAndSettle();
  }

  group('Écrans du compte', () {
    testWidgets('le compte donne accès aux nouvelles rubriques', (tester) async {
      final container = await pumpApp(tester, auth: FakeAuthRepository(restored: traveler));
      await go(tester, container, '/account');

      expect(find.byKey(const Key('menu-loyalty')), findsOneWidget);
      await tester.scrollUntilVisible(find.byKey(const Key('delete-account')), 250, scrollable: find.byType(Scrollable).first);
      expect(find.byKey(const Key('delete-account')), findsOneWidget);
    });

    testWidgets('un visiteur qui vise une page du compte revient à la connexion', (tester) async {
      final container = await pumpApp(tester);
      await go(tester, container, '/me/loyalty');

      expect(find.byKey(const Key('referral-code')), findsNothing);
      expect(find.text(l10n.loginSubmit), findsWidgets);
    });

    testWidgets('le profil est prérempli et enregistré', (tester) async {
      final account = FakeAccountRepository();
      final container = await pumpApp(tester, auth: FakeAuthRepository(restored: traveler), account: account);
      await go(tester, container, '/me/profile');

      expect(find.text('Awa'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('profile-residence_city')), 'Bouaké');
      await tester.ensureVisible(find.byKey(const Key('profile-save')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('profile-save')));
      await tester.pumpAndSettle();

      expect(account.updates.single['residence_city'], 'Bouaké');
      expect(account.updates.single['whatsapp'], isNull);
    });

    testWidgets('la suppression demande le mot de passe puis une confirmation, et ferme la session', (tester) async {
      final account = FakeAccountRepository();
      final container = await pumpApp(tester, auth: FakeAuthRepository(restored: traveler), account: account);
      await go(tester, container, '/me/delete');

      await tester.tap(find.byKey(const Key('delete-submit')));
      await tester.pumpAndSettle();
      expect(account.deletions, isEmpty);
      expect(find.text(l10n.deleteNeedPassword), findsOneWidget);

      await tester.enterText(find.byKey(const Key('delete-proof')), 'Secret-123');
      await tester.tap(find.byKey(const Key('delete-submit')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('delete-confirm')));
      await tester.pumpAndSettle();

      expect(account.deletions.single, ('Secret-123', null));
      expect(find.text(l10n.deleteDone), findsOneWidget);
    });

    testWidgets('un refus du serveur s\'affiche et le compte reste', (tester) async {
      final account = FakeAccountRepository(error: ApiException(ApiErrorKind.rejected, 'Vous avez une réservation à venir.'));
      final container = await pumpApp(tester, auth: FakeAuthRepository(restored: traveler), account: account);
      await go(tester, container, '/me/delete');
      await tester.enterText(find.byKey(const Key('delete-proof')), 'Secret-123');
      await tester.tap(find.byKey(const Key('delete-submit')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('delete-confirm')));
      await tester.pumpAndSettle();

      expect(find.text('Vous avez une réservation à venir.'), findsOneWidget);
    });

    testWidgets('la CNI exige recto et verso avant l\'envoi', (tester) async {
      final account = FakeAccountRepository();
      final container = await pumpApp(tester, auth: FakeAuthRepository(restored: traveler), account: account);
      await go(tester, container, '/me/identity');

      Future<void> add(String key) async {
        await tester.tap(find.byKey(Key(key)));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('photo-gallery')));
        await tester.pumpAndSettle();
      }

      Future<void> send() async {
        await tester.scrollUntilVisible(find.byKey(const Key('identity-send')), 250, scrollable: find.byType(Scrollable).first);
        await tester.tap(find.byKey(const Key('identity-send')));
        await tester.pumpAndSettle();
      }

      await tester.enterText(find.byKey(const Key('identity-number')), 'C0012');
      await add('identity-recto');
      await send();
      expect(account.identities, isEmpty);

      await add('identity-verso');
      await send();
      expect(account.identities.single, ('CNI', 'C0012', true));
      expect(find.textContaining(l10n.identityPending), findsOneWidget);
    });

    testWidgets('la fidélité montre le code de parrainage et permet d\'obtenir un bon', (tester) async {
      final account = FakeAccountRepository(loyaltyResult: const Loyalty(tier: 'Argent', pointsBalance: 80, referralCode: 'AWA123', referralLink: 'https://bosejour.ci/r', rewards: [RewardTier(id: 2, points: 50, percent: 5, claimable: true)]));
      final container = await pumpApp(tester, auth: FakeAuthRepository(restored: traveler), account: account);
      await go(tester, container, '/me/loyalty');

      expect(find.byKey(const Key('referral-code')), findsOneWidget);
      await tester.scrollUntilVisible(find.byKey(const Key('share-whatsapp')), 200, scrollable: find.byType(Scrollable).first);
      openedUrls.clear();
      await tester.tap(find.byKey(const Key('share-whatsapp')));
      expect(openedUrls.single.host, 'wa.me');
      await tester.scrollUntilVisible(find.byKey(const Key('claim-2')), 200, scrollable: find.byType(Scrollable).first);
      await tester.tap(find.byKey(const Key('claim-2')));
      await tester.pumpAndSettle();
      expect(account.claims, [2]);
    });

    testWidgets('toucher une notification la marque lue ; « Tout lire » les marque toutes', (tester) async {
      final repository = FakeNotificationRepository(const [AppNotification(id: 'a', message: 'Demande acceptée'), AppNotification(id: 'b', message: 'Paiement reçu')]);
      final container = await pumpApp(tester, auth: FakeAuthRepository(restored: traveler), notifications: repository);
      await go(tester, container, '/notifications');

      await tester.tap(find.byKey(const Key('notification-a')));
      await tester.pumpAndSettle();
      expect(repository.read, ['a']);
      await tester.tap(find.byKey(const Key('read-all')));
      await tester.pumpAndSettle();
      expect(repository.allRead, isTrue);
    });

    testWidgets('le cœur ajoute puis retire un favori ; un refus remet l\'état d\'avant', (tester) async {
      final repository = FakeFavoriteRepository(items: const [Favorite(id: 16, name: 'Lodge')]);
      final container = await pumpApp(tester, auth: FakeAuthRepository(restored: traveler), favorites: repository);
      await go(tester, container, '/favorites');

      expect(find.text('Lodge'), findsOneWidget);
      await tester.tap(find.byKey(const Key('favorite-16')));
      await tester.pumpAndSettle();
      expect(repository.changes, [(16, false)]);
      expect(find.text(l10n.favoritesEmpty), findsOneWidget);

      repository.error = ApiException(ApiErrorKind.network, 'Pas de réseau');
      await expectLater(container.read(favoriteIdsProvider.notifier).toggle(16), throwsA(isA<ApiException>()));
      expect(container.read(favoriteIdsProvider).value, isEmpty);
    });

    testWidgets('écrire dans le fil d\'une réservation envoie le message', (tester) async {
      final repository = FakeMessageRepository(thread: const [ChatMessage(id: 3, body: 'Bienvenue', senderId: 9, read: false)]);
      final container = await pumpApp(tester, auth: FakeAuthRepository(restored: traveler), messages: repository);
      await go(tester, container, '/messages/booking/7');

      expect(find.text('Bienvenue'), findsOneWidget);
      expect(repository.read, [3]);
      await tester.enterText(find.byKey(const Key('message-input')), 'Nous arrivons à 18 h');
      await tester.tap(find.byKey(const Key('message-send')));
      await tester.pumpAndSettle();

      expect(repository.sentToBooking.single, (7, 'Nous arrivons à 18 h'));
      expect(find.text('Nous arrivons à 18 h'), findsOneWidget);
    });

    testWidgets('un avis demande une note et un commentaire', (tester) async {
      final repository = FakeReviewRepository(const MyReviews(pending: [PendingReview(accommodationId: 16, name: 'Lodge')]));
      final container = await pumpApp(tester, auth: FakeAuthRepository(restored: traveler), reviews: repository);
      await go(tester, container, '/me/reviews');
      await tester.tap(find.byKey(const Key('review-16')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('review-send')));
      await tester.pumpAndSettle();
      expect(repository.sent, isEmpty);

      await tester.tap(find.byKey(const Key('star-4')));
      await tester.enterText(find.byKey(const Key('review-comment')), 'Très bon séjour');
      await tester.tap(find.byKey(const Key('review-send')));
      await tester.pumpAndSettle();
      expect(repository.sent.single, (16, 4, 'Très bon séjour'));
    });
  });
}
