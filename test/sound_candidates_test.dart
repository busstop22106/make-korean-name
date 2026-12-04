import 'package:flutter_test/flutter_test.dart';
import 'package:make_korean_name/data/hanja.dart';
import 'package:make_korean_name/engine/saju.dart';
import 'package:make_korean_name/engine/sound_candidates.dart';
import 'package:make_korean_name/models.dart';

BabyInfo _baby(Gender gender) => BabyInfo(
      surname: '이',
      surnameHanja: '李',
      surnameStrokes: 7,
      gender: gender,
      birth: DateTime(1990, 4, 15),
      birthHour: 10,
    );

void main() {
  test('Charlie → valid candidates from the curated pool', () {
    final baby = _baby(Gender.boy);
    final saju = computeSaju(baby);
    final results = generateSoundCandidates(
      baby: baby,
      saju: saju,
      sound: '찰리',
      limit: 3,
    );
    expect(results, isNotEmpty);
    expect(results.length, lessThanOrEqualTo(3));
    for (final a in results) {
      expect(a.total, greaterThan(0));
      // Every syllable comes from the vetted curated pool, and every
      // hanja is a curated pick for that syllable.
      for (final pick in a.picks) {
        expect(hanjaBySyllable.containsKey(pick.syllable), isTrue);
        expect(
          hanjaBySyllable[pick.syllable]!
              .any((h) => h.char == pick.char),
          isTrue,
        );
      }
    }
  });

  test('single-syllable sound uses the dolimja path', () {
    final baby = _baby(Gender.girl);
    final saju = computeSaju(baby);
    final results = generateSoundCandidates(
      baby: baby,
      saju: saju,
      sound: '수',
      limit: 3,
    );
    expect(results, isNotEmpty);
    expect(
      results.every((a) => a.givenName.startsWith('수')),
      isTrue,
    );
  });

  test('unknown sound falls back to the plain generator', () {
    final baby = _baby(Gender.boy);
    final saju = computeSaju(baby);
    final results = generateSoundCandidates(
      baby: baby,
      saju: saju,
      sound: '',
      limit: 3,
    );
    expect(results, isNotEmpty);
  });

  test('syllable similarity: identical > same cho/jung > unrelated', () {
    expect(syllableSimilarity('찰', '찰'), 100);
    expect(
      syllableSimilarity('찰', '차'),
      greaterThan(syllableSimilarity('찰', '민')),
    );
    // Sharing the initial consonant outranks sharing only the vowel,
    // so sound candidates stay audibly close to the English name.
    expect(
      syllableSimilarity('찰', '채'),
      greaterThan(syllableSimilarity('찰', '한')),
    );
    // '리' is in the curated pool, so it ranks first for itself.
    expect(similarSyllables('리', 3).first, '리');
    expect(similarSyllables('리', 3), ['리', '린', '로']);
    // '찰' is not curated; the same-choseong '채' ranks first.
    expect(similarSyllables('찰', 3).first, '채');
  });

  test('sound ranking favors audible closeness: Charlie top 3 share 채', () {
    final baby = _baby(Gender.boy);
    final saju = computeSaju(baby);
    final results = generateSoundCandidates(
      baby: baby,
      saju: saju,
      sound: '찰리',
      limit: 3,
    );
    expect(
      results.map((a) => a.givenName).toList(),
      ['채미', '채리', '채린'],
    );
  });

  test('merge keeps the best per given name', () {
    final baby = _baby(Gender.boy);
    final saju = computeSaju(baby);
    final boy = generateSoundCandidates(
      baby: baby,
      saju: saju,
      sound: '찰리',
      limit: 3,
    );
    final girlBaby = _baby(Gender.girl);
    final girl = generateSoundCandidates(
      baby: girlBaby,
      saju: saju,
      sound: '찰리',
      limit: 3,
    );
    final merged = mergeCandidates(boy, girl, 3);
    expect(merged.length, lessThanOrEqualTo(3));
    final names = merged.map((a) => a.givenName).toList();
    expect(names.toSet().length, names.length);
  });
}
