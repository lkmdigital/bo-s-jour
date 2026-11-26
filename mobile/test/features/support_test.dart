import 'package:bosejour/core/router/app_router.dart';
import 'package:bosejour/features/update/update_gate.dart';
import 'package:bosejour/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('fr'));

  test('comparaison de versions : le numéro de compilation ne compte pas', () {
    expect(isOlderVersion('1.0.0+9', '1.0.1'), isTrue);
    expect(isOlderVersion('1.2.0+1', '1.2.0'), isFalse);
    expect(isOlderVersion('2.0.0', '1.9.9'), isFalse);
    expect(isOlderVersion('1.9.0', '1.10.0'), isTrue);
    expect(isOlderVersion('1.0.0+1', '0.0.0'), isFalse);
  });

  testWidgets('une version trop ancienne est invitée à se mettre à jour', (tester) async {
    openedUrls.clear();
    await pumpApp(tester, remoteConfig: const AppRemoteConfig(minVersion: '9.0.0', storeAndroid: 'https://play.example/app', storeIos: 'https://apps.example/app'));

    expect(find.text(l10n.updateTitle), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    await tester.tap(find.byKey(const Key('update-store')));
    expect(openedUrls, hasLength(1));
  });

  testWidgets('un visiteur retrouve sa réservation et arrive sur sa page', (tester) async {
    openedUrls.clear();
    final support = FakeSupportRepository();
    final container = await pumpApp(tester, support: support);
    container.read(routerProvider).go('/find-booking');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('find-submit')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.findIncomplete), findsOneWidget);

    await tester.enterText(find.byKey(const Key('find-reference')), 'BS-1');
    await tester.enterText(find.byKey(const Key('find-email')), 'awa@example.com');
    await tester.tap(find.byKey(const Key('find-submit')));
    await tester.pumpAndSettle();

    expect(support.lookups.single, ('BS-1', 'awa@example.com'));
    expect(openedUrls.single.path, '/bookings/jeton123');
  });

  testWidgets('l\'aide propose d\'appeler et envoie un message complet', (tester) async {
    openedUrls.clear();
    final support = FakeSupportRepository(phone: '+225 07 01 02 03 04');
    final container = await pumpApp(tester, support: support);
    container.read(routerProvider).go('/help');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('help-call')));
    expect(openedUrls.single.toString(), 'tel:+2250701020304');
    await tester.enterText(find.byKey(const Key('help-name')), 'Awa');
    await tester.enterText(find.byKey(const Key('help-email')), 'awa@example.com');
    await tester.enterText(find.byKey(const Key('help-message')), 'Ma réservation ne s\'affiche pas.');
    await tester.ensureVisible(find.byKey(const Key('help-send')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('help-send')));
    await tester.pumpAndSettle();

    expect(support.messages.single.$2, 'awa@example.com');
  });

  testWidgets('les filtres et le tri de la recherche sont transmis', (tester) async {
    final repository = FakeAccommodationRepository(cities: sampleCities, accommodations: sampleAccommodations);
    final container = await pumpApp(tester, accommodations: repository);
    container.read(routerProvider).go('/explore');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('type-hotel')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('sort')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.sortPriceUp));
    await tester.pumpAndSettle();

    expect(repository.filters.last, ('hotel', 'price_asc'));
  });
}
