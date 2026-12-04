import 'dart:convert';
import 'dart:io';

import 'package:bosejour/app.dart';
import 'package:bosejour/features/account/data/account_repository.dart';
import 'package:bosejour/features/account/domain/account_models.dart';
import 'package:bosejour/features/favorites/favorites.dart';
import 'package:bosejour/features/messages/messages.dart';
import 'package:bosejour/features/notifications/notifications.dart';
import 'package:bosejour/features/partner/data/partner_repository.dart';
import 'package:bosejour/features/partner/domain/partner_models.dart';
import 'package:bosejour/features/reviews/reviews.dart';
import 'package:bosejour/features/support/support.dart';
import 'package:bosejour/features/update/update_gate.dart';
import 'package:bosejour/shared/media/image_pick.dart';
import 'package:bosejour/core/network/providers.dart';
import 'package:bosejour/core/storage/token_storage.dart';
import 'package:bosejour/features/accommodations/data/accommodation_repository.dart';
import 'package:bosejour/core/network/api_exception.dart';
import 'package:bosejour/features/accommodations/domain/accommodation.dart';
import 'package:bosejour/features/accommodations/domain/accommodation_detail.dart';
import 'package:bosejour/features/assistant/data/assistant_repository.dart';
import 'package:bosejour/features/assistant/data/bo_consent.dart';
import 'package:bosejour/features/assistant/domain/bo_models.dart';
import 'package:bosejour/features/auth/data/auth_repository.dart';
import 'package:bosejour/features/payments/presentation/payment_flow_screen.dart';
import 'package:bosejour/features/bookings/data/booking_repository.dart';
import 'package:bosejour/features/bookings/data/guest_bookings.dart';
import 'package:bosejour/features/bookings/domain/booking.dart';
import 'package:bosejour/features/bookings/domain/booking_request.dart';
import 'package:bosejour/features/bookings/domain/price_quote.dart';
import 'package:bosejour/features/payments/data/payment_repository.dart';
import 'package:bosejour/features/payments/domain/payment_models.dart';
import 'package:bosejour/features/auth/domain/user.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Faux serveur : répond selon « MÉTHODE /chemin » sans aucun réseau.
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.routes);

  /// « POST /login » → (code HTTP, corps JSON). Une exception lancée simule une panne réseau.
  final Map<String, (int, Object?) Function(RequestOptions)> routes;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    requests.add(options);
    final handler = routes['${options.method} ${options.path}'];
    if (handler == null) return ResponseBody.fromString(jsonEncode({'message': 'introuvable'}), 404, headers: _json);
    final (status, body) = handler(options);

    return ResponseBody.fromString(jsonEncode(body), status, headers: _json);
  }

  static const _json = {Headers.contentTypeHeader: ['application/json']};

  @override
  void close({bool force = false}) {}
}

(int, Object?) Function(RequestOptions) ok(Object? body) => (_) => (200, body);
(int, Object?) Function(RequestOptions) status(int code, Object? body) => (_) => (code, body);
(int, Object?) Function(RequestOptions) offline() => (o) => throw DioException(requestOptions: o, type: DioExceptionType.connectionError);

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.restored, this.loginResult, this.loginError, this.registerError, this.otpError, this.referral = const ReferralInfo(valid: false)});

  User? restored;
  LoginResult? loginResult;
  Object? loginError;
  Object? registerError;
  Object? otpError;
  Object? twoFactorError;
  ReferralInfo referral;
  int logouts = 0;
  final List<(String, String)> logins = [];
  final List<RegisterRequest> registrations = [];
  final List<(int, String)> otpAttempts = [];
  final List<String> resends = [];
  final List<String> forgotten = [];
  final List<(String, String?, String?)> twoFactorAttempts = [];
  final List<String> referralLookups = [];

  @override
  Future<User?> restore() async => restored;

  @override
  Future<LoginResult> login(String email, String password) async {
    logins.add((email, password));
    if (loginError != null) throw loginError!;

    return loginResult ?? LoginSuccess(traveler);
  }

  @override
  Future<PendingVerification> register(RegisterRequest request) async {
    registrations.add(request);
    if (registerError != null) throw registerError!;

    return PendingVerification(userId: 42, email: request.email.trim());
  }

  @override
  Future<User> verifyOtp(int userId, String code) async {
    otpAttempts.add((userId, code));
    if (otpError != null) throw otpError!;

    return traveler;
  }

  @override
  Future<void> resendOtp(String email) async => resends.add(email);

  @override
  Future<User> completeTwoFactor(String tempToken, {String? code, String? recoveryCode}) async {
    twoFactorAttempts.add((tempToken, code, recoveryCode));
    if (twoFactorError != null) throw twoFactorError!;

    return traveler;
  }

  @override
  Future<void> forgotPassword(String email) async => forgotten.add(email);

  @override
  Future<ReferralInfo> resolveReferral(String code) async {
    referralLookups.add(code);

    return referral;
  }

  @override
  Future<void> logout() async => logouts++;
}

