// English → Hangul transliteration.
//
// Follows the National Institute of Korean Language loanword
// transcription rules (외래어 표기법, English section) as far as spelling
// allows:
// - one phoneme → one symbol, using only the 24 Korean letters;
// - no tense consonants (된소리) for stops;
// - no diphthong after ㅈ/ㅊ;
// - only ㄱ ㄴ ㄹ ㅁ ㅂ ㅅ ㅇ as syllable-final consonants;
// - 'l' between vowels is written ㄹㄹ.
//
// This is an approximation of pronunciation from spelling — English
// spelling is not phonetic, so the result is a starting point the user
// can edit. Pure Dart: no Flutter imports.

const List<String> _choList = [
  'ㄱ', 'ㄲ', 'ㄴ', 'ㄷ', 'ㄸ', 'ㄹ', 'ㅁ', 'ㅂ', 'ㅃ',
  'ㅅ', 'ㅆ', 'ㅇ', 'ㅈ', 'ㅉ', 'ㅊ', 'ㅋ', 'ㅌ', 'ㅍ', 'ㅎ',
];

const List<String> _jungList = [
  'ㅏ', 'ㅐ', 'ㅑ', 'ㅒ', 'ㅓ', 'ㅔ', 'ㅕ', 'ㅖ',
  'ㅗ', 'ㅘ', 'ㅙ', 'ㅚ', 'ㅛ', 'ㅜ', 'ㅝ', 'ㅞ',
  'ㅟ', 'ㅠ', 'ㅡ', 'ㅢ', 'ㅣ',
];

const Set<String> _vowels = {
  'ㅏ', 'ㅐ', 'ㅑ', 'ㅒ', 'ㅓ', 'ㅔ', 'ㅕ', 'ㅖ',
  'ㅗ', 'ㅛ', 'ㅜ', 'ㅠ', 'ㅡ', 'ㅢ', 'ㅣ',
  'ㅘ', 'ㅙ', 'ㅚ', 'ㅝ', 'ㅞ', 'ㅟ',
};

/// Letter chunk → jamo sequence. Longest match wins; the list is ordered
/// longest-first so a linear scan is correct.
const List<(String, String)> _chunks = [
  ('tion', 'ㅅㅕㄴ'),
  ('sion', 'ㅅㅕㄴ'),
  ('ture', 'ㅊㅓ'),
  ('ough', 'ㅓ'),
  ('eigh', 'ㅔ'),
  ('sch', 'ㅅㅋ'),
  ('tch', 'ㅊ'),
  ('dge', 'ㅈ'),
  ('igh', 'ㅏㅣ'),
  ('eau', 'ㅗ'),
  ('ou', 'ㅏㅜ'),
  ('ow', 'ㅏㅜ'),
  ('oo', 'ㅜ'),
  ('ee', 'ㅣ'),
  ('ea', 'ㅣ'),
  ('ai', 'ㅐ'),
  ('ay', 'ㅔ'),
  ('ey', 'ㅔ'),
  ('ie', 'ㅣ'),
  ('ei', 'ㅔ'),
  ('au', 'ㅗ'),
  ('aw', 'ㅗ'),
  ('oi', 'ㅗㅣ'),
  ('oy', 'ㅗㅣ'),
  ('ar', 'ㅏㄹ'),
  ('er', 'ㅓㄹ'),
  ('ir', 'ㅓㄹ'),
  ('or', 'ㅗㄹ'),
  ('ur', 'ㅓㄹ'),
  ('al', 'ㅏㄹ'),
  ('el', 'ㅔㄹ'),
  ('il', 'ㅣㄹ'),
  ('ol', 'ㅗㄹ'),
  ('ul', 'ㅓㄹ'),
  ('ya', 'ㅑ'),
  ('ye', 'ㅖ'),
  ('yo', 'ㅛ'),
  ('yu', 'ㅠ'),
  ('ch', 'ㅊ'),
  ('sh', 'ㅅ'),
  ('th', 'ㅅ'),
  ('ph', 'ㅍ'),
  ('ck', 'ㅋ'),
  ('ng', 'ㅇ'),
  ('qu', 'ㅋㅝ'),
  ('wh', 'ㅎ'),
  ('ce', 'ㅅ'),
  ('ci', 'ㅅ'),
  ('cy', 'ㅅ'),
  ('ge', 'ㅈ'),
  ('gi', 'ㅈ'),
  ('gy', 'ㅈ'),
  ('wr', 'ㄹ'),
  ('kn', 'ㄴ'),
  ('x', 'ㅋㅅ'),
  ('a', 'ㅏ'),
  ('b', 'ㅂ'),
  ('c', 'ㅋ'),
  ('d', 'ㄷ'),
  ('e', 'ㅔ'),
  ('f', 'ㅍ'),
  ('g', 'ㄱ'),
  ('h', 'ㅎ'),
  ('i', 'ㅣ'),
  ('j', 'ㅈ'),
  ('k', 'ㅋ'),
  ('l', 'ㄹ'),
  ('m', 'ㅁ'),
  ('n', 'ㄴ'),
  ('o', 'ㅗ'),
  ('p', 'ㅍ'),
  ('q', 'ㅋ'),
  ('r', 'ㄹ'),
  ('s', 'ㅅ'),
  ('t', 'ㅌ'),
  ('u', 'ㅓ'),
  ('v', 'ㅂ'),
  ('w', 'ㅜ'),
  ('y', 'ㅣ'),
  ('z', 'ㅈ'),
];

