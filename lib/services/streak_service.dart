import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../engine/retention.dart';
import 'safe_prefs.dart';

/// Local-only retention state: streak open-days, counters, and the
/// last birth date used. Everything goes through SafePrefs — never
/// touches the underlying store directly. Never throws.
class StreakService {
  static const String _stateKey = 'make_korean_name_retention_v1';
  static const String _birthKey = 'make_korean_name_birthday_v1';

  static RetentionState _cached = const RetentionState();
  static bool _loaded = false;

  static Future<RetentionState> load() async {
    if (_loaded) return _cached;
    _loaded = true;
    try {
      final raw = await SafePrefs.getString(_stateKey);
      if (raw == null || raw.isEmpty) return _cached;
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        _cached = RetentionState.fromJson(decoded);
      }
    } catch (e) {
      debugPrint('StreakService: load failed: $e');
    }
    return _cached;
  }

  static Future<bool> _save(RetentionState state) async {
    _cached = state;
    _loaded = true;
    return SafePrefs.setString(_stateKey, jsonEncode(state.toJson()));
  }

  /// Record an app open for today. Safe to call on every launch.
  static Future<void> recordOpen() async {
    final state = await load();
    final next = state.copyWith(
      openDays: recordOpenDay(state.openDays, DateTime.now()),
    );
    await _save(next);
  }

  static Future<void> recordGenerated() async {
    final state = await load();
    await _save(
      state.copyWith(generatedCount: state.generatedCount + 1),
    );
  }

  static Future<void> recordShared() async {
    final state = await load();
    await _save(state.copyWith(shareCount: state.shareCount + 1));
  }

  static Future<void> recordQuizBest(int score) async {
    final state = await load();
    if (score <= state.quizBest) return;
    await _save(state.copyWith(quizBest: score));
  }

  static Future<void> recordSavedCount(int count) async {
    final state = await load();
    await _save(state.copyWith(savedCount: count));
  }

  static Future<void> recordBirthdayChartPlayed() async {
    final state = await load();
    await _save(state.copyWith(playedBirthdayChart: true));
  }

  /// The last birth date entered on the input form, for the birthday
  /// reminder banner. Stored as a plain date, nothing else.
  static Future<void> recordBirthDate(DateTime birth) async {
    await SafePrefs.setString(_birthKey, dayKey(birth));
  }

  static Future<DateTime?> loadBirthDate() async {
    final raw = await SafePrefs.getString(_birthKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return DateTime.parse(raw);
    } catch (_) {
      return null;
    }
  }
}
