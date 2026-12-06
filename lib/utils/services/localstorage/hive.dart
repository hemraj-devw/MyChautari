import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive/hive.dart';
import 'keys.dart';

/// Local key/value storage.
///
/// Most keys live in an (unencrypted) Hive box. Keys listed in [_secureKeys]
/// (the auth token) are kept in the platform keystore via
/// flutter_secure_storage and mirrored in an in-memory cache so the
/// synchronous [read] API keeps working. Call [initSecure] once in `main`
/// before `runApp`.
class HiveHelp {
  static var box = Hive.box(Keys.hiveinit);

  static const FlutterSecureStorage _secure = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
  static final Set<String> _secureKeys = {Keys.token};
  static final Map<String, String?> _secureCache = {};

  /// Loads secure values into memory and migrates any legacy plain-text
  /// values (e.g. a token or password stored in Hive by older versions).
  static Future<void> initSecure() async {
    for (final key in _secureKeys) {
      String? value;
      try {
        value = await _secure.read(key: key);
      } catch (e) {
        if (kDebugMode) debugPrint('Secure storage read failed for $key: $e');
      }
      final legacy = box.get(key);
      if (legacy != null) {
        if (value == null && legacy.toString().isNotEmpty) {
          value = legacy.toString();
          await _writeSecure(key, value);
        }
        await box.delete(key);
      }
      _secureCache[key] = value;
    }
    // Older versions stored the password for "remember me". Never keep it.
    if (box.containsKey(Keys.userPass)) {
      await box.delete(Keys.userPass);
    }
  }

  static Future<void> _writeSecure(String key, String? value) async {
    try {
      if (value == null) {
        await _secure.delete(key: key);
      } else {
        await _secure.write(key: key, value: value);
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Secure storage write failed for $key: $e');
    }
  }

  static dynamic read(String key) {
    if (_secureKeys.contains(key)) return _secureCache[key];
    return box.get(key);
  }

  static void write(String key, dynamic value) {
    if (_secureKeys.contains(key)) {
      final v = value?.toString();
      _secureCache[key] = v;
      _writeSecure(key, v);
      return;
    }
    box.put(key, value);
  }

  static Future<void> remove(String key) async {
    if (_secureKeys.contains(key)) {
      _secureCache[key] = null;
      await _writeSecure(key, null);
      return;
    }
    await box.delete(key);
  }

  /// Removes the auth token and cached user data but keeps app preferences
  /// (theme, language, currency, remember-me email).
  static Future<void> clearSession() async {
    await remove(Keys.token);
    for (final key in [
      Keys.userId,
      Keys.userName,
      Keys.userFullName,
      Keys.userEmail,
      Keys.userPhone,
      Keys.userPass,
      Keys.isNotificationSeen,
    ]) {
      // Keep the remembered login identifier if "remember me" is on.
      if (key == Keys.userName && box.get(Keys.isRemember) == true) continue;
      await box.delete(key);
    }
    final channel = box.get(Keys.channelName);
    if (channel != null) await box.delete(channel);
    await box.delete(Keys.channelName);
  }

  /// Clears everything, including the secure token.
  static Future<void> cleanall() async {
    for (final key in _secureKeys) {
      await remove(key);
    }
    await box.clear();
  }
}
