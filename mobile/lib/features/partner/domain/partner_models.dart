import '../../../core/json.dart';
import '../../account/domain/account_models.dart';
import '../../bookings/domain/booking.dart';

/// Une date « 2026-12-12 » ou « 2026-12-12T00:00:00Z » → le jour, sans décalage de fuseau.
DateTime? toDay(Object? value) {
  if (value is! String || value.length < 10) return null;

  return DateTime.tryParse(value.substring(0, 10));
}

/// Une réservation vue par le partenaire : le client, le séjour, les montants. Le code d'arrivée n'est jamais affiché :
/// c'est le client qui le donne à son arrivée.
class PartnerBooking {
  const PartnerBooking({
    required this.id,
    required this.status,
    required this.checkIn,
    required this.checkOut,
    required this.place,
    this.number,
    this.room,
    this.rooms = 1,
    this.guests = 1,
    this.total = 0,
    this.paymentStatus,
    this.guestName = '',
    this.guestPhone,
    this.requests,
    this.expiresAt,
    this.checkedInAt,
  });

  final int id;
  final BookingStatus status;
  final DateTime checkIn;
  final DateTime checkOut;
  final String place;
  final String? number;
  final String? room;
  final int rooms;
  final int guests;
  final double total;
  final String? paymentStatus;
  final String guestName;
  final String? guestPhone;
  final String? requests;
  final DateTime? expiresAt;
  final DateTime? checkedInAt;

  int get nights => checkOut.difference(checkIn).inDays;

  bool get awaitingAnswer => status == BookingStatus.awaitingHost;

  bool canCheckIn(DateTime now) => status == BookingStatus.confirmed && checkedInAt == null && checkOut.isAfter(DateTime(now.year, now.month, now.day));

  bool arrivesOn(DateTime day) => status == BookingStatus.confirmed && checkIn.year == day.year && checkIn.month == day.month && checkIn.day == day.day;

  factory PartnerBooking.fromJson(Map<String, dynamic> j) {
    final guest = j['user'] is Map ? j['user'] as Map : const {};
    final today = DateTime.now();

    return PartnerBooking(
      id: toInt(j['id']) ?? 0,
      status: Booking.fromJson({...j, 'accommodation': j['accommodation'] ?? const <String, dynamic>{}}).status,
      checkIn: toDay(j['check_in']) ?? today,
      checkOut: toDay(j['check_out']) ?? today,
      place: toText((j['accommodation'] as Map?)?['name']) ?? '',
      number: toText(j['booking_number']),
      room: toText((j['room'] as Map?)?['name']),
      rooms: toInt(j['rooms_quantity']) ?? 1,
      guests: toInt(j['guests']) ?? 1,
      total: toDouble(j['total_price']) ?? 0,
      paymentStatus: toText(j['payment_status']),
      guestName: toText(j['guest_name']) ?? toText(guest['name']) ?? '',
      guestPhone: toText(j['guest_phone']) ?? toText(guest['phone']),
      requests: toText(j['special_requests']),
      expiresAt: toDate(j['expires_at']),
      checkedInAt: toDate(j['checked_in_at']),
    );
  }
}

class PartnerStats {
  const PartnerStats({this.revenueMonth = 0, this.revenueGrowth = 0, this.bookingsMonth = 0, this.occupancy = 0, this.rating = 0, this.freeRooms = 0, this.upcoming = 0});

  final double revenueMonth;
  final double revenueGrowth;
  final int bookingsMonth;
  final double occupancy;
  final double rating;
  final int freeRooms;
  final int upcoming;

  factory PartnerStats.fromJson(Map<String, dynamic> j) => PartnerStats(
        revenueMonth: toDouble(j['revenue_this_month']) ?? 0,
        revenueGrowth: toDouble(j['revenue_growth']) ?? 0,
        bookingsMonth: toInt(j['bookings_this_month']) ?? 0,
        occupancy: toDouble(j['occupancy_rate']) ?? 0,
        rating: toDouble(j['average_rating']) ?? 0,
        freeRooms: toInt(j['available_rooms_now']) ?? 0,
        upcoming: toInt(j['upcoming_bookings']) ?? 0,
      );
}

class Establishment {
  const Establishment({required this.id, required this.name, this.city, this.status = '', this.rooms = 0, this.activeRooms = 0, this.image});

  final int id;
  final String name;
  final String? city;
  final String status;
  final int rooms;
  final int activeRooms;
  final String? image;

  factory Establishment.fromJson(Map<String, dynamic> j) {
    final images = toMaps(j['images']);
    final primary = images.where((i) => toBool(i['is_primary'])).firstOrNull ?? images.firstOrNull;

    return Establishment(
      id: toInt(j['id']) ?? 0,
      name: toText(j['name']) ?? '',
      city: toText(j['city']),
      status: toText(j['status']) ?? '',
      rooms: toInt(j['total_rooms_count']) ?? 0,
      activeRooms: toInt(j['active_rooms_count']) ?? 0,
      image: toText(primary?['url']),
    );
  }
}

class PartnerRoom {
  const PartnerRoom({required this.id, required this.name, this.quantity = 1, this.price = 0});

  final int id;
  final String name;
  final int quantity;
  final double price;

  factory PartnerRoom.fromJson(Map<String, dynamic> j) =>
      PartnerRoom(id: toInt(j['id']) ?? 0, name: toText(j['name']) ?? '', quantity: toInt(j['quantity']) ?? 1, price: toDouble(j['price_per_night']) ?? 0);
}

class CalendarDay {
  const CalendarDay({required this.date, required this.status, required this.price});

  final DateTime date;
  final String status; // available | occupied | blocked | maintenance
  final double price;

  bool get open => status == 'available';

  factory CalendarDay.fromJson(Map<String, dynamic> j) =>
      CalendarDay(date: toDay(j['date']) ?? DateTime(2000), status: toText(j['status']) ?? 'available', price: toDouble(j['price']) ?? 0);
}

class HostReview {
  const HostReview({required this.id, required this.rating, required this.comment, required this.place, this.author, this.reply, this.date});

  final int id;
  final int rating;
  final String comment;
  final String place;
  final String? author;
  final String? reply;
  final DateTime? date;

  factory HostReview.fromJson(Map<String, dynamic> j) => HostReview(
        id: toInt(j['id']) ?? 0,
        rating: toInt(j['rating']) ?? 0,
        comment: toText(j['comment']) ?? '',
        place: toText((j['accommodation'] as Map?)?['name']) ?? '',
        author: toText((j['user'] as Map?)?['name']),
        reply: toText(j['host_reply']),
        date: toDate(j['created_at']),
      );
}

class Withdrawal {
  const Withdrawal({required this.amount, required this.status, this.date});

  final double amount;
  final String status; // pending | approved | rejected | paid
  final DateTime? date;

  factory Withdrawal.fromJson(Map<String, dynamic> j) => Withdrawal(amount: toDouble(j['amount']) ?? 0, status: toText(j['status']) ?? 'pending', date: toDate(j['created_at']));
}

class Earnings {
  const Earnings({this.available = 0, this.withdrawals = const []});

  final double available;
  final List<Withdrawal> withdrawals;
}