/// Faux assistant : Bo éteint par défaut (comme tant que l'administrateur n'a pas activé le module IA).
class FakeAssistantRepository implements AssistantRepository {
  FakeAssistantRepository({this.settingsValue = const AiSettings(), this.answers = const [], this.error, this.delay = Duration.zero});

  /// Temps de réflexion simulé (pour voir les trois points).
  final Duration delay;

  AiSettings settingsValue;
  final List<BoAnswer> answers;
  Object? error;
  final List<(String, List<({String role, String content})>)> asked = [];

  @override
  Future<AiSettings> settings() async => settingsValue;

  @override
  Future<BoAnswer> ask(String question, List<({String role, String content})> history) async {
    asked.add((question, history));
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (error != null) throw error!;

    return answers[(asked.length - 1).clamp(0, answers.length - 1)];
  }
}

class FakeAccommodationRepository implements AccommodationRepository {
  FakeAccommodationRepository({this.cities = const [], this.accommodations = const [], this.details = const {}, this.error});

  final List<City> cities;
  final List<Accommodation> accommodations;

  /// Fiches complètes par identifiant ; une fiche absente répond 404, comme le serveur pour un établissement non publié.
  final Map<int, AccommodationDetail> details;
  Object? error;
  final List<String?> searches = [];
  final List<(String?, String?)> filters = [];

  @override
  Future<List<City>> topCities() async {
    if (error != null) throw error!;

    return cities;
  }

  @override
  Future<List<Accommodation>> list({String? search, int perPage = 20, String? type, String? sort}) async {
    searches.add(search);
    filters.add((type, sort));
    if (error != null) throw error!;
    final q = (search ?? '').toLowerCase();

    return accommodations.where((a) => q.isEmpty || a.name.toLowerCase().contains(q) || a.city.toLowerCase().contains(q)).toList();
  }

  final List<int> detailRequests = [];

  @override
  Future<AccommodationDetail> detail(int id) async {
    detailRequests.add(id);
    if (error != null) throw error!;

    return details[id] ?? (throw ApiException(ApiErrorKind.rejected, 'No query results for model [App\\Models\\Accommodation] $id', statusCode: 404));
  }
}

const traveler = User(id: 1, name: 'Awa Koné', email: 'awa@example.com', role: 'user');

const sampleCities = [
  City(name: 'Korhogo', count: 11, fromPrice: 10000),
  City(name: 'Abidjan', count: 2, fromPrice: 50000),
];

const sampleAccommodations = [
  Accommodation(id: 16, name: 'Hôtel yatchenin vallon', city: 'Abidjan', type: 'hotel', pricePerNight: 57000, reviews: 0),
  Accommodation(id: 1, name: 'Hôtel Ivoire Premium', city: 'Abidjan', type: 'hotel', pricePerNight: 33000, reviews: 2, rating: 4.5),
  Accommodation(id: 7, name: 'Villa Asili', city: 'Grand-Bassam', type: 'guesthouse', pricePerNight: 50000, reviews: 0),
];

/// Réponse réelle de l'API (test/fixtures), sans photos : les tests n'ont pas de réseau.
Map<String, dynamic> sampleDetailJson() {
  final json = jsonDecode(File('test/fixtures/accommodation_detail.json').readAsStringSync()) as Map<String, dynamic>;
  json['images'] = <Object>[];
  for (final room in json['rooms'] as List) {
    (room as Map<String, dynamic>)['images'] = <Object>[];
    room['primary_image'] = null;
  }

  return json;
}

AccommodationDetail sampleDetail({bool english = false}) => AccommodationDetail.fromJson(sampleDetailJson(), english: english);

const sampleListItem = Accommodation(id: 37, name: 'LE RANCH HOTEL SAN PEDRO', city: 'SAN PEDRO', type: 'hotel', pricePerNight: 65000, reviews: 1, rating: 4.5);

bool _fontsLoaded = false;

