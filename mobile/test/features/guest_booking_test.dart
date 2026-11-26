import 'package:bosejour/core/network/api_exception.dart';
import 'package:bosejour/core/router/app_router.dart';
import 'package:bosejour/features/bookings/data/booking_repository.dart';
import 'package:bosejour/features/bookings/data/guest_bookings.dart';
import 'package:bosejour/features/bookings/domain/booking.dart';
import 'package:bosejour/features/payments/data/payment_repository.dart';
import 'package:bosejour/features/payments/domain/payment_models.dart';
import 'package:bosejour/l10n/app_localizations.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';

const _saved = GuestBooking(id: 1871, token: 'jeton-secret', email: 'awa@example.com');

void main() {
  final l10n = lookupAppLocalizations(const Locale('fr'));
  Dio dio(FakeAdapter a) => Dio(BaseOptions(baseUrl: 'https://api.test/api'))..httpClientAdapter = a;

  group('Accès sans compte', () {
    test('le téléphone garde les jetons, sans doublon, et ignore un contenu abîmé', () async {
      final store = MemoryGuestBookingStore('pas du json');
      expect(await store.read(), isEmpty);

      await store.add(_saved);
      await store.add(const GuestBooking(id: 2, token: 'b', email: 'x@y.z'));
      await store.add(_saved);
      expect((await store.read()).map((b) => b.id), [1871, 2]);

      await store.remove(2);
      expect((await store.read()).single.token, 'jeton-secret');
    });

    test('la réservation est désignée par son jeton, pour la lire, la payer et l\'annuler', () async {
      final adapter = FakeAdapter({
        'GET /bookings/jeton-secret': ok({'id': 1871, 'status': 'pending', 'check_in': '2026-12-12', 'check_out': '2026-12-14', 'guests': 2, 'total_price': 95000, 'accommodation': {'name': 'Hôtel'}}),
        'POST /bookings/jeton-secret/guest-cancel': ok({'message': 'ok'}),
        'POST /bookings/jeton-secret/payment/initiate': ok({'payment': {'id': 7}, 'link': 'https://pay.example'}),
      });
      Future<GuestBooking?> access(int id) async => id == _saved.id ? _saved : null;
      final bookings = ApiBookingRepository(dio(adapter), l10n, guest: access);

      expect((await bookings.detail(1871)).accommodationName, 'Hôtel');
      await bookings.cancel(1871, 'Empêchement');
      final init = await ApiPaymentRepository(dio(adapter), l10n, guest: access).initiate(1871, method: 'wave-ci', plan: PaymentPlan.full);

      expect(init.paymentId, 7);
      expect(adapter.requests[1].data, {'email': 'awa@example.com'});
    });

    test('un compte connecté garde le numéro de réservation', () async {
      final adapter = FakeAdapter({'POST /bookings/5/payment/initiate': ok({'payment': {'id': 7}, 'link': 'https://pay.example'})});

      await ApiPaymentRepository(dio(adapter), l10n, guest: (_) async => null).initiate(5, method: 'wave-ci', plan: PaymentPlan.full);

      expect(adapter.requests.single.path, '/bookings/5/payment/initiate');
    });

    test('sans compte, le repli vers la passerelle prouve son droit avec le jeton', () async {
      final adapter = FakeAdapter({'POST /payments/7/process': ok({'link': 'https://pay.example'})});
      Future<GuestBooking?> access(int id) async => id == _saved.id ? _saved : null;

      await ApiPaymentRepository(dio(adapter), l10n, guest: access).link(7, 'wave-ci', bookingId: 1871);

      expect(adapter.requests.single.data, {'payment_method': 'wave-ci', 'booking_token': 'jeton-secret'});
    });
  });

  group('Écrans d\'un visiteur', () {
    Future<dynamic> open(WidgetTester tester, {required GuestBookingStore store, FakeBookingRepository? bookings, String path = '/bookings'}) async {
      final container = await pumpApp(tester, guestStore: store, bookings: bookings);
      container.read(routerProvider).go(path);
      await tester.pumpAndSettle();

      return container;
    }

    testWidgets('sans réservation sur le téléphone : connexion et « Retrouver ma réservation »', (tester) async {
      await open(tester, store: MemoryGuestBookingStore());

      expect(find.text(l10n.bookingsLoginPrompt), findsOneWidget);
      expect(find.byKey(const Key('bookings-find')), findsOneWidget);
    });

    testWidgets('sa réservation apparaît dans l\'onglet Réservations', (tester) async {
      final store = MemoryGuestBookingStore();
      await store.add(_saved);
      await open(tester, store: store, bookings: FakeBookingRepository(bookings: [sampleBooking(status: BookingStatus.pending, paymentStatus: 'pending', paid: 0, code: null)]));

      expect(find.byKey(const Key('bookings-guest-note')), findsOneWidget);
      expect(find.byKey(const Key('booking-1871')), findsOneWidget);
    });

    testWidgets('une réservation disparue du serveur est retirée du téléphone', (tester) async {
      final store = MemoryGuestBookingStore();
      await store.add(_saved);
      await open(tester, store: store, bookings: FakeBookingRepository(detailError: ApiException(ApiErrorKind.rejected, 'Réservation introuvable.', statusCode: 404)));

      expect(await store.read(), isEmpty);
      expect(find.text(l10n.bookingsLoginPrompt), findsOneWidget);
    });

    testWidgets('à payer : bouton Payer et annulation, pas de messagerie', (tester) async {
      final store = MemoryGuestBookingStore();
      await store.add(_saved);
      await open(tester, store: store, path: '/bookings/1871', bookings: FakeBookingRepository(bookings: [sampleBooking(status: BookingStatus.pending, paymentStatus: 'pending', paid: 0, code: null)]));

      await tester.scrollUntilVisible(find.byKey(const Key('booking-cancel')), 200, scrollable: find.byType(Scrollable).last);
      expect(find.byKey(const Key('booking-cancel')), findsOneWidget);
      expect(find.byKey(const Key('booking-message')), findsNothing);
    });

    testWidgets('déjà payée : le code d\'arrivée s\'affiche, l\'annulation passe par l\'assistance', (tester) async {
      final store = MemoryGuestBookingStore();
      await store.add(_saved);
      await open(tester, store: store, path: '/bookings/1871', bookings: FakeBookingRepository(bookings: [sampleBooking()]));

      expect(find.byKey(const Key('booking-code')), findsOneWidget);
      await tester.scrollUntilVisible(find.byKey(const Key('guest-cancel-note')), 200, scrollable: find.byType(Scrollable).last);
      expect(find.byKey(const Key('booking-cancel')), findsNothing);
    });
  });
}
