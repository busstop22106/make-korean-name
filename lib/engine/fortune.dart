// Fuller saju reading, daily fortune, and analysis of a name the
// user already has.
//
// Everything here is a simplified, traditional-association reading
// computed on-device from the same simplified calendar engine as the
// v1 scoring — it is framed as cultural fun, not a prediction. The
// luck-pillar start age uses the simplified solar-term table and the
// "3 days = 1 year" rule of thumb, so it is approximate by design.
// Pure Dart: no Flutter imports.

import '../data/hanja_full.dart';
import '../models.dart';
import 'hanja_order.dart';
import 'pure_korean.dart';
import 'saju.dart';
import 'scoring.dart';

const List<String> _stems = [
  '갑', '을', '병', '정', '무', '기', '경', '신', '임', '계',
];
const List<String> _branches = [
  '자', '축', '인', '묘', '진', '사', '오', '미', '신', '유', '술', '해',
];

/// Yang stems have an even index (갑·병·무·경·임); yin stems odd.
bool _isYangStem(String stem) => _stems.indexOf(stem) % 2 == 0;

/// The Ten Gods (십성) relation of [targetStem] to the day master
/// [dayStem], returned as the Korean term.
String tenGod(String dayStem, String targetStem) {
  final dayEl = stemElement(dayStem);
  final targetEl = stemElement(targetStem);
  final samePolarity = _isYangStem(dayStem) == _isYangStem(targetStem);
  if (targetEl == dayEl) {
    return samePolarity ? '비견' : '겁재';
  }
  if (generatesTo(dayEl, targetEl)) {
    return samePolarity ? '식신' : '상관';
  }
  if (generatesTo(targetEl, dayEl)) {
    return samePolarity ? '정인' : '편인';
  }
  if (controlsTo(dayEl, targetEl)) {
    return samePolarity ? '정재' : '편재';
  }
  return samePolarity ? '정관' : '편관';
}

const Map<String, String> tenGodGlossEn = {
  '비견': 'Peer — like-minded company',
  '겁재': 'Rival — drive to compete',
  '식신': 'Expression — sharing and creating',
  '상관': 'Creativity — questioning and remaking',
  '정인': 'Support — learning and shelter',
  '편인': 'Resourcefulness — unusual insight',
  '정재': 'Steady wealth — earning and keeping',
  '편재': 'Venturesome wealth — big swings',
  '정관': 'Discipline — rules and responsibility',
  '편관': 'Authority — pressure that forges',
};

/// Ten Gods for each of the four pillars, in pillar order.
List<({String pillar, String stem, String tenGod, String element})>
    tenGodsOf(SajuResult saju) {
  final pillars = [
    ('Year', saju.year),
    ('Month', saju.month),
    ('Day', saju.day),
    if (saju.hour != null) ('Hour', saju.hour!),
  ];
  return pillars
      .map((e) => (
            pillar: e.$1,
            stem: e.$2.stem,
            tenGod: tenGod(saju.dayMaster, e.$2.stem),
            element: stemElement(e.$2.stem),
          ))
      .toList();
}

/// One 10-year luck pillar (대운).
class LuckPillarInfo {
  final int startAge;
  final SajuPillar pillar;
  final String element;
  const LuckPillarInfo({
    required this.startAge,
    required this.pillar,
    required this.element,
  });
}

/// Simplified solar-term boundary days (month, day), in year order.
/// Same simplified table as the v1 calendar engine.
const List<(int, int)> _termDays = [
  (1, 6),
  (2, 4),
  (3, 6),
  (4, 5),
  (5, 6),
  (6, 6),
  (7, 7),
  (8, 8),
  (9, 8),
  (10, 8),
  (11, 8),
  (12, 7),
];

int _daysToNextTerm(DateTime birth) {
  for (final (m, d) in _termDays) {
    final term = DateTime(birth.year, m, d);
    if (term.isAfter(birth)) return term.difference(birth).inDays;
  }
  final firstNext = DateTime(birth.year + 1, _termDays.first.$1, _termDays.first.$2);
  return firstNext.difference(birth).inDays;
}

int _daysSincePrevTerm(DateTime birth) {
  DateTime? prev;
  for (final (m, d) in _termDays) {
    final term = DateTime(birth.year, m, d);
    if (!term.isAfter(birth)) prev = term;
  }
  prev ??= DateTime(birth.year - 1, _termDays.last.$1, _termDays.last.$2);
  return birth.difference(prev).inDays;
}