/// Charge les vraies polices de la marque : sans cela, les tests utilisent une police carrée bien plus large
/// (faux débordements) et les captures d'écran de test seraient illisibles.
Future<void> loadBrandFonts() async {
  if (_fontsLoaded) return;
  const families = {
    'DMSans': ['assets/fonts/DMSans-400.ttf', 'assets/fonts/DMSans-500.ttf', 'assets/fonts/DMSans-700.ttf'],
    'Baloo2': ['assets/fonts/Baloo2-700.ttf'],
    'DancingScript': ['assets/fonts/DancingScript-600.ttf'],
  };
  for (final entry in families.entries) {
    final loader = FontLoader(entry.key);
    for (final path in entry.value) {
      loader.addFont(rootBundle.load(path));
    }
    await loader.load();
  }
  _fontsLoaded = true;
}

/// Lance l'appli complète avec de faux dépôts de données.
Future<ProviderContainer> pumpApp(
  WidgetTester tester, {
  FakeAuthRepository? auth,
  FakeAccommodationRepository? accommodations,
  FakeAssistantRepository? assistant,
  FakeBookingRepository? bookings,
  FakePaymentRepository? payments,
  FakeAccountRepository? account,
  FakeNotificationRepository? notifications,
  FakeFavoriteRepository? favorites,
  FakeMessageRepository? messages,
  FakeReviewRepository? reviews,
  FakePartnerRepository? partner,
  FakeSupportRepository? support,
  GuestBookingStore? guestStore,
  AppRemoteConfig remoteConfig = const AppRemoteConfig(),
  BoConsentStore? boConsent,
  Size size = const Size(390, 844),
}) async {
  await loadBrandFonts();
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);

  final container = ProviderContainer(retry: (_, _) => null, overrides: [
    authRepositoryProvider.overrideWithValue(auth ?? FakeAuthRepository()),
    accommodationRepositoryProvider.overrideWithValue(accommodations ?? FakeAccommodationRepository(cities: sampleCities, accommodations: sampleAccommodations)),
    assistantRepositoryProvider.overrideWithValue(assistant ?? FakeAssistantRepository()),
    // Accord pour Bo déjà donné, sauf dans les tests qui portent sur la demande elle-même.
    boConsentStoreProvider.overrideWithValue(boConsent ?? MemoryBoConsentStore(true)),
    bookingRepositoryProvider.overrideWithValue(bookings ?? FakeBookingRepository()),
    paymentRepositoryProvider.overrideWithValue(payments ?? FakePaymentRepository()),
    accountRepositoryProvider.overrideWithValue(account ?? FakeAccountRepository()),
    notificationRepositoryProvider.overrideWithValue(notifications ?? FakeNotificationRepository()),
    favoriteRepositoryProvider.overrideWithValue(favorites ?? FakeFavoriteRepository()),
    messageRepositoryProvider.overrideWithValue(messages ?? FakeMessageRepository()),
    reviewRepositoryProvider.overrideWithValue(reviews ?? FakeReviewRepository()),
    photoPickerProvider.overrideWithValue(({required bool camera}) async => const PickedPhoto(bytes: [1, 2, 3], name: 'piece.jpg')),
    partnerRepositoryProvider.overrideWithValue(partner ?? FakePartnerRepository()),
    urlOpenerProvider.overrideWithValue((uri) async {
      openedUrls.add(uri);

      return true;
    }),
    tokenStorageProvider.overrideWithValue(MemoryTokenStorage()),
    localeProvider.overrideWithValue(const Locale('fr')),
    appVersionProvider.overrideWithValue('1.0.0+1'),
    guestBookingStoreProvider.overrideWithValue(guestStore ?? MemoryGuestBookingStore()),
    appRemoteConfigProvider.overrideWith((ref) async => remoteConfig),
    supportRepositoryProvider.overrideWithValue(support ?? FakeSupportRepository()),
  ]);
  addTearDown(container.dispose);

  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const BoSejourApp()));
  // Bo allumé : son orbe cligne en continu, `pumpAndSettle` ne s'arrêterait jamais.
  if (assistant?.settingsValue.enabled == true) {
    await tester.pump(const Duration(milliseconds: 400));
  } else {
    await tester.pumpAndSettle();
  }

  return container;
}

/// Faux service de réservation : aucune demande ne part vraiment (en production, une demande prévient l'hôte par e-mail, SMS et WhatsApp).
class FakeBookingRepository implements BookingRepository {
  FakeBookingRepository({this.quoteResult, this.createError, this.quoteError, this.bookings = const [], this.cancelError, this.cancelResult = const CancelResult(), this.detailError});

