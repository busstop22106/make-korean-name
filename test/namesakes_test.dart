import 'package:flutter_test/flutter_test.dart';
import 'package:make_korean_name/data/idols.dart';
import 'package:make_korean_name/data/learn_content.dart';
import 'package:make_korean_name/data/namesakes.dart';

void main() {
  test('celebrity names carry hanja meanings', () {
    expect(celebrityNames, isNotEmpty);
    final jang = celebrityNames.firstWhere(
      (c) => c.englishName == 'Jang Won-young',
    );
    expect(jang.hangul, '장원영');
    final meanings = namesakeMeanings(jang);
    expect(meanings, hasLength(3));
    for (final pick in meanings) {
      expect(pick.char, isNotEmpty);
    }
  });

  test('famousMatch finds an exact full-name match only', () {
    expect(famousMatch('장원영')?.englishName, 'Jang Won-young');
    expect(famousMatch('장원영x'), isNull);
    expect(famousMatch('김차운'), isNull);
  });

  test('surname stories cover the common surnames', () {
    expect(surnameStories, isNotEmpty);
    final kim = surnameStories.firstWhere((s) => s.surname == '김');
    expect(kim.hanja, isNotEmpty);
    expect(kim.meaning, isNotEmpty);
    expect(kim.origin, isNotEmpty);
  });

  test('idol list has public birth dates', () {
    expect(idols, hasLength(greaterThan(10)));
    for (final idol in idols) {
      expect(idol.fullHangulName, isNotEmpty);
      expect(idol.birth.year, inInclusiveRange(1990, 2010));
    }
  });

  test('learn content is bundled and non-empty', () {
    expect(guideArticles, isNotEmpty);
    for (final article in guideArticles) {
      expect(article.title, isNotEmpty);
      expect(article.summary, isNotEmpty);
      expect(article.paragraphs, isNotEmpty);
    }
  });
}
