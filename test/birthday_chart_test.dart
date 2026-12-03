import 'package:flutter_test/flutter_test.dart';
import 'package:make_korean_name/engine/birthday_chart.dart';
import 'package:make_korean_name/engine/saju.dart';
import 'package:make_korean_name/models.dart';

void main() {
  test('birthdayChartName maps month to surname and day to syllables', () {
    final january = birthdayChartName(DateTime(1990, 1, 1));
    expect(january.surname, '김');
    expect(january.givenName, hasLength(2));
    final april = birthdayChartName(DateTime(1990, 4, 15));
    expect(april.surname, '최');
    expect(april.givenName, '아단');
    expect(birthdayChartName(DateTime(1990, 12, 31)).surname, '신');
    expect(chartSurnames, hasLength(12));
    expect(chartSyllables, hasLength(31));
  });

  test('deterministicCandidates reproduces the same list', () {
    final baby = BabyInfo(
      surname: '이',
      surnameHanja: '李',
      surnameStrokes: 7,
      gender: Gender.boy,
      birth: DateTime(1990, 4, 15),
      birthHour: 10,
    );
    final saju = computeSaju(baby);
    final first = deterministicCandidates(
      baby: baby,
      saju: saju,
      englishName: 'Charlie Brown',
      limit: 3,
    );
    final second = deterministicCandidates(
      baby: baby,
      saju: saju,
      englishName: 'Charlie Brown',
      limit: 3,
    );
    expect(
      first.map((a) => a.fullName).toList(),
      ['이주안', '이지석', '이동우'],
    );
    expect(
      second.map((a) => a.fullName).toList(),
      first.map((a) => a.fullName).toList(),
    );
    final other = deterministicCandidates(
      baby: baby,
      saju: saju,
      englishName: 'William Kim',
      limit: 3,
    );
    expect(
      other.map((a) => a.fullName).toList(),
      isNot(first.map((a) => a.fullName).toList()),
    );
  });
}