  final Object? detailError;

  final List<Booking> bookings;
  Object? cancelError;
  CancelResult cancelResult;
  final List<(int, String)> cancellations = [];

  PriceQuote? quoteResult;
  Object? quoteError;
  Object? createError;
  final List<QuoteParams> quotes = [];
  final List<BookingRequest> created = [];

  @override
  Future<PriceQuote> quote(QuoteParams params) async {
    quotes.add(params);
    if (quoteError != null) throw quoteError!;

    return quoteResult ?? sampleQuote;
  }

  @override
  Future<List<Booking>> mine() async => bookings;

  @override
  Future<Booking> detail(int id) async {
    if (detailError != null) throw detailError!;

    return bookings.firstWhere((b) => b.id == id);
  }

  @override
  Future<CancelResult> cancel(int id, String reason) async {
    cancellations.add((id, reason));
    if (cancelError != null) throw cancelError!;

    return cancelResult;
  }

  @override
  Future<CreatedBooking> create(BookingRequest request) async {
    created.add(request);
    if (createError != null) throw createError!;

    return const CreatedBooking(id: 1871, status: 'awaiting_host_confirmation', accessToken: 'tok', accommodationName: 'Hôtel');
  }
}

/// Réservation d'exemple : séjour dans 20 jours, confirmée et payée en intégral.
Booking sampleBooking({int id = 1871, BookingStatus status = BookingStatus.confirmed, int daysAhead = 20, String? paymentStatus = 'paid', num total = 108300, num? paid = 108300, String? code = 'BS-4Q7K', String name = 'Hôtel Les Cocotiers', int nights = 2, bool nonRefundable = false, int? hours = 48, String type = 'full', PaymentOptions? options}) {
  final from = DateTime.now().add(Duration(days: daysAhead));
  final checkIn = DateTime(from.year, from.month, from.day);

  return Booking(
    id: id, status: status, checkIn: checkIn, checkOut: checkIn.add(Duration(days: nights)), guests: 2, totalPrice: total, accommodationName: name, city: 'Grand-Bassam',
    paymentStatus: paymentStatus, paymentType: type, amountPaid: paid, confirmationCode: code, bookingNumber: 'BS-$id', accessToken: 'tok-$id',
    isNonRefundable: nonRefundable, cancellationHours: hours,
    paymentOptions: options ?? PaymentOptions.fromJson(const {
      'full_only': false,
      'options': {
        'full': {'label': 'Paiement intégral', 'amount': 108300, 'original_amount': 114000, 'discount_percent': 5},
        'guarantee': {'label': 'Garantie', 'amount': 57000, 'summary': '1re nuit', 'balance_at_hotel': 57000},
      },
    }),
  );
}

/// Devis réel (hôtel 16, deux nuits) : paiement intégral à −5 %, garantie = 1re nuit.
final sampleQuote = PriceQuote.fromJson(const {
  'effective_price_per_night': 57000,
  'nights': 2,
  'total': 114000,
  'extra_breakfast_total': 0,
  'cancellation_policy_hours': 48,
  'long_stay_discount': null,
  'referral_discount': null,
  'payment_options': {
    'full_only': false,
    'options': {
      'full': {'label': 'Paiement intégral', 'amount': 108300, 'original_amount': 114000, 'discount_percent': 5},
      'guarantee': {'label': 'Garantie de réservation', 'amount': 57000, 'summary': '1re nuit', 'balance_at_hotel': 57000},
    },
  },
});

/// Pages de paiement « ouvertes » pendant le test (aucun navigateur ne s'ouvre).
final List<Uri> openedUrls = [];

/// Fausse passerelle : aucun paiement réel ne part, jamais (un vrai paiement débite un vrai voyageur).
class FakePaymentRepository implements PaymentRepository {
  FakePaymentRepository({this.methodList = defaultMethods, this.initiation, this.initiateError, List<PaymentState>? states}) : states = states ?? [PaymentState.pending];

  final List<PaymentMethodInfo> methodList;
  PaymentInitiation? initiation;
  Object? initiateError;

  /// États renvoyés à chaque lecture, dans l'ordre ; le dernier se répète.
  final List<PaymentState> states;
  final List<(int, String, PaymentPlan)> initiations = [];
  final List<(int, String)> linkRequests = [];
  int statusReads = 0;

  @override
  Future<List<PaymentMethodInfo>> methods() async => methodList;