/// Eight 10-year luck pillars, stepping forward or backward from the
/// month pillar. Direction follows the traditional rule: forward for
/// yang-year men and yin-year women, backward otherwise. The start age
/// is approximate (3 days ≈ 1 year, clamped to 1–10).
List<LuckPillarInfo> luckPillars(
  SajuResult saju,
  Gender gender,
  DateTime birth,
) {
  final yearYang = _isYangStem(saju.year.stem);
  final forward =
      (yearYang && gender == Gender.boy) || (!yearYang && gender == Gender.girl);
  final days = forward ? _daysToNextTerm(birth) : _daysSincePrevTerm(birth);
  final startAge = (days / 3).round().clamp(1, 10);
  final step = forward ? 1 : -1;
  final stemIdx = _stems.indexOf(saju.month.stem);
  final branchIdx = _branches.indexOf(saju.month.branch);
  int wrap(int value, int mod) => ((value % mod) + mod) % mod;
  final pillars = <LuckPillarInfo>[];
  for (var i = 0; i < 8; i++) {
    final s = _stems[wrap(stemIdx + step * (i + 1), 10)];
    final b = _branches[wrap(branchIdx + step * (i + 1), 12)];
    pillars.add(LuckPillarInfo(
      startAge: startAge + i * 10,
      pillar: SajuPillar(s, b),
      element: stemElement(s),
    ));
  }
  return pillars;
}

/// The day pillar for a calendar date, using the same anchor as the
/// v1 engine (2000-01-01 = 무오). The 23:00 day-shift rule is not
/// applied: a daily fortune belongs to the calendar day.
SajuPillar dayPillarFor(DateTime date) {
  final dayDate = DateTime(date.year, date.month, date.day);
  final anchor = DateTime(2000, 1, 1);
  final diff = dayDate.difference(anchor).inDays;
  final idx = (((55 + diff - 1) % 60) + 60) % 60 + 1;
  return SajuPillar(_stems[(idx - 1) % 10], _branches[(idx - 1) % 12]);
}

/// How the day's element relates to the day master.
enum DayRelation { steady, supportive, expressive, challenging, demanding }

extension DayRelationX on DayRelation {
  String get title => switch (this) {
        DayRelation.steady => 'Steady day',
        DayRelation.supportive => 'Supportive day',
        DayRelation.expressive => 'Expressive day',
        DayRelation.challenging => 'Challenging day',
        DayRelation.demanding => 'Demanding day',
      };
}

const Map<String, String> elementColorNames = {
  '목': 'Green',
  '화': 'Red',
  '토': 'Yellow',
  '금': 'White',
  '수': 'Blue',
};

/// ARGB hex for the lucky-color chip.
const Map<String, int> elementColorHex = {
  '목': 0xFF4CAF50,
  '화': 0xFFE57373,
  '토': 0xFFD9B84A,
  '금': 0xFFE8E8E8,
  '수': 0xFF64B5F6,
};

/// A date-seeded daily fortune, computed locally from the birth
/// chart. The same date and chart always give the same fortune.
class DailyFortune {
  final DateTime date;
  final SajuPillar dayPillar;
  final String dayElement;
  final DayRelation relation;
  final String energyBody;
  final String luckyColorName;
  final int luckyColorHex;
  final int luckyNumber;
  const DailyFortune({
    required this.date,
    required this.dayPillar,
    required this.dayElement,
    required this.relation,
    required this.energyBody,
    required this.luckyColorName,
    required this.luckyColorHex,
    required this.luckyNumber,
  });
}

DailyFortune dailyFortune(DateTime date, SajuResult saju) {
  final pillar = dayPillarFor(date);
  final dayEl = stemElement(pillar.stem);
  final masterEl = saju.dayElement;
  final DayRelation relation;
  final String energyBody;
  if (dayEl == masterEl) {
    relation = DayRelation.steady;
    energyBody =
        'The day carries the same energy as your day master. A good day to keep routines and finish what is already moving.';
  } else if (generatesTo(dayEl, masterEl)) {
    relation = DayRelation.supportive;
    energyBody =
        'The day feeds your day master, like water feeding a tree. A good day to ask for help and accept support.';
  } else if (generatesTo(masterEl, dayEl)) {
    relation = DayRelation.expressive;
    energyBody =
        'Your energy flows outward today. A good day to share work, speak up, and make something.';
  } else if (controlsTo(dayEl, masterEl)) {
    relation = DayRelation.challenging;
    energyBody =
        'The day pushes against your day master. Expect friction — keep plans simple and avoid arguments.';
  } else {
    relation = DayRelation.demanding;
    energyBody =
        'Your energy works hard on the day. A good day for effort that pays off later, not for quick wins.';
  }
  final dayOfYear =
      DateTime(date.year, date.month, date.day)
          .difference(DateTime(date.year, 1, 1))
          .inDays +
      1;
  final luckyNumber = (dayOfYear + _stems.indexOf(saju.dayMaster)) % 9 + 1;
  return DailyFortune(
    date: DateTime(date.year, date.month, date.day),
    dayPillar: pillar,
    dayElement: dayEl,
    relation: relation,
    energyBody: energyBody,
    luckyColorName: elementColorNames[dayEl] ?? dayEl,
    luckyColorHex: elementColorHex[dayEl] ?? 0xFFE3B959,
    luckyNumber: luckyNumber,
  );
}

