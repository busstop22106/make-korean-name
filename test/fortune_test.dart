import 'package:flutter_test/flutter_test.dart';
import 'package:make_korean_name/engine/fortune.dart';
import 'package:make_korean_name/engine/saju.dart';
import 'package:make_korean_name/models.dart';

BabyInfo _baby({Gender gender = Gender.boy, DateTime? birth}) => BabyInfo(
      surname: '이',
      surnameHanja: '李',
      surnameStrokes: 7,
      gender: gender,
      birth: birth ?? DateTime(1990, 4, 15),
      birthHour: 10,
    );

void main() {
  test('tenGod: same element, same polarity is peer; opposite is rival', () {
    // 갑 (yang wood) vs 갑 → 비견; 갑 vs 을 (yin wood) → 겁재.
    expect(tenGod('갑', '갑'), '비견');
    expect(tenGod('갑', '을'), '겁재');
    // 갑 (wood) generates 병 (fire): same polarity → 식신.
    expect(tenGod('갑', '병'), '식신');
    expect(tenGodGlossEn, contains('비견'));
  });

  test('tenGodsOf covers the pillars present', () {
    final withHour = tenGodsOf(computeSaju(_baby()));
    expect(withHour, hasLength(4));
    final withoutHour = tenGodsOf(computeSaju(BabyInfo(
      surname: '이',
      surnameStrokes: 7,
      gender: Gender.boy,
      birth: DateTime(1990, 4, 15),
    )));
    expect(withoutHour, hasLength(3));
    expect(withHour.map((e) => e.pillar), ['Year', 'Month', 'Day', 'Hour']);
  });

  test('luckPillars: 8 pillars, ascending start ages, valid elements', () {
    final saju = computeSaju(_baby());
    final pillars = luckPillars(saju, Gender.boy, DateTime(1990, 4, 15));
    expect(pillars, hasLength(8));
    for (var i = 1; i < pillars.length; i++) {
      expect(pillars[i].startAge, pillars[i - 1].startAge + 10);
    }
    expect(pillars.first.startAge, inInclusiveRange(1, 10));
    for (final pillar in pillars) {
      expect(['목', '화', '토', '금', '수'], contains(pillar.element));
    }
  });

  test('dayPillarFor uses the 2000-01-01 = 무오 anchor', () {
    expect(dayPillarFor(DateTime(2000, 1, 1)).label, '무오');
    expect(dayPillarFor(DateTime(2000, 1, 2)).label, '기미');
  });

  test('dailyFortune is date-seeded and stable', () {
    final saju = computeSaju(_baby());
    final date = DateTime(2026, 12, 3);
    final first = dailyFortune(date, saju);
    final second = dailyFortune(date, saju);
    expect(first.luckyNumber, second.luckyNumber);
    expect(first.luckyColorName, second.luckyColorName);
    expect(first.dayPillar.label, second.dayPillar.label);
    expect(first.relation, second.relation);
    expect(first.luckyNumber, inInclusiveRange(1, 9));
    expect(first.luckyColorHex, greaterThan(0));
  });

  test('sajuInterpretation returns plain-English paragraphs', () {
    final paragraphs = sajuInterpretation(computeSaju(_baby()));
    expect(paragraphs, isNotEmpty);
    for (final paragraph in paragraphs) {
      expect(paragraph, isNotEmpty);
    }
  });

  test('analyzeExistingName scores a real name and rejects bad input', () {
    final saju = computeSaju(_baby());
    final analysis = analyzeExistingName(
      surname: '이',
      surnameStrokes: 7,
      syllable1: '차',
      syllable2: '운',
      char1: '次',
      char2: '雲',
      saju: saju,
      gender: Gender.boy,
    );
    expect(analysis, isNotNull);
    expect(analysis!.fullName, '이차운');
    expect(analysis.total, inInclusiveRange(0, 100));
    expect(
      analyzeExistingName(
        surname: '이',
        surnameStrokes: 7,
        syllable1: 'x',
        syllable2: '운',
        char1: '',
        char2: '',
        saju: saju,
        gender: Gender.boy,
      ),
      isNull,
    );
  });
}