bool _isVowelLetter(String c) => 'aeiou'.contains(c);

/// One word → jamo sequence.
List<String> _tokenize(String word) {
  final jamo = <String>[];
  var i = 0;
  while (i < word.length) {
    final c = word[i];
    // Silent trailing 'e' after a consonant (Jane, Charlie).
    if (c == 'e' &&
        i == word.length - 1 &&
        word.length > 2 &&
        !_isVowelLetter(word[i - 1])) {
      break;
    }
    // 'l' between vowels is written ㄹㄹ.
    if (c == 'l' &&
        i > 0 &&
        i + 1 < word.length &&
        _isVowelLetter(word[i - 1]) &&
        _isVowelLetter(word[i + 1])) {
      jamo.add('ㄹ');
      jamo.add('ㄹ');
      i++;
      continue;
    }
    var matched = false;
    for (final (letters, out) in _chunks) {
      if (i + letters.length <= word.length &&
          word.substring(i, i + letters.length) == letters) {
        jamo.addAll(out.split(''));
        i += letters.length;
        matched = true;
        break;
      }
    }
    if (!matched) i++; // skip unknown characters (apostrophes etc.)
  }
  return jamo;
}

/// Syllable-final consonant allowed by the rules, or null to drop the
/// jamo (ㅎ has no allowed final form and is dropped).
String? _toJongseong(String jamo) {
  switch (jamo) {
    case 'ㄱ':
    case 'ㅋ':
    case 'ㄲ':
      return 'ㄱ';
    case 'ㄴ':
      return 'ㄴ';
    case 'ㄹ':
      return 'ㄹ';
    case 'ㅁ':
      return 'ㅁ';
    case 'ㅂ':
    case 'ㅍ':
      return 'ㅂ';
    case 'ㅅ':
    case 'ㅈ':
    case 'ㅊ':
    case 'ㅌ':
    case 'ㄷ':
    case 'ㅆ':
    case 'ㅉ':
      return 'ㅅ';
    case 'ㅇ':
      return 'ㅇ';
    default:
      return null; // ㅎ and anything else: dropped
  }
}

String _compose(String cho, String jung, String? jong) {
  final choIdx = _choList.indexOf(cho);
  final jungIdx = _jungList.indexOf(jung);
  const jongOrder = ['', 'ㄱ', 'ㄲ', 'ㄳ', 'ㄴ', 'ㄵ', 'ㄶ', 'ㄷ', 'ㄹ', 'ㄺ', 'ㄻ', 'ㄼ', 'ㄽ', 'ㄾ', 'ㄿ', 'ㅀ', 'ㅁ', 'ㅂ', 'ㅄ', 'ㅅ', 'ㅆ', 'ㅇ', 'ㅈ', 'ㅊ', 'ㅋ', 'ㅌ', 'ㅍ', 'ㅎ'];
  final jongIdx = jong == null ? 0 : jongOrder.indexOf(jong);
  final code = 0xAC00 + choIdx * 21 * 28 + jungIdx * 28 + jongIdx;
  return String.fromCharCode(code);
}

/// Jamo sequence → Hangul syllables.
///
/// A consonant between two vowels starts the next syllable; a consonant
/// cluster at a syllable start is split with an ㅡ filler (br → 브+라);
/// a consonant with no following vowel at the end is dropped if it is ㅎ,
/// otherwise it takes an ㅡ filler.
String _assemble(List<String> jamo) {
  final out = StringBuffer();
  var i = 0;
  while (i < jamo.length) {
    String cho;
    if (_vowels.contains(jamo[i])) {
      cho = 'ㅇ';
    } else {
      cho = jamo[i];
      i++;
      if (i >= jamo.length) {
        if (cho != 'ㅎ') out.write(_compose(cho, 'ㅡ', null));
        break;
      }
      if (!_vowels.contains(jamo[i])) {
        // Consonant cluster: ㅎ is silent here, others take ㅡ.
        if (cho != 'ㅎ') out.write(_compose(cho, 'ㅡ', null));
        continue;
      }
    }
    final jung = jamo[i];
    i++;
    String? jong;
    if (i < jamo.length && !_vowels.contains(jamo[i])) {
      if (i + 1 < jamo.length && _vowels.contains(jamo[i + 1])) {
        // Single consonant before a vowel: next syllable's choseong.
      } else {
        jong = _toJongseong(jamo[i]);
        i++;
      }
    }
    out.write(_compose(cho, jung, jong));
  }
  return out.toString();
}

/// Transliterate an English name to Hangul (e.g. "Charlie Brown" →
/// "찰리 브라운"). Words are separated by spaces; each word is
/// transliterated separately. Returns '' for input without letters.
String transliterate(String englishName) {
  final words = englishName
      .toLowerCase()
      .split(RegExp(r'[^a-z]+'))
      .where((w) => w.isNotEmpty);
  final parts = <String>[];
  for (final word in words) {
    final syllables = _assemble(_tokenize(word));
    if (syllables.isNotEmpty) parts.add(syllables);
  }
  return parts.join(' ');
}

/// The first word's Hangul syllables, for sound-based candidate
/// generation. Returns [] when nothing transliterates.
List<String> transliteratedSyllables(String englishName) {
  final parts = transliterate(englishName).split(' ');
  final first = parts.isEmpty ? '' : parts.first;
  return first.split('').where((c) {
    final code = c.codeUnitAt(0);
    return code >= 0xAC00 && code <= 0xD7A3;
  }).toList();
}