/// Plain-English reading paragraphs for the full saju screen.
/// Traditional associations, framed as "in traditional readings".
List<String> sajuInterpretation(SajuResult saju) {
  final paragraphs = <String>[];
  const dayMasterLines = {
    '갑': 'In traditional readings, Gap (갑) wood is like a tall tree — upright, growing, and drawn to big goals.',
    '을': 'In traditional readings, Eul (을) wood is like grass and vines — flexible, adaptable, and good at finding a way through.',
    '병': 'In traditional readings, Byeong (병) fire is like the sun — bright, warm, and happiest when sharing energy with others.',
    '정': 'In traditional readings, Jeong (정) fire is like candlelight — steady, careful, and good at noticing detail.',
    '무': 'In traditional readings, Mu (무) earth is like a mountain — steady, dependable, and slow to move but hard to shake.',
    '기': 'In traditional readings, Gi (기) earth is like garden soil — nurturing, practical, and good at making things grow.',
    '경': 'In traditional readings, Gyeong (경) metal is like a sword — sharp, decisive, and drawn to clear standards.',
    '신': 'In traditional readings, Shin (신) metal is like jewelry — refined, precise, and happiest when polished by effort.',
    '임': 'In traditional readings, Im (임) water is like the sea — deep, broad-minded, and hard to pin down.',
    '계': 'In traditional readings, Gye (계) water is like rain — gentle, persistent, and good at reaching every corner.',
  };
  paragraphs.add(dayMasterLines[saju.dayMaster] ??
      'Your day master is ${saju.dayMaster}.');
  final counts = saju.elementCounts;
  final strongest = counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  final weakest = counts.entries.reduce((a, b) => a.value <= b.value ? a : b).key;
  paragraphs.add(
    'Across your chart, ${elementNames[strongest]} energy appears most and ${elementNames[weakest]} least. Traditional readings treat the balance of the five energies as the chart\'s overall shape, not a verdict on a person.',
  );
  paragraphs.add(saju.strongBody
      ? 'Your day master is supported by the rest of the chart, so traditional readings call this a strong body: energy to spend, best used by giving it somewhere to go.'
      : 'Your day master has less support from the rest of the chart, so traditional readings call this a weak body: energy to protect, best used with rest and support around you.');
  if (saju.yongsin != null) {
    paragraphs.add(
      'The balancing energy in this simplified reading is ${elementNames[saju.yongsin]}${saju.huishin != null ? ', with ${elementNames[saju.huishin]} as a supporting energy' : ''}. Names in this app are scored partly on how their hanja bring that energy.',
    );
  }
  if (saju.hour == null) {
    paragraphs.add(
      'Your birth time was not given, so this reading uses six characters instead of eight. The hour pillar would add detail about later life and work.',
    );
  }
  paragraphs.add(
    'This is a simplified reading from a small calendar table. It is a cultural guide for choosing a name, not a prediction.',
  );
  return paragraphs;
}

HanjaPick? _findHanja(String char) {
  for (final entries in hanjaFullBySyllable.values) {
    for (final entry in entries) {
      if (entry.char == char) return entry;
    }
  }
  return null;
}

/// Analyze a Hangul name the user already has: surname + two
/// syllables + the hanja for each (empty means "no hanja"). Returns
/// null when a syllable is not Hangul or a given hanja cannot be
/// found in the bundled database.
NameAnalysis? analyzeExistingName({
  required String surname,
  required int surnameStrokes,
  required String syllable1,
  required String syllable2,
  required String char1,
  required String char2,
  required SajuResult saju,
  required Gender gender,
}) {
  bool isSyllable(String s) =>
      s.length == 1 &&
      s.codeUnitAt(0) >= 0xAC00 &&
      s.codeUnitAt(0) <= 0xD7A3;
  if (!isSyllable(syllable1) || !isSyllable(syllable2)) return null;
  if (char1.isEmpty && char2.isEmpty) {
    return analyzePureKoreanName(
      surname: surname,
      surnameStrokes: surnameStrokes,
      givenName: '$syllable1$syllable2',
      saju: saju,
      gender: gender,
    );
  }
  final picks = <HanjaPick>[];
  for (final (syllable, char) in [(syllable1, char1), (syllable2, char2)]) {
    if (char.isEmpty) {
      final alternatives = orderedHanja(syllable);
      if (alternatives.isEmpty) return null;
      picks.add(alternatives.first);
      continue;
    }
    final found = _findHanja(char);
    if (found == null) return null;
    picks.add(HanjaPick(
      syllable: syllable,
      char: found.char,
      strokes: found.strokes,
      element: found.element,
      meaning: found.meaning,
      disputed: found.disputed,
    ));
  }
  return analyzeName(
    surname: surname,
    surnameStrokes: surnameStrokes,
    picks: picks,
    saju: saju,
    gender: gender,
  );
}