  @override
  Future<PaymentInitiation> initiate(int bookingId, {required String method, required PaymentPlan plan}) async {
    initiations.add((bookingId, method, plan));
    if (initiateError != null) throw initiateError!;

    return initiation ?? const PaymentInitiation(paymentId: 501, link: 'https://pay.example/checkout/abc');
  }

  @override
  Future<String?> link(int paymentId, String method, {required int bookingId}) async {
    linkRequests.add((paymentId, method));

    return 'https://pay.example/fallback';
  }

  @override
  Future<PaymentState> status(int paymentId) async {
    final i = statusReads < states.length ? statusReads : states.length - 1;
    statusReads++;

    return states[i];
  }
}

const defaultMethods = [
  PaymentMethodInfo(slug: 'wave-ci', name: 'Wave CI'),
  PaymentMethodInfo(slug: 'orange-ci', name: 'Orange CI'),
  PaymentMethodInfo(slug: 'mtn-ci', name: 'MTN MoMo'),
];

/// Doublures du compte : elles notent ce qui part vers le serveur.
class FakeAccountRepository implements AccountRepository {
  FakeAccountRepository({this.data = const {'first_name': 'Awa', 'last_name': 'Koné', 'phone': '+2250700000000'}, this.loyaltyResult = const Loyalty(), this.walletResult = const Wallet(), this.identityResult = const IdentityStatus(), this.error});

  final Map<String, dynamic> data;
  Loyalty loyaltyResult;
  Wallet walletResult;
  IdentityStatus identityResult;
  Object? error;
  final List<Map<String, dynamic>> updates = [];
  final List<(String, String)> passwords = [];
  final List<(String?, String?)> deletions = [];
  final List<(String, String, bool)> identities = [];
  final List<int> claims = [];
  int avatars = 0;

  void _fail() {
    if (error != null) throw error!;
  }

  @override
  Future<Map<String, dynamic>> profile() async => data;

  @override
  Future<void> updateProfile(Map<String, dynamic> d) async {
    _fail();
    updates.add(d);
  }

  @override
  Future<void> uploadAvatar(PickedPhoto photo) async => avatars++;

  @override
  Future<void> changePassword(String current, String next) async {
    _fail();
    passwords.add((current, next));
  }

  @override
  Future<void> deleteAccount({String? password, String? confirmation}) async {
    _fail();
    deletions.add((password, confirmation));
  }

  @override
  Future<IdentityStatus> identity() async => identityResult;

  @override
  Future<IdentityStatus> uploadIdentity({required String type, required String number, required PickedPhoto recto, PickedPhoto? verso}) async {
    _fail();
    identities.add((type, number, verso != null));

    return identityResult = IdentityStatus(type: type, number: number, submitted: true);
  }

  @override
  Future<Loyalty> loyalty() async => loyaltyResult;

  @override
  Future<void> claimVoucher(int rewardTierId) async {
    _fail();
    claims.add(rewardTierId);
  }

  @override
  Future<Wallet> wallet() async => walletResult;
}

class FakeNotificationRepository implements NotificationRepository {
  FakeNotificationRepository([this.items = const []]);

  List<AppNotification> items;
  final List<String> read = [];
  bool allRead = false;

  @override
  Future<(List<AppNotification>, int)> list() async => (items, allRead ? 0 : items.where((n) => !n.read && !read.contains(n.id)).length);

  @override
  Future<void> markRead(String id) async => read.add(id);

  @override
  Future<void> markAllRead() async => allRead = true;
}

class FakeFavoriteRepository implements FavoriteRepository {
  FakeFavoriteRepository({this.items = const [], this.error});

  final List<Favorite> items;
  Object? error;
  final List<(int, bool)> changes = [];

  @override
  Future<List<Favorite>> list() async => items;

  @override
  Future<Set<int>> ids() async => items.map((f) => f.id).toSet();

  @override
  Future<void> set(int accommodationId, bool favorite) async {
    if (error != null) throw error!;
    changes.add((accommodationId, favorite));
  }
}

class FakeMessageRepository implements MessageRepository {
  FakeMessageRepository({this.roots = const [], this.thread = const []});

  final List<Map<String, dynamic>> roots;
  List<ChatMessage> thread;
  final List<(int, String)> sentToBooking = [];
  final List<(int, String)> replies = [];
  final List<int> read = [];

  @override
  Future<List<Map<String, dynamic>>> inbox({required bool host}) async => roots;

  @override
  Future<List<ChatMessage>> bookingThread(int bookingId) async => thread;

