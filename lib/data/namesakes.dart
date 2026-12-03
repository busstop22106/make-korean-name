// Bundled reference data: well-known people whose Korean names
// foreigners often meet, and the stories of the common surnames.
//
// Celebrity hanja are the spellings widely reported for these
// people. Meanings are resolved at runtime from the bundled hanja
// database, so no gloss is invented here. One entry (Jennie) has no
// hanja on purpose — her given name is written in Hangul only,
// which is itself worth knowing.
// Pure Dart: no Flutter imports.

import '../models.dart';
import 'hanja_full.dart';

/// A well-known person, for the namesakes browser.
class CelebrityName {
  final String englishName;
  final String hangul;
  final String hanja;
  final String field;
  final String note;
  const CelebrityName({
    required this.englishName,
    required this.hangul,
    required this.hanja,
    required this.field,
    this.note = '',
  });
}

const List<CelebrityName> celebrityNames = [
  CelebrityName(
    englishName: 'Jang Won-young',
    hangul: '장원영',
    hanja: '張元英',
    field: 'K-pop · IVE',
  ),
  CelebrityName(
    englishName: 'Byeon Woo-seok',
    hangul: '변우석',
    hanja: '邊佑錫',
    field: 'Actor',
  ),
  CelebrityName(
    englishName: 'Ahn Yu-jin',
    hangul: '안유진',
    hanja: '安兪眞',
    field: 'K-pop · IVE',
  ),
  CelebrityName(
    englishName: 'IU (Lee Ji-eun)',
    hangul: '이지은',
    hanja: '李知恩',
    field: 'Singer · Actor',
  ),
  CelebrityName(
    englishName: 'Jung Hae-in',
    hangul: '정해인',
    hanja: '丁海寅',
    field: 'Actor',
  ),
  CelebrityName(
    englishName: 'Park Seo-jun',
    hangul: '박서준',
    hanja: '朴敘俊',
    field: 'Actor',
  ),
  CelebrityName(
    englishName: 'Kim Soo-hyun',
    hangul: '김수현',
    hanja: '金秀賢',
    field: 'Actor',
  ),
  CelebrityName(
    englishName: 'Bae Suzy',
    hangul: '배수지',
    hanja: '裵秀智',
    field: 'Singer · Actor',
  ),
  CelebrityName(
    englishName: 'Son Heung-min',
    hangul: '손흥민',
    hanja: '孫興慜',
    field: 'Footballer',
  ),
  CelebrityName(
    englishName: 'V (Kim Tae-hyung)',
    hangul: '김태형',
    hanja: '金泰亨',
    field: 'K-pop · BTS',
  ),
  CelebrityName(
    englishName: 'Jung Kook (Jeon Jung-kook)',
    hangul: '전정국',
    hanja: '田柾國',
    field: 'K-pop · BTS',
  ),
  CelebrityName(
    englishName: 'Jisoo (Kim Ji-soo)',
    hangul: '김지수',
    hanja: '金智秀',
    field: 'K-pop · BLACKPINK',
  ),
  CelebrityName(
    englishName: 'Jennie (Kim Jennie)',
    hangul: '김제니',
    hanja: '',
    field: 'K-pop · BLACKPINK',
    note: 'No hanja — her given name is written in Hangul only.',
  ),
  CelebrityName(
    englishName: 'Jimin (Park Ji-min)',
    hangul: '박지민',
    hanja: '朴智旻',
    field: 'K-pop · BTS',
  ),
  CelebrityName(
    englishName: 'Lee Min-ho',
    hangul: '이민호',
    hanja: '李敏鎬',
    field: 'Actor',
  ),
  CelebrityName(
    englishName: 'Kim Yuna',
    hangul: '김연아',
    hanja: '金姸兒',
    field: 'Figure skater',
  ),
];

/// Per-syllable hanja meanings for a celebrity, resolved from the
/// bundled hanja database. Entries whose hanja is not in the database
/// get an empty meaning rather than an invented one.
List<HanjaPick> namesakeMeanings(CelebrityName celebrity) {
  final picks = <HanjaPick>[];
  final syllables = celebrity.hangul.split('');
  final chars = celebrity.hanja.split('');
  for (var i = 0; i < syllables.length; i++) {
    if (i >= chars.length || chars[i].isEmpty) {
      picks.add(HanjaPick(
        syllable: syllables[i],
        char: '',
        strokes: 0,
        element: '',
        meaning: '',
      ));
      continue;
    }
    final entries = hanjaFullBySyllable[syllables[i]] ?? const [];
    final match = entries.where((e) => e.char == chars[i]).toList();
    if (match.isNotEmpty) {
      picks.add(match.first);
    } else {
      picks.add(HanjaPick(
        syllable: syllables[i],
        char: chars[i],
        strokes: 0,
        element: '',
        meaning: '',
      ));
    }
  }
  return picks;
}

