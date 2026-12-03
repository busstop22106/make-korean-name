// Pronunciation guidance for Korean names.
//
// Romanization was not built to teach pronunciation, so the app shows
// a plain-English "sounds like" hint per syllable (e.g. 준 → JOON),
// the syllable breakdown, and the friendly call form (-아/-야) that
// friends actually use. The hints are approximations — the audio
// button (system TTS) is the authority.
// Pure Dart: no Flutter imports.

import 'scoring.dart' show decompose;

const List<String> _choList = [
  'ㄱ', 'ㄲ', 'ㄴ', 'ㄷ', 'ㄸ', 'ㄹ', 'ㅁ', 'ㅂ', 'ㅃ',
  'ㅅ', 'ㅆ', 'ㅇ', 'ㅈ', 'ㅉ', 'ㅊ', 'ㅋ', 'ㅌ', 'ㅍ', 'ㅎ',
];

const List<String> _jungList = [
  'ㅏ', 'ㅐ', 'ㅑ', 'ㅒ', 'ㅓ', 'ㅔ', 'ㅕ', 'ㅖ',
  'ㅗ', 'ㅘ', 'ㅙ', 'ㅚ', 'ㅛ', 'ㅜ', 'ㅝ', 'ㅞ',
  'ㅟ', 'ㅠ', 'ㅡ', 'ㅢ', 'ㅣ',
];

const List<String> _jongList = [
  '', 'ㄱ', 'ㄲ', 'ㄳ', 'ㄴ', 'ㄵ', 'ㄶ', 'ㄷ', 'ㄹ', 'ㄺ',
  'ㄻ', 'ㄼ', 'ㄽ', 'ㄾ', 'ㄿ', 'ㅀ', 'ㅁ', 'ㅂ', 'ㅄ',
  'ㅅ', 'ㅆ', 'ㅇ', 'ㅈ', 'ㅊ', 'ㅋ', 'ㅌ', 'ㅍ', 'ㅎ',
];

/// Choseong → English sound hint.
const Map<String, String> choSounds = {
  'ㄱ': 'K', 'ㄲ': 'KK', 'ㄴ': 'N', 'ㄷ': 'D', 'ㄸ': 'TT',
  'ㄹ': 'R', 'ㅁ': 'M', 'ㅂ': 'B', 'ㅃ': 'PP', 'ㅅ': 'S',
  'ㅆ': 'SS', 'ㅇ': '', 'ㅈ': 'J', 'ㅉ': 'JJ', 'ㅊ': 'CH',
  'ㅋ': 'K', 'ㅌ': 'T', 'ㅍ': 'P', 'ㅎ': 'H',
};

/// Jungseong → English sound hint.
const Map<String, String> jungSounds = {
  'ㅏ': 'A', 'ㅐ': 'AE', 'ㅑ': 'YA', 'ㅒ': 'YAE', 'ㅓ': 'UH',
  'ㅔ': 'EH', 'ㅕ': 'YUH', 'ㅖ': 'YE', 'ㅗ': 'O', 'ㅘ': 'WA',
  'ㅙ': 'WAE', 'ㅚ': 'WEH', 'ㅛ': 'YO', 'ㅜ': 'OO', 'ㅝ': 'WUH',
  'ㅞ': 'WEH', 'ㅟ': 'WEE', 'ㅠ': 'YOO', 'ㅡ': 'EU', 'ㅢ': 'UEE',
  'ㅣ': 'EE',
};

/// Jongseong → English sound hint.
const Map<String, String> jongSounds = {
  '': '', 'ㄱ': 'K', 'ㄲ': 'K', 'ㄳ': 'K', 'ㄴ': 'N',
  'ㄵ': 'N', 'ㄶ': 'N', 'ㄷ': 'T', 'ㄹ': 'L', 'ㄺ': 'L',
  'ㄻ': 'M', 'ㄼ': 'L', 'ㄽ': 'L', 'ㄾ': 'L', 'ㄿ': 'P',
  'ㅀ': 'L', 'ㅁ': 'M', 'ㅂ': 'P', 'ㅄ': 'P', 'ㅅ': 'T',
  'ㅆ': 'T', 'ㅇ': 'NG', 'ㅈ': 'T', 'ㅊ': 'T', 'ㅋ': 'K',
  'ㅌ': 'T', 'ㅍ': 'P', 'ㅎ': 'T',
};