  @override
  Future<void> sendToBooking(int bookingId, String body) async {
    sentToBooking.add((bookingId, body));
    thread = [...thread, ChatMessage(id: 900 + sentToBooking.length, body: body, senderId: 1)];
  }

  @override
  Future<void> reply(int rootId, String body, {required bool host}) async => replies.add((rootId, body));

  @override
  Future<void> markRead(int id, {required bool host}) async => read.add(id);

  final List<(int, String, bool)> reports = [];
  final List<int> blockedFrom = [];
  List<BlockedUser> blockedList = [];
  final List<int> unblocked = [];

  @override
  Future<void> report(int messageId, String reason, {bool block = false}) async => reports.add((messageId, reason, block));

  @override
  Future<void> block(int messageId) async => blockedFrom.add(messageId);

  @override
  Future<List<BlockedUser>> blocked() async => blockedList;

  @override
  Future<void> unblock(int userId) async {
    unblocked.add(userId);
    blockedList = blockedList.where((u) => u.id != userId).toList();
  }
}

class FakeReviewRepository implements ReviewRepository {
  FakeReviewRepository([this.result = const MyReviews()]);

  final MyReviews result;
  final List<(int, int, String)> sent = [];

  @override
  Future<MyReviews> mine() async => result;

  @override
  Future<void> submit(int accommodationId, int rating, String comment) async => sent.add((accommodationId, rating, comment));

  final List<int> reported = [];

  @override
  Future<void> report(int reviewId) async => reported.add(reviewId);
}

class FakePartnerRepository implements PartnerRepository {
  FakePartnerRepository({this.items = const [], this.places = const [], this.roomList = const [], this.reviewList = const [], this.money = const Earnings(), this.error});

  List<PartnerBooking> items;
  final List<Establishment> places;
  final List<PartnerRoom> roomList;
  final List<HostReview> reviewList;
  final Earnings money;
  Object? error;
  final List<int> approved = [];
  final List<(int, String)> refused = [];
  final List<String> checkIns = [];
  final List<(int, int, DateTime, DateTime, bool, double?)> days = [];
  final List<(int, String)> replies = [];
  final List<double> withdrawals = [];
  final Set<DateTime> closed = {};

  void _fail() {
    if (error != null) throw error!;
  }

  @override
  Future<PartnerStats> stats() async => const PartnerStats(revenueMonth: 250000, bookingsMonth: 4, occupancy: 62, rating: 4.5);

  @override
  Future<List<PartnerBooking>> bookings() async => items;

  @override
  Future<void> approve(int bookingId) async {
    _fail();
    approved.add(bookingId);
    items = items.where((b) => b.id != bookingId).toList();
  }

  @override
  Future<void> refuse(int bookingId, String reason) async {
    _fail();
    refused.add((bookingId, reason));
    items = items.where((b) => b.id != bookingId).toList();
  }

  @override
  Future<String> checkIn(String code) async {
    _fail();
    checkIns.add(code);

    return 'Hôtel Les Cocotiers';
  }

  @override
  Future<List<Establishment>> establishments() async => places;

  @override
  Future<List<PartnerRoom>> rooms(int accommodationId) async => roomList;

  @override
  Future<List<CalendarDay>> calendar(int accommodationId, int roomId, DateTime from, DateTime to) async =>
      [for (var d = from; !d.isAfter(to); d = DateTime(d.year, d.month, d.day + 1)) CalendarDay(date: d, status: closed.contains(d) ? 'blocked' : 'available', price: 20000)];

  @override
  Future<void> setDays(int accommodationId, int roomId, DateTime from, DateTime to, {required bool open, double? price}) async {
    _fail();
    days.add((accommodationId, roomId, from, to, open, price));
  }

  @override
  Future<List<HostReview>> reviews() async => reviewList;

  @override
  Future<void> reply(int reviewId, String text) async => replies.add((reviewId, text));

  @override
  Future<Earnings> earnings() async => money;

  @override
  Future<void> requestWithdrawal(double amount) async {
    _fail();
    withdrawals.add(amount);
  }
}

class FakeSupportRepository implements SupportRepository {
  FakeSupportRepository({this.phone, this.error});

  final String? phone;
  final Object? error;
  final List<(String, String, String)> messages = [];
  final List<(String, String)> lookups = [];

  @override
  Future<String?> supportPhone() async => phone;

  @override
  Future<void> contact({required String name, required String email, required String message}) async => messages.add((name, email, message));

  @override
  Future<String> findBooking(String reference, String email) async {
    if (error != null) throw error!;
    lookups.add((reference, email));

    return 'jeton123';
  }
}
