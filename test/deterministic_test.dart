import 'package:flutter_test/flutter_test.dart';
import 'package:make_korean_name/engine/deterministic.dart';

void main() {
  test('stableHash is stable and distinguishes inputs', () {
    expect(stableHash('charlie'), stableHash('charlie'));
    expect(stableHash('charlie'), isNot(stableHash('charles')));
    expect(stableHash(''), isNot(stableHash('a')));
  });

  test('SeededRandom stays in range and reproduces', () {
    final a = SeededRandom(42);
    final b = SeededRandom(42);
    final seqA = List.generate(50, (_) => a.nextInt(10));
    final seqB = List.generate(50, (_) => b.nextInt(10));
    expect(seqA, seqB);
    for (final value in seqA) {
      expect(value, inInclusiveRange(0, 9));
    }
    final other = SeededRandom(43);
    expect(
      List.generate(10, (_) => other.nextInt(100)),
      isNot(seqA.take(10).toList()),
    );
  });

  test('seededShuffle reproduces, preserves elements, keeps input intact', () {
    const items = [1, 2, 3, 4, 5, 6, 7, 8];
    final first = seededShuffle(items, 7);
    final second = seededShuffle(items, 7);
    expect(first, second);
    expect(first, unorderedEquals(items));
    expect(items, [1, 2, 3, 4, 5, 6, 7, 8]);
    expect(seededShuffle(items, 8), isNot(first));
    expect(seededShuffle(<int>[], 1), isEmpty);
    expect(seededShuffle([9], 1), [9]);
  });
}
