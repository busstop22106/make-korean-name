import 'package:flutter_test/flutter_test.dart';
import 'package:make_korean_name/engine/pronunciation.dart';

void main() {
  test('soundsLike gives plain-English hints', () {
    expect(soundsLike('준'), 'JOON');
    expect(soundsLike('서'), 'SUH');
    expect(soundsLike('윤'), 'YOON');
    expect(soundsLike('아'), 'AH');
    expect(soundsLike('오'), 'OH');
    expect(soundsLike(''), '');
    expect(soundsLike('A'), 'A');
  });

  test('pronunciationGuide skips non-Hangul', () {
    final guide = pronunciationGuide('차운');
    expect(guide, [('차', 'CHA'), ('운', 'WOON')]);
    expect(pronunciationGuide('abc'), isEmpty);
    expect(pronunciationGuide('차a운'), [
      ('차', 'CHA'),
      ('운', 'WOON'),
    ]);
  });

  test('callForm uses -ah after a final consonant, -ya after a vowel', () {
    expect(callForm('지훈'), '지훈아');
    expect(callForm('민준'), '민준아');
    expect(callForm('서아'), '서아야');
    expect(callForm(''), '');
    expect(callForm('Bob'), 'Bob');
  });

  test('exampleSyllableForJamo covers the chart', () {
    expect(exampleSyllableForJamo('ㄱ'), '가');
    expect(exampleSyllableForJamo('ㅏ'), '아');
    for (final jamo in [...chartChoseong, ...chartJungseong]) {
      final example = exampleSyllableForJamo(jamo);
      final code = example.codeUnitAt(0);
      expect(code, inInclusiveRange(0xAC00, 0xD7A3));
    }
    expect(chartChoseong, contains('ㄱ'));
    expect(chartJungseong, contains('ㅏ'));
  });
}
