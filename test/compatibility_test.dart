import 'package:flutter_test/flutter_test.dart';
import 'package:make_korean_name/data/idols.dart';
import 'package:make_korean_name/engine/compatibility.dart';
import 'package:make_korean_name/engine/saju.dart';
import 'package:make_korean_name/engine/sound_candidates.dart';
import 'package:make_korean_name/models.dart';

void main() {
  test('typedNameStrokes returns one count per syllable', () {
    final strokes = typedNameStrokes('김', '차운');
    expect(strokes, hasLength(3));
    expect(strokes.every((s) => s > 0), isTrue);
  });

  test('strokeGamePercent is stable and in range', () {
    final a = typedNameStrokes('김', '차운');
    final b = typedNameStrokes('이', '서연');
    final first = strokeGamePercent(a, b);
    expect(first, strokeGamePercent(a, b));
    expect(first, inInclusiveRange(0, 100));
    expect(strokeGamePercent(a, a), inInclusiveRange(0, 100));
  });

  test('compatibilityVerdict bands the percentage', () {
    expect(compatibilityVerdict(95), isNotEmpty);
    expect(compatibilityVerdict(50), isNotEmpty);
    expect(compatibilityVerdict(10), isNotEmpty);
    expect(compatibilityVerdict(95), isNot(compatibilityVerdict(10)));
  });

  test('elementCompatibility scores two charts', () {
    final sajuA = computeSaju(BabyInfo(
      surname: '김',
      surnameStrokes: 8,
      gender: Gender.boy,
      birth: DateTime(1990, 4, 15),
      birthHour: 10,
    ));
    final sajuB = computeSaju(BabyInfo(
      surname: '이',
      surnameStrokes: 7,
      gender: Gender.girl,
      birth: DateTime(1992, 7, 20),
      birthHour: 14,
    ));
    final result = elementCompatibility(sajuA, sajuB);
    expect(result.score, inInclusiveRange(0, 100));
    expect(result.band, isNotEmpty);
    expect(result.explanation, isNotEmpty);
    final same = elementCompatibility(sajuA, sajuA);
    expect(same.score, inInclusiveRange(0, 100));
  });

  test('idolChemistry uses the idol public birth date', () {
    expect(idols, isNotEmpty);
    final idol = idols.first;
    final result = idolChemistry(
      userSurname: '김',
      userGivenName: '차운',
      userBirth: DateTime(1990, 4, 15),
      idol: idol,
    );
    expect(result.percent, inInclusiveRange(0, 100));
    expect(result.elementScore, inInclusiveRange(0, 100));
    expect(result.verdict, isNotEmpty);
  });

  test('couplePairs finds shared-element pairs', () {
    final baby = BabyInfo(
      surname: '이',
      surnameHanja: '李',
      surnameStrokes: 7,
      gender: Gender.boy,
      birth: DateTime(1990, 4, 15),
      birthHour: 10,
    );
    final saju = computeSaju(baby);
    final candidates = generateSoundCandidates(
      baby: baby,
      saju: saju,
      sound: '찰리',
      limit: 12,
    );
    final pairs = couplePairs(candidates);
    for (final pair in pairs) {
      expect(pair.reason, isNotEmpty);
    }
  });
}
