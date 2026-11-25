// Sound-based candidate generation.
//
// The English name is transliterated to Hangul (see transliteration.dart),
// then 2-syllable given names whose syllables sound close to the
// transliteration are scored with the reused engine and ranked by the
// saju-aware total. A single-syllable sound fixes the first syllable
// (the generator's dolimja path) and takes the second from the gender
// pools. When nothing scores, the plain generator is the fallback so
// the results screen is never empty.
// Pure Dart: no Flutter imports.

import '../data/hanja.dart';
import '../models.dart';
import 'best_hanja.dart';
import 'generator.dart';
import 'scoring.dart';

const List<String> _choList = [
  'ㄱ', 'ㄲ', 'ㄴ', 'ㄷ', 'ㄸ', 'ㄹ', 'ㅁ', 'ㅂ', 'ㅃ',
  'ㅅ', 'ㅆ', 'ㅇ', 'ㅈ', 'ㅉ', 'ㅊ', 'ㅋ', 'ㅌ', 'ㅍ', 'ㅎ',
];

bool _isHangulSyllable(String c) {
  final code = c.codeUnitAt(0);
  return code >= 0xAC00 && code <= 0xD7A3;
}

/// Sound similarity between two Hangul syllables: same syllable 100,
/// same choseong 30, same jungseong 30, same jongseong 10, same
/// choseong element 5.
int syllableSimilarity(String a, String b) {
  if (a == b) return 100;
  final (ca, ja, ta) = decompose(a);
  final (cb, jb, tb) = decompose(b);
  var score = 0;
  if (ca == cb) score += 30;
  if (ja == jb) score += 30;
  if (ta != 0 && ta == tb) score += 10;
  if (choElement(_choList[ca]) == choElement(_choList[cb])) score += 5;
  return score;
}

/// The [count] most similar syllables from the curated recommendation
/// pool (hanjaBySyllable), best first. Syllables with zero similarity
/// are dropped. Only curated syllables are used: the full DB contains
/// obscure characters (e.g. 瘰) that are unsuitable for names.
List<String> similarSyllables(String target, [int count = 8]) {
  final scored = <(String, int)>[];
  for (final syllable in hanjaBySyllable.keys) {
    final score = syllableSimilarity(target, syllable);
    if (score > 0) scored.add((syllable, score));
  }
  scored.sort((a, b) => b.$2.compareTo(a.$2));
  return scored.take(count).map((e) => e.$1).toList();
}

bool _hasBadWord(String name) {
  for (final w in badWords) {
    if (name.contains(w)) return true;
  }
  return false;
}

List<NameAnalysis> generateSoundCandidates({
  required BabyInfo baby,
  required SajuResult saju,
  required String sound,
  int limit = 3,
}) {
  final syllables =
      sound.split('').where(_isHangulSyllable).toList(growable: false);

  if (syllables.length == 1) {
    return generateNames(
      baby,
      saju,
      limit: limit,
      dolimja: DolimjaConstraint(
        syllable: syllables.first,
        position: DolimjaPosition.first,
      ),
    );
  }
  if (syllables.length < 2) {
    return generateNames(baby, saju, limit: limit);
  }

  final firsts = similarSyllables(syllables[0]);
  final seconds = similarSyllables(syllables[1]);
  final best = <String, NameAnalysis>{};
  for (final f in firsts) {
    for (final s in seconds) {
      if (f == s) continue;
      final full = '${baby.surname}$f$s';
      if (_hasBadWord(full)) continue;
      final combo = bestHanjaCombo(
        surname: baby.surname,
        surnameStrokes: baby.surnameStrokes,
        syllables: [f, s],
        saju: saju,
        gender: baby.gender,
      );
      if (combo == null) continue;
      final analysis = analyzeName(
        surname: baby.surname,
        surnameStrokes: baby.surnameStrokes,
        picks: combo.picks,
        saju: saju,
        gender: baby.gender,
      );
      final key = '$f$s';
      final prev = best[key];
      if (prev == null || analysis.total > prev.total) best[key] = analysis;
    }
  }

  final list = best.values.toList()
    ..sort((a, b) => b.total.compareTo(a.total));
  if (list.isEmpty) return generateNames(baby, saju, limit: limit);
  return list.take(limit).toList();
}

/// Merge two candidate lists (e.g. boy + girl runs for a skipped
/// gender), keeping the best score per given name.
List<NameAnalysis> mergeCandidates(
  List<NameAnalysis> a,
  List<NameAnalysis> b,
  int limit,
) {
  final best = <String, NameAnalysis>{};
  for (final analysis in [...a, ...b]) {
    final prev = best[analysis.givenName];
    if (prev == null || analysis.total > prev.total) {
      best[analysis.givenName] = analysis;
    }
  }
  final list = best.values.toList()
    ..sort((a, b) => b.total.compareTo(a.total));
  return list.take(limit).toList();
}
