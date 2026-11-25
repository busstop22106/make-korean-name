import 'package:flutter_test/flutter_test.dart';
import 'package:make_korean_name/engine/saju.dart';
import 'package:make_korean_name/models.dart';

void main() {
  test('time unknown → 6-char analysis, no hour pillar', () {
    final baby = BabyInfo(
      surname: '이',
      surnameHanja: '李',
      surnameStrokes: 7,
      gender: Gender.girl,
      birth: DateTime(1990, 4, 15),
    );
    expect(baby.timeUnknown, isTrue);
    final saju = computeSaju(baby);
    expect(saju.hour, isNull);
    expect(
      saju.notes.any((n) => n.contains('6글자')),
      isTrue,
    );
    // Element counts still add up to 6 (3 pillars × 2).
    final total = saju.elementCounts.values.reduce((a, b) => a + b);
    expect(total, 6);
  });

  test('known time → 8-char analysis with hour pillar', () {
    final baby = BabyInfo(
      surname: '이',
      surnameHanja: '李',
      surnameStrokes: 7,
      gender: Gender.girl,
      birth: DateTime(1990, 4, 15),
      birthHour: 10,
      birthMinute: 30,
    );
    expect(baby.timeUnknown, isFalse);
    final saju = computeSaju(baby);
    expect(saju.hour, isNotNull);
    final total = saju.elementCounts.values.reduce((a, b) => a + b);
    expect(total, 8);
  });

  test('entered time is used as-is (no correction)', () {
    // 2-hour blocks: 진 7-9, 사 9-11, 자 23-1. The raw hour decides.
    BabyInfo at(int hour) => BabyInfo(
          surname: '이',
          surnameHanja: '李',
          surnameStrokes: 7,
          gender: Gender.girl,
          birth: DateTime(1990, 4, 15),
          birthHour: hour,
        );
    expect(computeSaju(at(8)).hour?.branch, '진');
    expect(computeSaju(at(9)).hour?.branch, '사');
    expect(computeSaju(at(23)).hour?.branch, '자');
  });
}
