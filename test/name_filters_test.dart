import 'package:flutter_test/flutter_test.dart';
import 'package:make_korean_name/data/hanja.dart';
import 'package:make_korean_name/engine/name_filters.dart';
import 'package:make_korean_name/engine/saju.dart';
import 'package:make_korean_name/engine/sound_candidates.dart';
import 'package:make_korean_name/models.dart';

BabyInfo _baby(Gender gender) => BabyInfo(
      surname: '이',
      surnameHanja: '李',
      surnameStrokes: 7,
      gender: gender,
      birth: DateTime(1990, 4, 15),
      birthHour: 10,
    );

void main() {
  test('meaningsOf reads the bundled hanja glosses', () {
    const pick = HanjaPick(
      syllable: '미',
      char: '美',
      strokes: 9,
      element: '수',
      meaning: '아름다울',
    );
    expect(meaningsOf(pick), contains(MeaningCategory.beauty));
    const empty = HanjaPick(
      syllable: '라',
      char: '',
      strokes: 0,
      element: '목',
      meaning: '',
    );
    expect(meaningsOf(empty), isEmpty);
  });

  test('inactive filter returns the list unchanged', () {
    final baby = _baby(Gender.boy);
    final candidates = generateSoundCandidates(
      baby: baby,
      saju: computeSaju(baby),
      sound: '찰리',
      limit: 3,
    );
    expect(
      applyNameFilter(candidates, const NameFilter()),
      candidates,
    );
  });

  test('pure-Korean filter keeps only pure Korean names', () {
    final baby = _baby(Gender.boy);
    final candidates = generateSoundCandidates(
      baby: baby,
      saju: computeSaju(baby),
      sound: '찰리',
      limit: 12,
    );
    final filtered = applyNameFilter(
      candidates,
      const NameFilter(pureKoreanOnly: true),
    );
    for (final analysis in filtered) {
      expect(analysis.isPureKorean, isTrue);
    }
  });

  test('eraOf classifies names from the bundled rankings', () {
    final baby = _baby(Gender.boy);
    final candidates = generateSoundCandidates(
      baby: baby,
      saju: computeSaju(baby),
      sound: '찰리',
      limit: 12,
    );
    for (final analysis in candidates) {
      expect(NameEra.values, contains(eraOf(analysis)));
    }
  });

  test('hanjaAlternatives excludes forbidden characters', () {
    final alternatives = hanjaAlternatives('차', limit: 20);
    expect(alternatives, isNotEmpty);
    for (final pick in alternatives) {
      expect(forbiddenHanjaChars, isNot(contains(pick.char)));
    }
  });

  test('reanalyzeWithPicks re-scores after a swap', () {
    final baby = _baby(Gender.boy);
    final saju = computeSaju(baby);
    final candidates = generateSoundCandidates(
      baby: baby,
      saju: saju,
      sound: '찰리',
      limit: 1,
    );
    final original = candidates.first;
    final alternatives = hanjaAlternatives(original.picks.first.syllable);
    final other = alternatives.firstWhere(
      (p) => p.char != original.picks.first.char,
      orElse: () => alternatives.first,
    );
    final picks = List<HanjaPick>.of(original.picks)..[0] = other;
    final rescored = reanalyzeWithPicks(
      surname: baby.surname,
      surnameStrokes: baby.surnameStrokes,
      picks: picks,
      saju: saju,
      gender: Gender.boy,
    );
    expect(rescored.picks.first.char, other.char);
    expect(rescored.hanjaName, contains(other.char));
  });

  test('stylesOf only returns concrete style tags', () {
    final baby = _baby(Gender.girl);
    final candidates = generateSoundCandidates(
      baby: baby,
      saju: computeSaju(baby),
      sound: '찰리',
      limit: 3,
    );
    expect(candidates, isNotEmpty);
    for (final analysis in candidates) {
      // A name may carry no tag at all; it never carries `any`.
      expect(stylesOf(analysis).contains(NameStyle.any), isFalse);
    }
  });
}
