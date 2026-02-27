import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Service for securely storing and retrieving the app lock PIN
/// using [FlutterSecureStorage] (encrypted on device).
class SecureStorageService {
  SecureStorageService._();

  static const _pinKey = 'app_lock_pin';

  static const AndroidOptions _androidOptions = AndroidOptions(
    encryptedSharedPreferences: true,
  );

  static final FlutterSecureStorage _storage = FlutterSecureStorage(
    aOptions: _androidOptions,
  );

  /// Saves the 4-digit PIN to secure storage.
  static Future<void> savePin(String pin) async {
    if (pin.length != 4) return;
    await _storage.write(key: _pinKey, value: pin);
  }

  /// Returns the stored PIN, or null if none exists.
  static Future<String?> getPin() async {
    return _storage.read(key: _pinKey);
  }

  /// Returns true if a PIN has been set.
  static Future<bool> hasPin() async {
    final pin = await getPin();
    return pin != null && pin.isNotEmpty;
  }

  /// Verifies the given [pin] against the stored PIN.
  static Future<bool> verifyPin(String pin) async {
    final stored = await getPin();
    return stored != null && stored == pin;
  }

  /// Deletes the stored PIN.
  static Future<void> deletePin() async {
    await _storage.delete(key: _pinKey);
  }
}
