import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class KeyValueStorage {
  Future<String?> read(String key);
  Future<String?> readOrThrow(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

abstract final class StorageKeys {
  static const accessToken = 'access_token';
  static const refreshToken = 'refresh_token';
  static const lastLinkId = 'last_link_id';
  static const bookingAttempt = 'booking_attempt';
  static const rescheduleAttempt = 'reschedule_attempt';
  static const language = 'language';
}

class SecureStorageService implements KeyValueStorage {
  const SecureStorageService();

  static const _storage = FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  @override
  Future<String?> read(String key) async {
    try {
      return await _storage.read(key: key);
    } on PlatformException {
      return null;
    }
  }

  @override
  Future<String?> readOrThrow(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

class MemoryStorage implements KeyValueStorage {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<String?> readOrThrow(String key) => read(key);

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}
