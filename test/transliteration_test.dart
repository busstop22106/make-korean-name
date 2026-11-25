import 'package:flutter_test/flutter_test.dart';
import 'package:make_korean_name/engine/transliteration.dart';

void main() {
  group('transliterate', () {
    test('Charlie Brown', () {
      expect(transliterate('Charlie Brown'), '찰리 브라운');
    });

    test('single names', () {
      expect(transliterate('Lee'), '리');
      expect(transliterate('Kim'), '킴');
      expect(transliterate('Sara'), '사라');
      expect(transliterate('Tom'), '톰');
      expect(transliterate('Noah'), '노아');
    });

    test('empty and non-letter input', () {
      expect(transliterate(''), '');
      expect(transliterate('123'), '');
    });

    test('output is Hangul only (plus spaces)', () {
      final out = transliterate("Mary-Jane O'Neil");
      expect(out, isNotEmpty);
      for (final c in out.split('')) {
        if (c == ' ') continue;
        final code = c.codeUnitAt(0);
        expect(code >= 0xAC00 && code <= 0xD7A3, isTrue, reason: c);
      }
    });

    test('case-insensitive', () {
      expect(transliterate('CHARLIE'), transliterate('Charlie'));
    });
  });

  group('transliteratedSyllables', () {
    test('first word only', () {
      expect(transliteratedSyllables('Charlie Brown'), ['찰', '리']);
      expect(transliteratedSyllables(''), isEmpty);
    });
  });
}
