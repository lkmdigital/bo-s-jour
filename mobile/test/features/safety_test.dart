import 'package:bosejour/core/router/app_router.dart';
import 'package:bosejour/features/assistant/data/bo_consent.dart';
import 'package:bosejour/features/assistant/domain/bo_models.dart';
import 'package:bosejour/features/auth/domain/user.dart';
import 'package:bosejour/features/messages/messages.dart';
import 'package:bosejour/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';

const _user = User(id: 1, name: 'Awa', email: 'awa@example.com', role: 'user');

void main() {
  final l10n = lookupAppLocalizations(const Locale('fr'));

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
  }

  testWidgets('sans accord, Bo n\'offre aucune saisie ; après accord la conversation s\'ouvre', (tester) async {
    openedUrls.clear();
    final bo = FakeAssistantRepository(settingsValue: const AiSettings(enabled: true, guestsAllowed: true));
    final store = MemoryBoConsentStore();
    final container = await pumpApp(tester, assistant: bo, boConsent: store);
    container.read(routerProvider).go('/bo');
    await settle(tester);

    expect(find.text(l10n.boConsentTitle), findsOneWidget);
    expect(find.byKey(const Key('bo-input')), findsNothing);
    expect(bo.asked, isEmpty);

    await tester.ensureVisible(find.byKey(const Key('bo-consent-privacy')));
    await tester.tap(find.byKey(const Key('bo-consent-privacy')));
    expect(openedUrls.single.path, '/confidentialite');

    await tester.ensureVisible(find.byKey(const Key('bo-consent-accept')));
    await tester.tap(find.byKey(const Key('bo-consent-accept')));
    await settle(tester);

    expect(store.granted, isTrue);
    expect(find.byKey(const Key('bo-input')), findsOneWidget);

    await tester.tap(find.byKey(const Key('bo-privacy')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('bo-consent-revoke')));
    await settle(tester);

    expect(store.granted, isFalse);
    expect(find.text(l10n.boConsentTitle), findsOneWidget);
  });

  FakeMessageRepository thread() => FakeMessageRepository(thread: const [ChatMessage(id: 41, body: 'Bonjour', senderId: 7, senderName: 'Hôtel Essai')]);

  testWidgets('un message reçu se signale avec un motif', (tester) async {
    final messages = thread();
    final container = await pumpApp(tester, auth: FakeAuthRepository(restored: _user), messages: messages);
    container.read(routerProvider).go('/messages/booking/3');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('thread-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('menu-report')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('reason-scam')));
    await tester.ensureVisible(find.byKey(const Key('report-send')));
    await tester.tap(find.byKey(const Key('report-send')));
    await tester.pumpAndSettle();

    expect(messages.reports, [(41, 'scam', false)]);
    expect(find.text(l10n.msgReported), findsOneWidget);
  });

  testWidgets('bloquer demande une confirmation', (tester) async {
    final messages = thread();
    final container = await pumpApp(tester, auth: FakeAuthRepository(restored: _user), messages: messages);
    container.read(routerProvider).go('/messages/booking/3');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('thread-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('menu-block')));
    await tester.pumpAndSettle();
    expect(messages.blockedFrom, isEmpty);
    await tester.tap(find.byKey(const Key('block-confirm')));
    await tester.pumpAndSettle();

    expect(messages.blockedFrom, [41]);
  });

  testWidgets('un avis se signale après confirmation, pour une personne connectée', (tester) async {
    final reviews = FakeReviewRepository();
    final detail = sampleDetail();
    final id = detail.reviews.first.id!;
    final container = await pumpApp(tester, auth: FakeAuthRepository(restored: _user), reviews: reviews, accommodations: FakeAccommodationRepository(cities: sampleCities, accommodations: sampleAccommodations, details: {detail.id: detail}));
    container.read(routerProvider).go('/accommodations/${detail.id}');
    await tester.pumpAndSettle();

    final button = find.byKey(Key('review-report-$id'));
    await tester.scrollUntilVisible(button, 400, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(reviews.reported, isEmpty);
    await tester.tap(find.byKey(const Key('review-report-confirm')));
    await tester.pumpAndSettle();

    expect(reviews.reported, [id]);
  });

  testWidgets('une personne bloquée peut être débloquée', (tester) async {
    final messages = FakeMessageRepository()..blockedList = const [BlockedUser(id: 7, name: 'Hôtel Essai')];
    final container = await pumpApp(tester, auth: FakeAuthRepository(restored: _user), messages: messages);
    container.read(routerProvider).go('/me/blocked');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('unblock-7')));
    await tester.pumpAndSettle();

    expect(messages.unblocked, [7]);
    expect(find.text(l10n.blockedEmpty), findsOneWidget);
  });
}
