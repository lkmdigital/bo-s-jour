import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/json.dart';
import '../../auth/presentation/auth_controller.dart';

/// Réservation faite sans compte : son jeton (remis une seule fois par le serveur) permet de la suivre, la payer et
/// l'annuler. L'e-mail saisi sert de preuve pour l'annulation.
class GuestBooking {
  const GuestBooking({required this.id, required this.token, required this.email});

  final int id;
  final String token;
  final String email;

  Map<String, Object> toJson() => {'id': id, 'token': token, 'email': email};

  static GuestBooking? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = toInt(json['id']);
    final token = toText(json['token']);

    return id == null || token == null ? null : GuestBooking(id: id, token: token, email: toText(json['email']) ?? '');
  }
}

/// Réservations sans compte enregistrées sur ce téléphone. Les jetons donnent accès aux réservations : stockage chiffré.
abstract class GuestBookingStore {
  Future<String?> readRaw();

  Future<void> writeRaw(String value);

  Future<List<GuestBooking>> read() async {
    try {
      final data = jsonDecode(await readRaw() ?? '[]');

      return data is List ? data.map(GuestBooking.fromJson).whereType<GuestBooking>().toList() : const [];
    } on FormatException {
      return const [];
    }
  }

  Future<void> add(GuestBooking booking) async => _save([booking, ...(await read()).where((b) => b.id != booking.id)]);

  Future<void> remove(int id) async => _save((await read()).where((b) => b.id != id).toList());

  Future<void> _save(List<GuestBooking> all) => writeRaw(jsonEncode([for (final b in all) b.toJson()]));
}

class SecureGuestBookingStore extends GuestBookingStore {
  static const _key = 'bosejour.guest_bookings';
  final _storage = const FlutterSecureStorage();

  @override
  Future<String?> readRaw() => _storage.read(key: _key);

  @override
  Future<void> writeRaw(String value) => _storage.write(key: _key, value: value);
}

/// Version en mémoire, pour les tests.
class MemoryGuestBookingStore extends GuestBookingStore {
  MemoryGuestBookingStore([this._value]);

  String? _value;

  @override
  Future<String?> readRaw() async => _value;

  @override
  Future<void> writeRaw(String value) async => _value = value;
}

final guestBookingStoreProvider = Provider<GuestBookingStore>((ref) => SecureGuestBookingStore());

/// L'accès « sans compte » à une réservation : seulement tant que personne n'est connecté.
typedef GuestAccess = Future<GuestBooking?> Function(int bookingId);

final guestAccessProvider = Provider<GuestAccess>((ref) => (id) async {
      if (ref.read(authControllerProvider).value != null) return null;

      return (await ref.read(guestBookingStoreProvider).read()).where((b) => b.id == id).firstOrNull;
    });
