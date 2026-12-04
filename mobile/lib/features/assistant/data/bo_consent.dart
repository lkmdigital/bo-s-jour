import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Accord de l'utilisateur pour l'envoi de ses messages à l'intelligence artificielle (exigé par l'App Store).
/// Sans cet accord, Bo n'affiche aucune zone de saisie et rien ne part.
abstract class BoConsentStore {
  Future<bool> read();

  Future<void> write(bool granted);
}

class SecureBoConsentStore implements BoConsentStore {
  SecureBoConsentStore([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();

  static const _key = 'bosejour.bo_consent';
  final FlutterSecureStorage _storage;

  @override
  Future<bool> read() async => await _storage.read(key: _key) == 'yes';

  @override
  Future<void> write(bool granted) => granted ? _storage.write(key: _key, value: 'yes') : _storage.delete(key: _key);
}

class MemoryBoConsentStore implements BoConsentStore {
  MemoryBoConsentStore([this.granted = false]);

  bool granted;

  @override
  Future<bool> read() async => granted;

  @override
  Future<void> write(bool value) async => granted = value;
}

final boConsentStoreProvider = Provider<BoConsentStore>((ref) => SecureBoConsentStore());

class BoConsentController extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    try {
      return await ref.watch(boConsentStoreProvider).read();
    } catch (_) {
      // Stockage illisible : on redemande l'accord.
      return false;
    }
  }

  Future<void> set(bool granted) async {
    state = AsyncData(granted);
    try {
      await ref.read(boConsentStoreProvider).write(granted);
    } catch (_) {
      // L'accord vaut pour cette ouverture de l'appli, il sera redemandé ensuite.
    }
  }
}

final boConsentProvider = AsyncNotifierProvider<BoConsentController, bool>(BoConsentController.new);
