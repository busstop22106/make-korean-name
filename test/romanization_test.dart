import 'package:flutter_test/flutter_test.dart';
import 'package:make_korean_name/engine/romanization.dart';

void main() {
  test('syllables', () {
    expect(romanizeSyllable('차'), 'cha');
    expect(romanizeSyllable('운'), 'un');
    expect(romanizeSyllable('서'), 'seo');
    expect(romanizeSyllable('연'), 'yeon');
    expect(romanizeSyllable('김'), 'gim');
    expect(romanizeSyllable('박'), 'bak');
    expect(romanizeSyllable('강'), 'gang');
    expect(romanizeSyllable('빛'), 'bit');
  });

  test('given names are hyphenated and capitalized', () {
    expect(romanizeGivenName('차운'), 'Cha-woon');
    expect(romanizeGivenName('서연'), 'Seo-yeon');
    expect(romanizeGivenName('지훈'), 'Ji-hoon');
    expect(romanizeGivenName('민준'), 'Min-joon');
    expect(romanizeGivenName('수아'), 'Soo-ah');
  });

  test('full names use familiar surname spellings', () {
    expect(romanizeFullName('이', '차운'), 'Lee Cha-woon');
    expect(romanizeFullName('박', '서연'), 'Park Seo-yeon');
    expect(romanizeFullName('최', '지훈'), 'Choi Ji-hoon');
  });
}
