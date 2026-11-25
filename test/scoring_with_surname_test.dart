import 'package:flutter_test/flutter_test.dart';
import 'package:make_korean_name/engine/best_hanja.dart';
import 'package:make_korean_name/engine/saju.dart';
import 'package:make_korean_name/engine/scoring.dart';
import 'package:make_korean_name/models.dart';

BabyInfo _baby() => BabyInfo(
      surname: '이',
      surnameHanja: '李',
      surnameStrokes: 7,
      gender: Gender.boy,
      birth: DateTime(1990, 4, 15),
      birthHour: 10,
    );

void main() {
  test('full-name scoring: 5 dimensions, total in 0..100', () {
    final baby = _baby();
    final saju = computeSaju(baby);
    final combo = bestHanjaCombo(
      surname: baby.surname,
      surnameStrokes: baby.surnameStrokes,
      syllables: ['차', '운'],
      saju: saju,
      gender: baby.gender,
    );
    expect(combo, isNotNull);
    final analysis = analyzeName(
      surname: baby.surname,
      surnameStrokes: baby.surnameStrokes,
      picks: combo!.picks,
      saju: saju,
      gender: baby.gender,
    );
    expect(analysis.dimensions.length, 5);
    expect(analysis.total, greaterThanOrEqualTo(0));
    expect(analysis.total, lessThanOrEqualTo(100));
    expect(analysis.givenName, '차운');
    expect(analysis.fullName, '이차운');
    for (final d in analysis.dimensions) {
      expect(d.score, greaterThanOrEqualTo(0));
      expect(d.score, lessThanOrEqualTo(100));
    }
  });

  test('surname strokes change the score', () {
    final baby = _baby();
    final saju = computeSaju(baby);
    NameAnalysis scoreWith(String surname, int strokes) {
      final combo = bestHanjaCombo(
        surname: surname,
        surnameStrokes: strokes,
        syllables: ['차', '운'],
        saju: saju,
        gender: baby.gender,
      )!;
      return analyzeName(
        surname: surname,
        surnameStrokes: strokes,
        picks: combo.picks,
        saju: saju,
        gender: baby.gender,
      );
    }

    final lee = scoreWith('이', 7);
    final kim = scoreWith('김', 8);
    // Suri depends on surname strokes, so totals must differ in general;
    // at minimum both are valid analyses.
    expect(lee.total, isNot(kim.total));
  });

  test('time-unknown saju still scores', () {
    final baby = BabyInfo(
      surname: '박',
      surnameHanja: '朴',
      surnameStrokes: 6,
      gender: Gender.girl,
      birth: DateTime(1995, 8, 20),
    );
    final saju = computeSaju(baby);
    expect(saju.hour, isNull);
    final combo = bestHanjaCombo(
      surname: baby.surname,
      surnameStrokes: baby.surnameStrokes,
      syllables: ['서', '연'],
      saju: saju,
      gender: baby.gender,
    )!;
    final analysis = analyzeName(
      surname: baby.surname,
      surnameStrokes: baby.surnameStrokes,
      picks: combo.picks,
      saju: saju,
      gender: baby.gender,
    );
    expect(analysis.total, greaterThan(0));
  });
}
