// Revised Romanization (RR) for Korean syllables, plus the familiar
// surname spellings used in passports and English-language media
// (Lee, Park, Choi — not the strict RR forms I, Bak, Choe).
// Pure Dart: no Flutter imports.

import 'scoring.dart' show decompose;

/// Choseong → RR. Initial ㄹ is 'r'.
const Map<String, String> _choRr = {
  'ㄱ': 'g', 'ㄲ': 'kk', 'ㄴ': 'n', 'ㄷ': 'd', 'ㄸ': 'tt',
  'ㄹ': 'r', 'ㅁ': 'm', 'ㅂ': 'b', 'ㅃ': 'pp', 'ㅅ': 's',
  'ㅆ': 'ss', 'ㅇ': '', 'ㅈ': 'j', 'ㅉ': 'jj', 'ㅊ': 'ch',
  'ㅋ': 'k', 'ㅌ': 't', 'ㅍ': 'p', 'ㅎ': 'h',
};

/// Jungseong → RR, in Unicode jungseong order.
const List<String> _jungRr = [
  'a', 'ae', 'ya', 'yae', 'eo', 'e', 'yeo', 'ye',
  'o', 'wa', 'wae', 'oe', 'yo', 'u', 'wo', 'we',
  'wi', 'yu', 'eu', 'ui', 'i',
];

/// Jongseong → RR. Final ㄹ is 'l'.
const Map<String, String> _jongRr = {
  '': '', 'ㄱ': 'k', 'ㄲ': 'k', 'ㄳ': 'k', 'ㄴ': 'n',
  'ㄵ': 'n', 'ㄶ': 'n', 'ㄷ': 't', 'ㄹ': 'l', 'ㄺ': 'l',
  'ㄻ': 'm', 'ㄼ': 'l', 'ㄽ': 'l', 'ㄾ': 'l', 'ㄿ': 'p',
  'ㅀ': 'l', 'ㅁ': 'm', 'ㅂ': 'p', 'ㅄ': 'p', 'ㅅ': 't',
  'ㅆ': 't', 'ㅇ': 'ng', 'ㅈ': 't', 'ㅊ': 't', 'ㅋ': 'k',
  'ㅌ': 't', 'ㅍ': 'p', 'ㅎ': 't',
};

const List<String> _jongList = [
  '', 'ㄱ', 'ㄲ', 'ㄳ', 'ㄴ', 'ㄵ', 'ㄶ', 'ㄷ', 'ㄹ', 'ㄺ',
  'ㄻ', 'ㄼ', 'ㄽ', 'ㄾ', 'ㄿ', 'ㅀ', 'ㅁ', 'ㅂ', 'ㅄ',
  'ㅅ', 'ㅆ', 'ㅇ', 'ㅈ', 'ㅊ', 'ㅋ', 'ㅌ', 'ㅍ', 'ㅎ',
];

/// One Hangul syllable → RR (lowercase, e.g. '차' → 'cha').
/// Non-Hangul input is returned unchanged.
String romanizeSyllable(String syllable) {
  if (syllable.isEmpty) return syllable;
  final code = syllable.codeUnitAt(0);
  if (code < 0xAC00 || code > 0xD7A3) return syllable;
  final (cho, jung, jong) = decompose(syllable);
  const choList = [
    'ㄱ', 'ㄲ', 'ㄴ', 'ㄷ', 'ㄸ', 'ㄹ', 'ㅁ', 'ㅂ', 'ㅃ',
    'ㅅ', 'ㅆ', 'ㅇ', 'ㅈ', 'ㅉ', 'ㅊ', 'ㅋ', 'ㅌ', 'ㅍ', 'ㅎ',
  ];
  final choRr = _choRr[choList[cho]] ?? '';
  final jungRr = _jungRr[jung];
  final jongRr = _jongRr[_jongList[jong]] ?? '';
  return '$choRr$jungRr$jongRr';
}

String _capitalize(String s) =>
    s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

/// Familiar given-name spelling: the English-looking vowels used in
/// passports and media (Ji-hoon, Min-joon, Cha-woon, Soo-ah).
/// ㅜ becomes 'oo' (ㅇ+ㅜ → 'woo', ㅇ+ㅠ → 'yoo'); everything else
/// follows Revised Romanization.
String romanizeGivenSyllable(String syllable) {
  if (syllable.isEmpty) return syllable;
  final code = syllable.codeUnitAt(0);
  if (code < 0xAC00 || code > 0xD7A3) return syllable;
  final (cho, jung, jong) = decompose(syllable);
  const choList = [
    'ㄱ', 'ㄲ', 'ㄴ', 'ㄷ', 'ㄸ', 'ㄹ', 'ㅁ', 'ㅂ', 'ㅃ',
    'ㅅ', 'ㅆ', 'ㅇ', 'ㅈ', 'ㅉ', 'ㅊ', 'ㅋ', 'ㅌ', 'ㅍ', 'ㅎ',
  ];
  var choRr = _choRr[choList[cho]] ?? '';
  var jungRr = _jungRr[jung];
  final jongRr = _jongRr[_jongList[jong]] ?? '';
  if (jungRr == 'u') {
    if (choRr.isEmpty) {
      choRr = 'w';
      jungRr = 'oo';
    } else {
      jungRr = 'oo';
    }
  } else if (jungRr == 'yu' && choRr.isEmpty) {
    choRr = 'y';
    jungRr = 'oo';
  } else if (jungRr == 'o' && choRr.isEmpty && jongRr.isEmpty) {
    return 'oh';
  } else if (jungRr == 'a' && choRr.isEmpty && jongRr.isEmpty) {
    return 'ah';
  }
  return '$choRr$jungRr$jongRr';
}

/// Two-syllable given name → "Cha-woon" style: first syllable
/// capitalized, hyphenated, rest lowercase.
String romanizeGivenName(String givenName) {
  final parts = givenName.split('').map(romanizeGivenSyllable).toList();
  if (parts.isEmpty) return '';
  parts[0] = _capitalize(parts[0]);
  return parts.join('-');
}

/// Familiar surname spellings (passport style).
const Map<String, String> surnameSpellings = {
  '김': 'Kim',
  '이': 'Lee',
  '박': 'Park',
  '최': 'Choi',
  '정': 'Jung',
  '강': 'Kang',
  '조': 'Cho',
  '윤': 'Yoon',
  '장': 'Jang',
  '임': 'Lim',
  '한': 'Han',
  '신': 'Shin',
  '서': 'Seo',
  '권': 'Kwon',
  '황': 'Hwang',
  '안': 'Ahn',
  '송': 'Song',
  '홍': 'Hong',
  '전': 'Jeon',
  '문': 'Moon',
};

/// Full name in English order: "Lee Cha-woon".
String romanizeFullName(String surname, String givenName) {
  final s = surnameSpellings[surname] ?? _capitalize(romanizeSyllable(surname));
  return '$s ${romanizeGivenName(givenName)}';
}
