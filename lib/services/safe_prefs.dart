import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// No-throw SharedPreferences wrapper, following the 작명별 SafePrefs
/// contract (AGENTS.md): reads return null on failure, writes return
/// bool, one retry, never throws into app logic.
class SafePrefs {
  static Future<SharedPreferences?> _instance() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (e) {
      debugPrint('SafePrefs: getInstance failed: $e');
      return null;
    }
  }

  /// Warm the cache once at startup. Never throws.
  static Future<void> warmUp() async {
    await _instance();
  }

  static Future<T?> _read<T>(
    String key,
    T? Function(SharedPreferences prefs) read,
  ) async {
    for (var attempt = 0; attempt < 2; attempt++) {
      final prefs = await _instance();
      if (prefs == null) continue;
      try {
        return read(prefs);
      } catch (e) {
        debugPrint('SafePrefs: read failed ($key): $e');
        return null;
      }
    }
    return null;
  }

  static Future<bool> _write(
    String key,
    Future<bool> Function(SharedPreferences prefs) write,
  ) async {
    for (var attempt = 0; attempt < 2; attempt++) {
      final prefs = await _instance();
      if (prefs == null) continue;
      try {
        if (await write(prefs)) return true;
      } catch (e) {
        debugPrint('SafePrefs: write failed ($key): $e');
        return false;
      }
    }
    return false;
  }

  static Future<String?> getString(String key) =>
      _read(key, (prefs) => prefs.getString(key));

  static Future<bool> setString(String key, String value) =>
      _write(key, (prefs) => prefs.setString(key, value));

  static Future<List<String>?> getStringList(String key) =>
      _read(key, (prefs) => prefs.getStringList(key));

  static Future<bool> setStringList(String key, List<String> value) =>
      _write(key, (prefs) => prefs.setStringList(key, value));

  static Future<bool> remove(String key) =>
      _write(key, (prefs) => prefs.remove(key));
}
