// Deterministic name mode and the birthday-chart "for fun" mode.
//
// Deterministic mode: the same inputs always give the same names.
// The selection is seeded by a stable hash of the inputs — no
// randomness, no server, reproducible across devices.
//
// The birthday chart is a game, explicitly NOT a naming method: the
// birth month picks a surname and the birth day picks syllables.
// It is visually separated from the saju scoring everywhere it is
// shown, and the UI must label it "for fun".
// Pure Dart: no Flutter imports.

import '../models.dart';
import 'best_hanja.dart';
import 'deterministic.dart';
import 'scoring.dart';
import 'surname_recommend.dart';

/// Birth month → surname (chart order).
const List<String> chartSurnames = [
  '김', '이', '박', '최', '정', '강', '조', '윤', '장', '임', '한', '신',
];

/// Birth day → syllables (31 entries, chart order).
const List<String> chartSyllables = [
  '서', '하', '윤', '지', '유', '은', '채', '예', '소', '미',
  '다', '보', '단', '희', '아', '연', '나', '이', '리', '시',
  '준', '도', '현', '민', '재', '건', '태', '경', '호', '혁',
  '석',
];

/// The birthday-chart name for a birth date: month → surname,
/// day → two syllables (offset so they differ).
({String surname, String givenName}) birthdayChartName(DateTime birth) {
  final surname = chartSurnames[(birth.month - 1) % chartSurnames.length];
  final first = chartSyllables[(birth.day - 1) % chartSyllables.length];
  var second = chartSyllables[(birth.day * 7) % chartSyllables.length];
  if (second == first) {
    second = chartSyllables[(birth.day * 7 + 5) % chartSyllables.length];
  }
  return (surname: surname, givenName: '$first$second');
}

/// Deterministic candidates: syllable pairs are drawn from a
/// hash-seeded shuffle of the gender pools, then scored with the
/// same engine as the default generation. The same inputs always
/// produce the same list, in the same order.
List<NameAnalysis> deterministicCandidates({
  required BabyInfo baby,
  required SajuResult saju,
  required String englishName,
  int limit = 3,
}) {
  final seed = stableHash(
    '${englishName.trim().toLowerCase()}|${baby.birth.year}-${baby.birth.month}-${baby.birth.day}|${baby.gender.name}|${baby.surname}',
  );
  final boy = baby.gender == Gender.boy;
  final firstPool = seededShuffle(
    boy ? _boyFirst : _girlFirst,
    seed,
  );
  final secondPool = seededShuffle(
    boy ? _boySecond : _girlSecond,
    seed + 1,
  );
  final results = <NameAnalysis>[];
  for (var i = 0; i < firstPool.length && results.length < limit; i++) {
    final f = firstPool[i];
    final s = secondPool[i % secondPool.length];
    if (f == s) continue;
    final combo = bestHanjaCombo(
      surname: baby.surname,
      surnameStrokes: baby.surnameStrokes,
      syllables: [f, s],
      saju: saju,
      gender: baby.gender,
    );
    if (combo == null) continue;
    results.add(analyzeName(
      surname: baby.surname,
      surnameStrokes: baby.surnameStrokes,
      picks: combo.picks,
      saju: saju,
      gender: baby.gender,
    ));
  }
  return results;
}

const List<String> _boyFirst = [
  '준', '도', '하', '시', '현', '민', '재', '건', '태', '경',
  '호', '혁', '석', '규', '동', '훈', '선', '주', '원', '이', '지',
];
const List<String> _boySecond = [
  '준', '우', '현', '민', '재', '건', '혁', '석', '훈', '율',
  '한', '온', '안', '오', '원', '주', '로', '빈',
];
const List<String> _girlFirst = [
  '서', '하', '윤', '지', '유', '은', '채', '예', '소', '미',
  '다', '보', '단', '희', '아', '연', '나', '이', '리', '시',
];
const List<String> _girlSecond = [
  '서', '아', '윤', '하', '은', '지', '유', '연', '예', '나',
  '린', '소', '미', '리', '원', '주', '안', '다',
];

/// The surname options shown in the birthday-chart screen, in chart
/// order with their familiar spellings.
List<SurnameOption> chartSurnameOptions() {
  final options = surnameOptions();
  return chartSurnames
      .map((name) => options.firstWhere(
            (o) => o.name == name,
            orElse: () => options.first,
          ))
      .toList();
}
