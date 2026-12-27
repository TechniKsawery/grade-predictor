import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keeps passwords in the system keystore (Android Keystore, iOS/macOS Keychain,
/// Windows DPAPI, libsecret on Linux) instead of plain-text preferences.
///
/// Values saved by older versions in [SharedPreferences] are moved on first read.
class SecureStore {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    // The login keychain works without a paid developer team and its entitlements
    mOptions: MacOsOptions(useDataProtectionKeyChain: false),
  );

  static Future<String?> read(String key) async {
    try {
      final value = await _storage.read(key: key);
      if (value != null) return value;
    } catch (e) {
      debugPrint('[SecureStore] Cannot read: ${e.runtimeType}');
    }

    final prefs = await SharedPreferences.getInstance();
    final legacy = prefs.getString(key);
    if (legacy != null) await write(key, legacy);
    return legacy;
  }

  /// Returns false when the system keystore is unavailable; nothing is saved then.
  static Future<bool> write(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } catch (e) {
      debugPrint('[SecureStore] Cannot save: ${e.runtimeType}');
      return false;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
    return true;
  }
}
