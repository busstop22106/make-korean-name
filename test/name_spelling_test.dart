import 'package:flutter_test/flutter_test.dart';
import 'package:make_korean_name/engine/name_spelling.dart';

void main() {
  test('officialSpellingOf finds established spellings', () {
    expect(officialSpellingOf('Sarah'), '세라');
    expect(officialSpellingOf('Sarah Brown'), '세라');
    expect(officialSpellingOf('sarah'), '세라');
    expect(officialSpellingOf('Xyzabc'), isNull);
    expect(officialSpellingOf(''), isNull);
  });

  test('ownNameSpellings contrasts rule-based and official spellings', () {
    final sarah = ownNameSpellings('Sarah');
    expect(sarah.common, '사라');
    expect(sarah.official, '세라');
    expect(sarah.officialIsKnown, isTrue);
    final unknown = ownNameSpellings('Zqxwv');
    expect(unknown.officialIsKnown, isFalse);
    expect(unknown.official, unknown.common);
  });

  test('romanizationVariants recommends one spelling and dedupes', () {
    final variants = romanizationVariants('김', '차운');
    expect(variants, isNotEmpty);
    expect(variants.first.recommended, isTrue);
    expect(variants.where((v) => v.recommended), hasLength(1));
    final spellings = variants.map((v) => v.spelling).toList();
    expect(spellings, unorderedEquals(spellings.toSet().toList()));
    expect(spellings, contains('Kim Cha-woon'));
    expect(spellings, contains('Gim Chaun'));
  });

  test('strict Revised Romanization surname spelling', () {
    expect(surnameRrSpelling('김'), 'Gim');
    expect(surnameRrSpelling('이'), 'I');
    expect(givenNameRr('차운'), 'Chaun');
  });
}
