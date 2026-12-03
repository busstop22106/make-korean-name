import '../l10n/strings.dart';
import 'safe_prefs.dart';

/// Persists the UI locale preference. The catalog itself lives in
/// lib/l10n/strings.dart; this service only stores and restores the
/// chosen code. Never throws.
class LocaleService {
  static const String _key = 'make_korean_name_locale_v1';

  /// Load the stored locale and apply it. Falls back to English
  /// when nothing is stored or the stored code is unknown.
  static Future<void> load() async {
    final code = await SafePrefs.getString(_key);
    if (code != null && code.isNotEmpty) {
      Strings.setLocale(code);
    }
  }

  static Future<bool> save(String code) async {
    if (!Strings.setLocale(code)) return false;
    return SafePrefs.setString(_key, code);
  }
}
