// Surname recommendation for a foreign user who has no Korean surname.
//
// The full name (surname + 2-syllable given name) is scored, so a
// surname is required. The app recommends one surname whose hanja
// element balances the saju (yongsin first, huishin second) and lets
// the user change it from a list of common surnames. Strokes are read
// from the surname DB at runtime — never hardcoded.
// Pure Dart: no Flutter imports.

import '../data/hanja_full.dart';
import '../data/surnames.dart';
import '../models.dart';
import 'saju.dart';
import 'scoring.dart' show suriElement;

/// A surname the user can pick: Hangul + hanja + strokes + familiar
/// English spelling.
class SurnameOption {
  final String name;
  final String hanja;
  final int strokes;
  final String spelling;
  const SurnameOption({
    required this.name,
    required this.hanja,
    required this.strokes,
    required this.spelling,
  });

  SurnamePick get pick =>
      SurnamePick(name: name, hanja: hanja, strokes: strokes);
}

/// (Hangul surname, preferred hanja, familiar spelling), in popularity
/// order. The hanja is the most common one for that surname.
const List<(String, String, String)> _commonSurnames = [
  ('김', '金', 'Kim'),
  ('이', '李', 'Lee'),
  ('박', '朴', 'Park'),
  ('최', '崔', 'Choi'),
  ('정', '鄭', 'Jung'),
  ('강', '姜', 'Kang'),
  ('조', '趙', 'Cho'),
  ('윤', '尹', 'Yoon'),
  ('장', '張', 'Jang'),
  ('임', '任', 'Lim'),
  ('한', '韓', 'Han'),
  ('신', '申', 'Shin'),
  ('서', '徐', 'Seo'),
  ('권', '權', 'Kwon'),
  ('황', '黃', 'Hwang'),
  ('안', '安', 'Ahn'),
  ('송', '宋', 'Song'),
  ('홍', '洪', 'Hong'),
  ('전', '全', 'Jeon'),
  ('문', '文', 'Moon'),
];

/// The element of a surname's hanja, looked up in the full hanja DB.
/// Falls back to the surname's stroke-number element when the hanja is
/// not in the DB.
String _surnameElement(SurnameOption option) {
  final entries = hanjaFullBySyllable[option.name] ?? const [];
  for (final e in entries) {
    if (e.char == option.hanja) return e.element;
  }
  return suriElement(option.strokes);
}

/// All surnames the user can choose from, in popularity order.
List<SurnameOption> surnameOptions() {
  final options = <SurnameOption>[];
  for (final (name, hanja, spelling) in _commonSurnames) {
    final matches = surnameDb.where((e) => e.name == name).toList();
    final exact = matches.where((e) => e.hanja == hanja).toList();
    final entry = exact.isNotEmpty ? exact.first : (matches.isNotEmpty ? matches.first : null);
    if (entry == null) continue;
    options.add(SurnameOption(
      name: name,
      hanja: entry.hanja,
      strokes: entry.strokes,
      spelling: spelling,
    ));
  }
  return options;
}

/// Recommend one surname for this saju: the hanja element that matches
/// the yongsin scores best, then huishin, then an element that
/// generates the yongsin. Ties keep popularity order.
SurnameOption recommendSurname(SajuResult saju) {
  final options = surnameOptions();
  if (options.isEmpty) {
    return const SurnameOption(name: '김', hanja: '金', strokes: 8, spelling: 'Kim');
  }
  var best = options.first;
  var bestScore = -1;
  for (final option in options) {
    final element = _surnameElement(option);
    var score = 0;
    if (element == saju.yongsin) {
      score = 3;
    } else if (element == saju.huishin) {
      score = 2;
    } else if (saju.yongsin != null && generatesTo(element, saju.yongsin!)) {
      score = 1;
    }
    if (score > bestScore) {
      bestScore = score;
      best = option;
    }
  }
  return best;
}