/// The celebrity whose full Hangul name exactly matches [fullName],
/// or null. Used to warn when a chosen name is a famous person's
/// exact name.
CelebrityName? famousMatch(String fullName) {
  for (final celebrity in celebrityNames) {
    if (celebrity.hangul == fullName) return celebrity;
  }
  return null;
}

/// The story of a common surname: what its hanja means and where its
/// best-known clan comes from. Clan origins are the widely known
/// bon-gwan seats, worded as "one of the best-known" because most
/// surnames have many clans.
class SurnameStory {
  final String surname;
  final String hanja;
  final String meaning;
  final String origin;
  const SurnameStory({
    required this.surname,
    required this.hanja,
    required this.meaning,
    required this.origin,
  });
}

const List<SurnameStory> surnameStories = [
  SurnameStory(surname: '김', hanja: '金', meaning: 'Gold, metal', origin: 'The Gimhae Kim clan is one of the best-known.'),
  SurnameStory(surname: '이', hanja: '李', meaning: 'Plum tree', origin: 'The Jeonju Lee clan is one of the best-known.'),
  SurnameStory(surname: '박', hanja: '朴', meaning: 'Gourd', origin: 'The Gyeongju and Miryang Park clans are among the best-known.'),
  SurnameStory(surname: '최', hanja: '崔', meaning: 'High, steep', origin: 'The Gyeongju Choi clan is one of the best-known.'),
  SurnameStory(surname: '정', hanja: '鄭', meaning: 'Upright, correct', origin: 'The Dongrae Jung clan is one of the best-known.'),
  SurnameStory(surname: '강', hanja: '姜', meaning: 'Ginger', origin: 'The Jinju Kang clan is one of the best-known.'),
  SurnameStory(surname: '조', hanja: '趙', meaning: 'To begin, to create', origin: 'The Haman Jo clan is one of the best-known.'),
  SurnameStory(surname: '윤', hanja: '尹', meaning: 'To govern', origin: 'The Papyeong Yoon clan is one of the best-known.'),
  SurnameStory(surname: '장', hanja: '張', meaning: 'To stretch, to open', origin: 'The Indong Jang clan is one of the best-known.'),
  SurnameStory(surname: '임', hanja: '任', meaning: 'To appoint, to trust', origin: 'The Pungcheon Im clan is one of the best-known.'),
  SurnameStory(surname: '한', hanja: '韓', meaning: 'Korea', origin: 'The Cheongju Han clan is one of the best-known.'),
  SurnameStory(surname: '신', hanja: '申', meaning: 'To extend, to state', origin: 'The Pyeongsan Shin clan is one of the best-known.'),
  SurnameStory(surname: '서', hanja: '徐', meaning: 'Slowly, gently', origin: 'The Icheon Seo clan is one of the best-known.'),
  SurnameStory(surname: '권', hanja: '權', meaning: 'Authority, power', origin: 'The Andong Kwon clan is one of the best-known.'),
  SurnameStory(surname: '황', hanja: '黃', meaning: 'Yellow', origin: 'The Changwon Hwang clan is one of the best-known.'),
  SurnameStory(surname: '안', hanja: '安', meaning: 'Peace, calm', origin: 'The Sunheung Ahn clan is one of the best-known.'),
  SurnameStory(surname: '송', hanja: '宋', meaning: 'Pine tree', origin: 'The Yeosan Song clan is one of the best-known.'),
  SurnameStory(surname: '홍', hanja: '洪', meaning: 'Vast, flood', origin: 'The Namyang Hong clan is one of the best-known.'),
  SurnameStory(surname: '전', hanja: '全', meaning: 'Complete, whole', origin: 'The Cheonan Jeon clan is one of the best-known.'),
  SurnameStory(surname: '문', hanja: '文', meaning: 'Writing, culture', origin: 'The Nampyeong Moon clan is one of the best-known.'),
];
