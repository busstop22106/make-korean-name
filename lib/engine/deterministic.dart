// Stable, platform-independent hashing and shuffling.
//
// Dart's Object.hashCode is NOT stable across runs, so anything that
// must reproduce the same result for the same inputs (the deterministic
// name mode, the quiz) uses the FNV-1a hash and the LCG shuffle here.
// Pure Dart: no Flutter imports.

/// FNV-1a 32-bit hash of a string. Stable across runs and platforms.
int stableHash(String input) {
  var hash = 0x811c9dc5;
  for (final unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}

/// A tiny linear-congruential generator with a fixed seed, so shuffles
/// are reproducible.
class SeededRandom {
  int _state;
  SeededRandom(int seed) : _state = seed & 0xFFFFFFFF;

  /// Next pseudo-random integer in [0, max).
  int nextInt(int max) {
    _state = (_state * 1664525 + 1013904223) & 0xFFFFFFFF;
    return (_state >> 16) % max;
  }
}

/// A copy of [items] shuffled with [seed]. The input list is not
/// modified, and the same seed always gives the same order.
List<T> seededShuffle<T>(List<T> items, int seed) {
  final list = List<T>.of(items);
  final random = SeededRandom(seed);
  for (var i = list.length - 1; i > 0; i--) {
    final j = random.nextInt(i + 1);
    final tmp = list[i];
    list[i] = list[j];
    list[j] = tmp;
  }
  return list;
}