/// One Hangul syllable → plain-English "sounds like" hint, e.g.
/// '준' → 'JOON', '서' → 'SUH', '윤' → 'YOON'.
/// Non-Hangul input is returned unchanged.
String soundsLike(String syllable) {
  if (syllable.isEmpty) return syllable;
  final code = syllable.codeUnitAt(0);
  if (code < 0xAC00 || code > 0xD7A3) return syllable;
  final (cho, jung, jong) = decompose(syllable);
  final choHint = choSounds[_choList[cho]] ?? '';
  var jungHint = jungSounds[_jungList[jung]] ?? '';
  final jongHint = jongSounds[_jongList[jong]] ?? '';
  // A syllable starting with ㅇ is just its vowel: 아 → AH, 오 → OH,
  // 우 → WOO, 이 → EE. Keep the vowel long and readable.
  if (choHint.isEmpty) {
    jungHint = switch (jungHint) {
      'A' => 'AH',
      'O' => 'OH',
      'OO' => 'WOO',
      'EE' => 'EE',
      'EH' => 'EH',
      'AE' => 'AE',
      _ => jungHint,
    };
  }
  return '$choHint$jungHint$jongHint';
}

/// Syllable-by-syllable pronunciation guide for a Hangul name.
/// Returns (syllable, sounds-like) pairs, skipping non-Hangul input.
List<(String, String)> pronunciationGuide(String hangulName) {
  return hangulName.split('').where((c) {
    final code = c.codeUnitAt(0);
    return code >= 0xAC00 && code <= 0xD7A3;
  }).map((c) => (c, soundsLike(c))).toList();
}

/// The friendly call form friends use: a syllable with a final
/// consonant takes -아, an open syllable takes -야.
/// '지훈' → '지훈아', '서아' → '서아야', '민준' → '민준아'.
String callForm(String givenName) {
  if (givenName.isEmpty) return givenName;
  final last = givenName[givenName.length - 1];
  final code = last.codeUnitAt(0);
  if (code < 0xAC00 || code > 0xD7A3) return givenName;
  final (_, _, jong) = decompose(last);
  return givenName + (jong == 0 ? '야' : '아');
}

/// Example syllable for a single jamo, for the Hangul chart:
/// choseong ㄱ → '가', jungseong ㅏ → '아'.
String exampleSyllableForJamo(String jamo) {
  final choIdx = _choList.indexOf(jamo);
  if (choIdx >= 0) {
    return String.fromCharCode(0xAC00 + choIdx * 21 * 28 + 0 * 28);
  }
  final jungIdx = _jungList.indexOf(jamo);
  if (jungIdx >= 0) {
    return String.fromCharCode(0xAC00 + 11 * 21 * 28 + jungIdx * 28);
  }
  return jamo;
}

/// The jamo shown in the Hangul chart, in chart order.
const List<String> chartChoseong = [
  'ㄱ', 'ㄴ', 'ㄷ', 'ㄹ', 'ㅁ', 'ㅂ', 'ㅅ', 'ㅇ',
  'ㅈ', 'ㅊ', 'ㅋ', 'ㅌ', 'ㅍ', 'ㅎ',
  'ㄲ', 'ㄸ', 'ㅃ', 'ㅆ', 'ㅉ',
];

const List<String> chartJungseong = [
  'ㅏ', 'ㅑ', 'ㅓ', 'ㅕ', 'ㅗ', 'ㅛ', 'ㅜ', 'ㅠ',
  'ㅡ', 'ㅢ', 'ㅣ', 'ㅐ', 'ㅒ', 'ㅔ', 'ㅖ',
  'ㅘ', 'ㅙ', 'ㅚ', 'ㅝ', 'ㅞ', 'ㅟ',
];
