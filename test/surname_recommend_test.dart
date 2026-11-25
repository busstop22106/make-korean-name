import 'package:flutter_test/flutter_test.dart';
import 'package:make_korean_name/data/surnames.dart';
import 'package:make_korean_name/engine/saju.dart';
import 'package:make_korean_name/engine/surname_recommend.dart';
import 'package:make_korean_name/models.dart';

BabyInfo _baby(DateTime birth) => BabyInfo(
      surname: '김',
      surnameHanja: '金',
      surnameStrokes: 8,
      gender: Gender.boy,
      birth: birth,
    );

void main() {
  test('surname options come from the DB with real strokes', () {
    final options = surnameOptions();
    expect(options.length, greaterThanOrEqualTo(10));
    final kim = options.firstWhere((o) => o.name == '김');
    expect(kim.hanja, '金');
    expect(kim.strokes, 8);
    expect(kim.spelling, 'Kim');
    final lee = options.firstWhere((o) => o.name == '이');
    expect(lee.hanja, '李');
    expect(lee.strokes, 7);
    // Every option's strokes match the DB entry.
    for (final o in options) {
      final entry = surnameDb.firstWhere(
        (e) => e.name == o.name && e.hanja == o.hanja,
      );
      expect(o.strokes, entry.strokes);
    }
  });

  test('recommendation is deterministic and returns a list member', () {
    final saju = computeSaju(_baby(DateTime(1990, 4, 15)));
    final first = recommendSurname(saju);
    final second = recommendSurname(saju);
    expect(first.name, second.name);
    expect(
      surnameOptions().map((o) => o.name),
      contains(first.name),
    );
  });

  test('recommendation prefers the yongsin element when available', () {
    // A saju whose yongsin is Metal: the recommendation should be a
    // Metal-element surname (e.g. Kim 金) when one exists in the list.
    var found = false;
    for (var year = 1980; year < 2010 && !found; year++) {
      for (var month = 1; month <= 12 && !found; month++) {
        final saju = computeSaju(_baby(DateTime(year, month, 15)));
        if (saju.yongsin == '금') {
          final rec = recommendSurname(saju);
          expect(rec.name, '김');
          found = true;
        }
      }
    }
    expect(found, isTrue, reason: 'no Metal-yongsin saju found in range');
  });
}
