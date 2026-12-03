import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Korean text-to-speech through the device's speech engine.
///
/// Every call is guarded: no Korean voice installed, no TTS engine,
/// or any platform error simply returns false — the UI then shows a
/// hint instead of crashing. TTS init must never throw into app
/// logic.
class TtsService {
  static FlutterTts? _tts;
  static bool _voiceChecked = false;
  static bool _koreanAvailable = false;

  static Future<FlutterTts?> _instance() async {
    try {
      _tts ??= FlutterTts();
      return _tts;
    } catch (e) {
      debugPrint('TtsService: init failed: $e');
      return null;
    }
  }

  /// True when the device reports a Korean voice. Cached after the
  /// first check; a missing engine counts as unavailable, never as
  /// an error.
  static Future<bool> isKoreanAvailable() async {
    if (_voiceChecked) return _koreanAvailable;
    _voiceChecked = true;
    try {
      final tts = await _instance();
      if (tts == null) return false;
      final available = await tts.isLanguageAvailable('ko-KR');
      if (available == true || available == 1) {
        _koreanAvailable = true;
        return true;
      }
      final languages = await tts.getLanguages;
      if (languages is List) {
        _koreanAvailable = languages.any(
          (l) => l.toString().toLowerCase().startsWith('ko'),
        );
        return _koreanAvailable;
      }
      return false;
    } catch (e) {
      debugPrint('TtsService: language check failed: $e');
      return false;
    }
  }

  /// Speak [text] in Korean. Returns true when playback started.
  /// [slow] uses a slower rate for learners. Never throws.
  static Future<bool> speak(String text, {bool slow = false}) async {
    if (text.isEmpty) return false;
    try {
      final tts = await _instance();
      if (tts == null) return false;
      await tts.setLanguage('ko-KR');
      await tts.setSpeechRate(slow ? 0.25 : 0.5);
      await tts.setPitch(1.0);
      await tts.speak(text);
      return true;
    } catch (e) {
      debugPrint('TtsService: speak failed: $e');
      return false;
    }
  }

  /// Stop any ongoing speech. Never throws.
  static Future<void> stop() async {
    try {
      final tts = await _instance();
      await tts?.stop();
    } catch (e) {
      debugPrint('TtsService: stop failed: $e');
    }
  }
}
