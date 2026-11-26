import '../../../core/json.dart';

DateTime? toDate(Object? value) => value is String ? DateTime.tryParse(value)?.toLocal() : null;

List<Map<String, dynamic>> toMaps(Object? value) => value is List ? value.whereType<Map<String, dynamic>>().toList() : const [];

/// État des pièces d'identité (le serveur n'expose jamais les chemins des fichiers).
class IdentityStatus {
  const IdentityStatus({this.type, this.number, this.submitted = false, this.verified = false});

  final String? type;
  final String? number;
  final bool submitted;
  final bool verified;

  factory IdentityStatus.fromJson(Map<String, dynamic> j) =>
      IdentityStatus(type: toText(j['id_type']), number: toText(j['id_number']), submitted: toBool(j['submitted']), verified: toBool(j['verified']));
}

class Voucher {
  const Voucher({required this.code, required this.percent, required this.status, this.expiresAt});

  final String code;
  final double percent;
  final String status; // available | used | expired
  final DateTime? expiresAt;

  factory Voucher.fromJson(Map<String, dynamic> j) =>
      Voucher(code: toText(j['code']) ?? '', percent: toDouble(j['discount_percent']) ?? 0, status: toText(j['status']) ?? '', expiresAt: toDate(j['expires_at']));
}

class RewardTier {
  const RewardTier({required this.id, required this.points, required this.percent, required this.claimable});

  final int id;
  final int points;
  final double percent;
  final bool claimable;

  factory RewardTier.fromJson(Map<String, dynamic> j) => RewardTier(
      id: toInt(j['id']) ?? 0, points: toInt(j['points_required']) ?? 0, percent: toDouble(j['discount_percent']) ?? 0, claimable: toBool(j['claimable']));
}

/// Bloc réservé aux ambassadeurs désignés par l'administration.
class Ambassador {
  const Ambassador({required this.code, required this.link, required this.name, this.clicks = 0, this.signups = 0, this.bookings = 0, this.points = 0});

  final String code;
  final String link;
  final String name;
  final int clicks;
  final int signups;
  final int bookings;
  final int points;

  factory Ambassador.fromJson(Map<String, dynamic> j) {
    final stats = j['stats'] is Map<String, dynamic> ? j['stats'] as Map<String, dynamic> : const <String, dynamic>{};

    return Ambassador(
      code: toText(j['code']) ?? '',
      link: toText(j['link']) ?? '',
      name: toText(j['poster_name']) ?? '',
      clicks: toInt(stats['clicks']) ?? 0,
      signups: toInt(stats['signups']) ?? 0,
      bookings: toInt(stats['bookings']) ?? 0,
      points: toInt(stats['points_awarded']) ?? 0,
    );
  }
}

class Loyalty {
  const Loyalty({
    this.tier,
    this.nextTier,
    this.pointsToNext,
    this.nextTierMinPoints,
    this.pointsLifetime = 0,
    this.pointsBalance = 0,
    this.referralCode,
    this.referralLink,
    this.bonusSponsor = 0,
    this.bonusGodchild = 0,
    this.ambassador,
    this.rewards = const [],
    this.vouchers = const [],
    this.welcomeDiscounts = const [],
  });

  final String? tier;
  final String? nextTier;
  final int? pointsToNext;
  final int? nextTierMinPoints;
  final int pointsLifetime;
  final int pointsBalance;
  final String? referralCode;
  final String? referralLink;
  final int bonusSponsor;
  final int bonusGodchild;
  final Ambassador? ambassador;
  final List<RewardTier> rewards;
  final List<Voucher> vouchers;
  final List<(String, double)> welcomeDiscounts;

  /// Avancement vers le niveau suivant, de 0 à 1.
  double get progress => nextTierMinPoints == null || nextTierMinPoints! <= 0 ? 1 : (pointsLifetime / nextTierMinPoints!).clamp(0, 1).toDouble();

  factory Loyalty.fromJson(Map<String, dynamic> j) {
    final tier = j['tier'] is Map ? j['tier'] as Map : null;
    final next = j['next_tier'] is Map ? j['next_tier'] as Map : null;

    return Loyalty(
      tier: toText(tier?['label']),
      nextTier: toText(next?['label']),
      pointsToNext: toInt(next?['points_remaining']),
      nextTierMinPoints: toInt(next?['min_points']),
      pointsLifetime: toInt(j['points_lifetime']) ?? 0,
      pointsBalance: toInt(j['points_balance']) ?? 0,
      referralCode: toText(j['referral_code']),
      referralLink: toText(j['referral_link']),
      bonusSponsor: toInt(j['referral_bonus_parrain']) ?? 0,
      bonusGodchild: toInt(j['referral_bonus_filleul']) ?? 0,
      ambassador: j['ambassador'] is Map<String, dynamic> ? Ambassador.fromJson(j['ambassador'] as Map<String, dynamic>) : null,
      rewards: toMaps(j['reward_tiers']).map(RewardTier.fromJson).toList(),
      vouchers: toMaps(j['vouchers']).map(Voucher.fromJson).toList(),
      welcomeDiscounts: toMaps(j['welcome_discounts']).map((d) => (toText(d['label']) ?? '', toDouble(d['percent']) ?? 0)).toList(),
    );
  }
}

class PaymentLine {
  const PaymentLine({required this.amount, required this.status, this.place, this.method, this.date, this.bookingId});

  final double amount;
  final String status; // completed | pending | failed | refunded
  final String? place;
  final String? method;
  final DateTime? date;
  final int? bookingId;

  factory PaymentLine.fromJson(Map<String, dynamic> j) => PaymentLine(
      amount: toDouble(j['amount']) ?? 0,
      status: toText(j['status']) ?? 'pending',
      place: toText((j['accommodation'] as Map?)?['name']),
      method: toText(j['payment_method']),
      date: toDate(j['paid_at']) ?? toDate(j['created_at']),
      bookingId: toInt(j['booking_id']));
}

class Wallet {
  const Wallet({this.payments = const [], this.totalPaid = 0, this.credit = 0});

  final List<PaymentLine> payments;
  final double totalPaid;
  final double credit;
}
