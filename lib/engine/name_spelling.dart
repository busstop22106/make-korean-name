// The user's own name in Hangul, and English spelling options for a
// Korean name.
//
// Two spellings are shown for the user's own name: the common spelling
// produced by the transliteration rules, and the established official
// spelling used in Korean passports and textbooks for well-known
// English names (e.g. Sarah → 세라, not 사라). The official map covers
// common names only; anything else falls back to the transliteration
// result, and the UI says so.
//
// For a Korean name, several English spellings are offered with ONE
// recommended spelling kept consistent, because guides warn that
// switching between five spellings of one name causes confusion.
// Pure Dart: no Flutter imports.

import 'romanization.dart';
import 'transliteration.dart';

/// Established Korean spellings for common English given names
/// (loanword convention). First names only, matched case-insensitively
/// on the first word of the input.
const Map<String, String> officialSpellings = {
  'aaron': '애런',
  'abigail': '애비게일',
  'adam': '애덤',
  'adrian': '에이드리언',
  'alan': '앨런',
  'albert': '앨버트',
  'alexander': '알렉산더',
  'alexandra': '알렉산드라',
  'alice': '앨리스',
  'alicia': '앨리시아',
  'amanda': '아만다',
  'amber': '앰버',
  'amelia': '어밀리아',
  'amy': '에이미',
  'andrea': '앤드리아',
  'andrew': '앤드루',
  'angela': '앤젤라',
  'anna': '애나',
  'anthony': '앤서니',
  'aria': '아리아',
  'arthur': '아서',
  'ashley': '애슐리',
  'austin': '오스틴',
  'avery': '에이버리',
  'barbara': '바버라',
  'benjamin': '벤저민',
  'brian': '브라이언',
  'brandon': '브랜던',
  'brenda': '브렌다',
  'bruce': '브루스',
  'bryan': '브라이언',
  'camila': '카밀라',
  'carl': '칼',
  'carlos': '카를로스',
  'carolyn': '캐럴린',
  'catherine': '캐서린',
  'charles': '찰스',
  'chloe': '클로이',
  'christian': '크리스천',
  'christina': '크리스티나',
  'christine': '크리스틴',
  'christopher': '크리스토퍼',
  'claire': '클레어',
  'cynthia': '신시아',
  'daniel': '대니얼',
  'danielle': '대니엘',
  'david': '데이비드',
  'deborah': '데버라',
  'dennis': '데니스',
  'diana': '다이애나',
  'diane': '다이앤',
  'donald': '도널드',
  'dorothy': '도로시',
  'douglas': '더글러스',
  'dylan': '딜런',
  'edward': '에드워드',
  'elijah': '엘라이자',
  'elizabeth': '엘리자베스',
  'ella': '엘라',
  'ellen': '엘렌',
  'emily': '에밀리',
  'emma': '엠마',
  'eric': '에릭',
  'ethan': '이선',
  'eugene': '유진',
  'evelyn': '에벌린',
  'gabriel': '가브리엘',
  'george': '조지',
  'gerald': '제럴드',
  'gloria': '글로리아',
  'grace': '그레이스',
  'gregory': '그레고리',
  'hannah': '해나',
  'harold': '해럴드',
  'harper': '하퍼',
  'heather': '헤더',
  'helen': '헬렌',
  'henry': '헨리',
  'isabella': '이자벨라',
  'jack': '잭',
  'jacob': '제이컵',
  'james': '제임스',
  'janice': '재니스',
  'jason': '제이슨',
  'jean': '진',
  'jeffrey': '제프리',
  'jennifer': '제니퍼',
  'jeremy': '제러미',
  'jerry': '제리',
  'jessica': '제시카',
  'joan': '조앤',
  'john': '존',
  'jonathan': '조너선',
  'jordan': '조던',
  'jose': '호세',
  'joseph': '조지프',
  'joshua': '조슈아',
  'joyce': '조이스',
  'juan': '후안',
  'judith': '주디스',
  'julia': '줄리아',
  'julie': '줄리',
  'justin': '저스틴',
  'karen': '카렌',
  'katherine': '캐서린',
  'kathleen': '캐슬린',
  'kathryn': '캐스린',
  'kelly': '켈리',
  'kevin': '케빈',
  'kimberly': '킴벌리',
  'kyle': '카일',
  'larry': '래리',
  'laura': '로라',
  'lauren': '로렌',
  'lawrence': '로런스',
  'leah': '리아',
  'lee': '리',
  'liam': '리엄',
  'lillian': '릴리언',
  'lily': '릴리',
  'linda': '린다',
  'logan': '로건',
  'louis': '루이스',
  'lucas': '루카스',
  'lucy': '루시',
  'luis': '루이스',
  'luke': '루크',
  'luna': '루나',
  'madison': '매디슨',
  'maria': '마리아',
  'marie': '마리',
  'mark': '마크',
  'martha': '마서',
  'martin': '마틴',
  'mary': '메리',
  'matthew': '매슈',
  'melissa': '멜리사',
  'mia': '미아',
  'michael': '마이클',
  'michelle': '미셸',
  'nancy': '낸시',
  'natalie': '나탈리',
  'nathan': '네이선',
  'nicholas': '니컬러스',
  'nicole': '니콜',
  'noah': '노아',
  'nora': '노라',
  'olivia': '올리비아',
  'pamela': '패멀라',
  'patricia': '패트리샤',
  'patrick': '패트릭',
  'paul': '폴',
  'peter': '피터',
  'philip': '필립',
  'rachel': '레이철',
  'raymond': '레이먼드',
  'rebecca': '레베카',
  'richard': '리처드',
  'robert': '로버트',
  'roger': '로저',
  'ronald': '로널드',
  'roy': '로이',
  'russell': '러셀',
  'ryan': '라이언',
  'samuel': '새뮤얼',
  'sandra': '샌드라',
  'sara': '사라',
  'sarah': '세라',
  'scott': '스콧',
  'sean': '숀',
  'sharon': '섀런',
  'shirley': '셜리',
  'sophia': '소피아',
  'sofia': '소피아',
  'stella': '스텔라',
  'stephanie': '스테퍼니',
  'stephen': '스티븐',
  'steven': '스티븐',
  'susan': '수전',
  'teresa': '테레사',
  'terry': '테리',
  'thomas': '토머스',
  'timothy': '티모시',
  'tyler': '타일러',
  'victoria': '빅토리아',
  'vincent': '빈센트',
  'virginia': '버지니아',
  'walter': '월터',
  'william': '윌리엄',
  'zachary': '재커리',
  'zoe': '조이',
};

