import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../engine/saju.dart';
import '../engine/scoring.dart';
import '../models.dart';
import 'safe_prefs.dart';

/// A saved name: the full analysis inputs, so the detail screen can be
/// rebuilt by re-running the engine. Storage goes through SafePrefs
/// only — never touch SharedPreferences directly (AGENTS.md).
class SavedName {
  final BabyInfo baby;
  final List<HanjaPick> picks;

  const SavedName({required this.baby, required this.picks});

  Map<String, dynamic> toJson() => {
        'baby': baby.toJson(),
        'picks': picks.map((p) => p.toJson()).toList(),
      };

  static SavedName? tryFromJson(Map<String, dynamic> json) {
    try {
      final babyJson = json['baby'];
      if (babyJson is! Map<String, dynamic>) return null;
      final baby = BabyInfo.tryFromJson(babyJson);
      if (baby == null) return null;
      final picksJson = json['picks'];
      if (picksJson is! List) return null;
      final picks = <HanjaPick>[];
      for (final item in picksJson) {
        if (item is! Map<String, dynamic>) return null;
        final pick = HanjaPick.tryFromJson(item);
        if (pick == null) return null;
        picks.add(pick);
      }
      if (picks.length != 2) return null;
      return SavedName(baby: baby, picks: picks);
    } catch (_) {
      return null;
    }
  }

  /// Re-run the engine so the detail screen shows current scores.
  NameAnalysis toAnalysis() {
    final saju = computeSaju(baby);
    return analyzeName(
      surname: baby.surname,
      surnameStrokes: baby.surnameStrokes,
      picks: picks,
      saju: saju,
      gender: baby.gender,
    );
  }
}

class FavoritesService {
  static const String _key = 'make_korean_name_favorites_v1';

  /// Load saved names. Storage failure returns [] — never throws.
  static Future<List<SavedName>> load() async {
    final raw = await SafePrefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      final names = <SavedName>[];
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          final saved = SavedName.tryFromJson(item);
          if (saved != null) names.add(saved);
        }
      }
      return names;
    } catch (e) {
      debugPrint('FavoritesService: decode failed: $e');
      return [];
    }
  }

  static Future<bool> _saveAll(List<SavedName> names) {
    final raw = jsonEncode(names.map((n) => n.toJson()).toList());
    return SafePrefs.setString(_key, raw);
  }

  static bool _same(SavedName a, SavedName b) {
    return a.baby.surname == b.baby.surname &&
        a.picks[0].syllable == b.picks[0].syllable &&
        a.picks[1].syllable == b.picks[1].syllable &&
        a.picks[0].char == b.picks[0].char &&
        a.picks[1].char == b.picks[1].char;
  }

  static Future<bool> isSaved(SavedName candidate) async {
    final names = await load();
    return names.any((n) => _same(n, candidate));
  }

  static Future<bool> add(SavedName candidate) async {
    final names = await load();
    if (names.any((n) => _same(n, candidate))) return true;
    names.add(candidate);
    return _saveAll(names);
  }

  static Future<bool> remove(SavedName candidate) async {
    final names = await load();
    names.removeWhere((n) => _same(n, candidate));
    return _saveAll(names);
  }
}
