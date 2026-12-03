// Compatibility play: the schoolyard stroke-count name game
// (이름궁합), five-element chart compatibility, and idol chemistry.
//
// All deterministic and on-device: the stroke game reduces stroke
// counts to a percentage, the element reading compares two saju
// charts, and idol chemistry uses the bundled public birth dates.
// Nothing is shared with anyone — results are images only, and the
// UI frames all of it as "for fun".
// Pure Dart: no Flutter imports.

import '../data/idols.dart';
import '../data/surnames.dart';
import '../models.dart';
import 'name_filters.dart';
import 'pure_korean.dart';
import 'saju.dart';

/// Stroke counts for a full name: surname strokes + each given-name
/// syllable's strokes (hanja strokes, or jamo strokes for Hangul-only
/// syllables).
List<int> nameStrokes(
  String surname,
  int surnameStrokes,
  List<HanjaPick> picks,
) {
  return [surnameStrokes, ...picks.map((p) => p.strokes)];
}

/// Stroke counts for a typed Hangul name with no hanja chosen: the
/// surname's strokes from the surname database (first match) plus
/// jamo strokes per syllable.
List<int> typedNameStrokes(String surname, String givenName) {
  final surnameEntry = surnameDb.where((e) => e.name == surname).toList();
  final sStrokes = surnameEntry.isEmpty ? 8 : surnameEntry.first.strokes;
  return [
    sStrokes,
    ...givenName.split('').map(hangulSyllableStrokes),
  ];
}

/// The schoolyard game: write the two names' stroke counts as digits,
/// repeatedly replace each adjacent pair by its sum mod 10, until two
/// digits remain. Deterministic — the same two names always give the
/// same percentage.
int strokeGamePercent(List<int> strokesA, List<int> strokesB) {
  var digits = <int>[];
  for (final n in [...strokesA, ...strokesB]) {
    if (n >= 10) {
      digits.add(n ~/ 10);
      digits.add(n % 10);
    } else {
      digits.add(n);
    }
  }
  if (digits.length < 2) return 0;
  while (digits.length > 2) {
    final next = <int>[];
    for (var i = 0; i + 1 < digits.length; i++) {
      next.add((digits[i] + digits[i + 1]) % 10);
    }
    digits = next;
  }
  return digits[0] * 10 + digits[1];
}

String compatibilityVerdict(int percent) {
  if (percent >= 90) return 'A rare match — the charts light up together.';
  if (percent >= 75) return 'Strong chemistry. Easy to be around each other.';
  if (percent >= 55) return 'Good balance, with room to grow together.';
  if (percent >= 35) return 'Different energies — interesting, not effortless.';
  return 'Opposites in every way. Fun to argue with, hard to agree with.';
}

/// Five-element compatibility between two charts: elements one chart
/// lacks and the other has count as support; elements both charts
/// over-rely on count as tension. Deterministic, for fun.
({int score, String band, String explanation}) elementCompatibility(
  SajuResult a,
  SajuResult b,
) {
  const order = ['목', '화', '토', '금', '수'];
  var support = 0;
  var tension = 0;
  for (final e in order) {
    final ca = a.elementCounts[e] ?? 0;
    final cb = b.elementCounts[e] ?? 0;
    if ((ca == 0 && cb > 0) || (cb == 0 && ca > 0)) support++;
    if (ca >= 3 && cb >= 3) tension++;
  }
  final score = (50 + support * 8 - tension * 5).clamp(5, 98);
  final band = score >= 75
      ? 'Supportive'
      : (score >= 50 ? 'Balanced' : 'Tense');
  final explanation = support > 0
      ? 'Each chart carries energy the other is short on — the classic supportive pairing in traditional readings.'
      : 'The two charts lean on similar energies, so neither fills the other\'s gaps.';
  return (score: score, band: band, explanation: explanation);
}

/// Idol chemistry: the stroke game between the user's typed name and
/// the idol's Hangul name, blended with the element compatibility of
/// the two birth charts (time unknown for both). Framed as "for fun".
({int percent, int elementScore, String verdict}) idolChemistry({
  required String userSurname,
  required String userGivenName,
  required DateTime userBirth,
  required IdolInfo idol,
}) {
  final userStrokes = typedNameStrokes(userSurname, userGivenName);
  final idolFull = idol.fullHangulName;
  final idolStrokes = typedNameStrokes(
    idolFull.isNotEmpty ? idolFull[0] : '',
    idolFull.length > 1 ? idolFull.substring(1) : '',
  );
  final game = strokeGamePercent(userStrokes, idolStrokes);
  final userSaju = computeSaju(BabyInfo(
    surname: userSurname,
    surnameStrokes: userStrokes.first,
    gender: Gender.boy,
    birth: userBirth,
  ));
  final idolSaju = computeSaju(BabyInfo(
    surname: idolFull.isNotEmpty ? idolFull[0] : '김',
    surnameStrokes: idolStrokes.first,
    gender: Gender.boy,
    birth: idol.birth,
  ));
  final element = elementCompatibility(userSaju, idolSaju);
  final percent = ((game + element.score) / 2).round();
  return (
    percent: percent,
    elementScore: element.score,
    verdict: compatibilityVerdict(percent),
  );
}

/// Pairs of names that go together: they share a syllable or a
/// meaning category. Used for the "matching couple names" section.
List<({NameAnalysis first, NameAnalysis second, String reason})>
    couplePairs(List<NameAnalysis> candidates) {
  final pairs = <({NameAnalysis first, NameAnalysis second, String reason})>[];
  for (var i = 0; i < candidates.length; i++) {
    for (var j = i + 1; j < candidates.length; j++) {
      final a = candidates[i];
      final b = candidates[j];
      if (a.fullName == b.fullName) continue;
      final sharedSyllable = a.givenName
          .split('')
          .where((s) => b.givenName.contains(s))
          .toList();
      if (sharedSyllable.isNotEmpty) {
        pairs.add((
          first: a,
          second: b,
          reason: 'Both share “${sharedSyllable.first}”',
        ));
        continue;
      }
      final aMeanings = a.picks.expand(meaningsOf).toSet();
      final bMeanings = b.picks.expand(meaningsOf).toSet();
      final shared = aMeanings.intersection(bMeanings);
      if (shared.isNotEmpty) {
        pairs.add((
          first: a,
          second: b,
          reason: 'Both carry “${shared.first.label}”',
        ));
      }
      if (pairs.length >= 6) return pairs;
    }
  }
  return pairs;
}