/// The established official spelling of the first word, or null when
/// the name is not in the map.
String? officialSpellingOf(String englishName) {
  final first = englishName.trim().toLowerCase().split(RegExp(r'[^a-z]+'));
  if (first.isEmpty || first.first.isEmpty) return null;
  return officialSpellings[first.first];
}

/// Both spellings of the user's own name: the rule-based common
/// spelling and the established official spelling (which may be the
/// same). `officialIsKnown` is false when the name is not in the
/// official map and the official spelling is just the common one.
({String common, String official, bool officialIsKnown}) ownNameSpellings(
  String englishName,
) {
  final common = transliterate(englishName);
  final official = officialSpellingOf(englishName);
  if (official == null) {
    return (common: common, official: common, officialIsKnown: false);
  }
  return (common: common, official: official, officialIsKnown: true);
}

/// One English spelling option for a Korean name.
class SpellingVariant {
  final String label;
  final String spelling;
  final bool recommended;
  const SpellingVariant({
    required this.label,
    required this.spelling,
    this.recommended = false,
  });
}

/// Strict Revised Romanization surname spelling, e.g. 김 → Gim.
String surnameRrSpelling(String surname) {
  final rr = romanizeSyllable(surname);
  if (rr.isEmpty) return surname;
  return '${rr[0].toUpperCase()}${rr.substring(1)}';
}

/// Strict Revised Romanization of a given name, syllables joined:
/// '차운' → 'Chaun'.
String givenNameRr(String givenName) {
  final parts = givenName.split('').map(romanizeSyllable).toList();
  if (parts.isEmpty) return '';
  final joined = parts.join('');
  return '${joined[0].toUpperCase()}${joined.substring(1)}';
}

/// English spelling options for a Korean full name, recommended first.
/// Duplicates are removed, keeping the recommended spelling.
List<SpellingVariant> romanizationVariants(
  String surname,
  String givenName,
) {
  final variants = <SpellingVariant>[];
  void add(String label, String spelling, {bool recommended = false}) {
    if (spelling.isEmpty) return;
    if (variants.any((v) => v.spelling == spelling)) return;
    variants.add(SpellingVariant(
      label: label,
      spelling: spelling,
      recommended: recommended,
    ));
  }

  add('Recommended', romanizeFullName(surname, givenName),
      recommended: true);
  add('Revised Romanization',
      '${surnameRrSpelling(surname)} ${givenNameRr(givenName)}');
  final familiar = surnameSpellings[surname] ??
      surnameRrSpelling(surname);
  final joined = romanizeGivenName(givenName).replaceAll('-', '');
  add('No hyphen', '$familiar $joined');
  final spaced = givenName
      .split('')
      .map(romanizeGivenSyllable)
      .map((s) => '${s[0].toUpperCase()}${s.substring(1)}')
      .join(' ');
  add('Spaced syllables', '$familiar $spaced');
  return variants;
}
