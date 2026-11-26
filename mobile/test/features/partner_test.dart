import 'package:bosejour/core/network/api_exception.dart';
import 'package:bosejour/core/router/app_router.dart';
import 'package:bosejour/features/auth/domain/user.dart';
import 'package:bosejour/features/bookings/domain/booking.dart';
import 'package:bosejour/features/partner/data/partner_repository.dart';
import 'package:bosejour/features/partner/domain/partner_models.dart';
import 'package:bosejour/l10n/app_localizations.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';

const _host = User(id: 9, name: 'Koffi Yao', email: 'koffi@example.com', role: 'host');

PartnerBooking _booking({int id = 51, BookingStatus status = BookingStatus.awaitingHost, int inDays = 10}) {
  final today = DateTime.now();
  final from = DateTime(today.year, today.month, today.day + inDays);

  return PartnerBooking(id: id, status: status, checkIn: from, checkOut: DateTime(from.year, from.month, from.day + 2), place: 'Hôtel Les Cocotiers', guestName: 'Awa Koné', guestPhone: '+225 07 00 00 00 00', total: 95000);
}

void main() {
  final l10n = lookupAppLocalizations(const Locale('fr'));

  group('Modèles et réseau simulé', () {
    Dio dio(FakeAdapter a) => Dio(BaseOptions(baseUrl: 'https://api.test/api'))..httpClientAdapter = a;

    test('une réservation du serveur donne le client, les dates et le statut', () async {
      final adapter = FakeAdapter({
        'GET /bookings': ok({'data': [{'id': 4, 'status': 'awaiting_host_confirmation', 'check_in': '2026-12-12T00:00:00.000000Z', 'check_out': '2026-12-15T00:00:00.000000Z', 'guests': 2, 'total_price': '150000.00', 'user': {'name': 'Awa', 'phone': '+22501'}, 'accommodation': {'name': 'Lodge'}, 'confirmation_code': 'ABCD1234'}]})
      });

      final b = (await ApiPartnerRepository(dio(adapter), l10n).bookings()).single;

      expect(b.awaitingAnswer, isTrue);
      expect(b.checkIn, DateTime(2026, 12, 12));
      expect(b.nights, 3);
      expect(b.guestName, 'Awa');
    });

    test('fermer des jours envoie « blocked » sans prix ; le code d\'arrivée part en majuscules', () async {
      final adapter = FakeAdapter({'POST /accommodations/3/rooms/8/availability/bulk': ok({}), 'POST /host/check-in': ok({'booking': {'accommodation': {'name': 'Lodge'}}})});
      final repository = ApiPartnerRepository(dio(adapter), l10n);

      await repository.setDays(3, 8, DateTime(2026, 12, 1), DateTime(2026, 12, 3), open: false);
      final place = await repository.checkIn(' abcd1234 ');

      expect(adapter.requests.first.data, {'start_date': '2026-12-01', 'end_date': '2026-12-03', 'status': 'blocked'});
      expect(adapter.requests.last.data, {'confirmation_code': 'ABCD1234'});
      expect(place, 'Lodge');
    });
  });

  Future<dynamic> open(WidgetTester tester, FakePartnerRepository repository, [String path = '/']) async {
    final container = await pumpApp(tester, auth: FakeAuthRepository(restored: _host), partner: repository);
    if (path != '/') {
      container.read(routerProvider).go(path);
      await tester.pumpAndSettle();
    }

    return container;
  }

  Future<void> show(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }

  group('Espace partenaire', () {
    testWidgets('un partenaire arrive sur son tableau de bord, sans Bo, avec ses onglets', (tester) async {
      await open(tester, FakePartnerRepository(items: [_booking()]));

      expect(find.text(l10n.partnerHello('Koffi')), findsOneWidget);
      expect(find.text(l10n.partnerRequests(1)), findsOneWidget);
      expect(find.text(l10n.navCalendar), findsOneWidget);
      expect(find.byKey(const Key('bo-launcher')), findsNothing);
    });

    testWidgets('accepter demande une confirmation puis retire la demande', (tester) async {
      final repository = FakePartnerRepository(items: [_booking()]);
      await open(tester, repository);
      await show(tester, find.byKey(const Key('accept-51')));
      await tester.tap(find.byKey(const Key('accept-51')));
      await tester.pumpAndSettle();
      expect(repository.approved, isEmpty);

      await tester.tap(find.byKey(const Key('approve-confirm')));
      await tester.pumpAndSettle();

      expect(repository.approved, [51]);
      expect(find.text(l10n.partnerNoRequest), findsOneWidget);
    });

    testWidgets('refuser envoie le motif ; un refus du serveur s\'affiche', (tester) async {
      final repository = FakePartnerRepository(items: [_booking()]);
      await open(tester, repository);
      await show(tester, find.byKey(const Key('refuse-51')));
      await tester.tap(find.byKey(const Key('refuse-51')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('refuse-reason')), 'Complet');
      await tester.tap(find.byKey(const Key('refuse-confirm')));
      await tester.pumpAndSettle();
      expect(repository.refused.single, (51, 'Complet'));

      repository
        ..items = [_booking(id: 52)]
        ..error = ApiException(ApiErrorKind.rejected, 'Vous avez déjà accepté une autre demande.');
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 600));
      await tester.pumpAndSettle();
      await show(tester, find.byKey(const Key('accept-52')));
      await tester.tap(find.byKey(const Key('accept-52')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('approve-confirm')));
      await tester.pumpAndSettle();
      expect(find.text('Vous avez déjà accepté une autre demande.'), findsOneWidget);
    });

    testWidgets('le code d\'arrivée doit compter 8 caractères', (tester) async {
      final repository = FakePartnerRepository();
      await open(tester, repository, '/partner/check-in');
      await tester.enterText(find.byKey(const Key('checkin-code')), 'ABC');
      await tester.tap(find.byKey(const Key('checkin-submit')));
      await tester.pumpAndSettle();
      expect(repository.checkIns, isEmpty);

      await tester.enterText(find.byKey(const Key('checkin-code')), 'ABCD1234');
      await tester.tap(find.byKey(const Key('checkin-submit')));
      await tester.pumpAndSettle();
      expect(repository.checkIns, ['ABCD1234']);
      expect(find.textContaining(l10n.checkInDone), findsOneWidget);
    });

    testWidgets('le calendrier ferme les jours choisis', (tester) async {
      final repository = FakePartnerRepository(places: const [Establishment(id: 3, name: 'Lodge')], roomList: const [PartnerRoom(id: 8, name: 'Suite')]);
      await open(tester, repository, '/explore');
      await tester.tap(find.byKey(const Key('month-next')));
      await tester.pumpAndSettle();
      await show(tester, find.byKey(const Key('day-10')));
      await tester.tap(find.byKey(const Key('day-10')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('day-12')));
      await tester.pumpAndSettle();
      await show(tester, find.byKey(const Key('calendar-close')));
      await tester.tap(find.byKey(const Key('calendar-close')));
      await tester.pumpAndSettle();

      final change = repository.days.single;
      expect((change.$1, change.$2, change.$3.day, change.$4.day, change.$5), (3, 8, 10, 12, false));
    });

    testWidgets('la fiche d\'une réservation confirmée permet d\'appeler le client', (tester) async {
      openedUrls.clear();
      await open(tester, FakePartnerRepository(items: [_booking(status: BookingStatus.confirmed)]), '/bookings/51');
      await show(tester, find.byKey(const Key('call-guest')));
      await tester.tap(find.byKey(const Key('call-guest')));

      expect(openedUrls.single.toString(), 'tel:+2250700000000');
    });

    testWidgets('répondre à un avis', (tester) async {
      final repository = FakePartnerRepository(reviewList: const [HostReview(id: 6, rating: 4, comment: 'Bien', place: 'Lodge')]);
      await open(tester, repository, '/partner/reviews');
      await tester.tap(find.byKey(const Key('reply-6')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('reply-text')), 'Merci !');
      await tester.tap(find.byKey(const Key('reply-send')));
      await tester.pumpAndSettle();

      expect(repository.replies.single, (6, 'Merci !'));
    });

    testWidgets('un reversement ne dépasse pas le disponible et demande une confirmation', (tester) async {
      final repository = FakePartnerRepository(money: const Earnings(available: 40000));
      await open(tester, repository, '/partner/earnings');
      await tester.enterText(find.byKey(const Key('withdraw-amount')), '50000');
      await tester.tap(find.byKey(const Key('withdraw-submit')));
      await tester.pumpAndSettle();
      expect(find.text(l10n.earningsAmountError), findsOneWidget);

      await tester.enterText(find.byKey(const Key('withdraw-amount')), '30000');
      await tester.tap(find.byKey(const Key('withdraw-submit')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('withdraw-confirm')));
      await tester.pumpAndSettle();

      expect(repository.withdrawals, [30000]);
    });

    testWidgets('le compte partenaire propose ses rubriques et pas la fidélité', (tester) async {
      await open(tester, FakePartnerRepository(), '/account');

      expect(find.byKey(const Key('menu-places')), findsOneWidget);
      expect(find.byKey(const Key('menu-loyalty')), findsNothing);
    });
  });
}
