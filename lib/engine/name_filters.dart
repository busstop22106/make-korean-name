// Meaning, style and era filters for name candidates, plus the
// build-your-own and hanja-swap helpers.
//
// The meaning taxonomy follows the model competitors use (grouped
// meanings, up to 3): a hanja pick carries a meaning when its Korean
// meaning text or its English gloss contains one of the category's
// keywords. Style and era are heuristics, documented as such in the
// UI: "modern" means the name appears in the most recent birth-name
// rankings or uses current-era syllables; "classic" means
// traditional syllables; "soft"/"strong" describe the sound shape.
// Era uses the bundled ranking years (2016–2025) — there is no
// fabricated 1990s data, so the "classic" bucket covers older styles.
// Pure Dart: no Flutter imports.

import '../data/hanja.dart';
import '../data/hanja_meaning_gloss.dart';
import '../data/rankings.dart';
import '../models.dart';
import 'best_hanja.dart';
import 'hanja_order.dart';
import 'scoring.dart';

/// A meaning a user can ask for, grouped the way competitors group
/// them (personality, nature, values).
enum MeaningCategory {
  brightness,
  wisdom,
  courage,
  beauty,
  love,
  success,
  strength,
  peace,
  sky,
  water,
  mountain,
  flower,
  tree,
  sun,
  moon,
  honor,
  virtue,
  happiness,
  grace,
  dream,
}

extension MeaningCategoryX on MeaningCategory {
  String get label => switch (this) {
        MeaningCategory.brightness => 'Brightness',
        MeaningCategory.wisdom => 'Wisdom',
        MeaningCategory.courage => 'Courage',
        MeaningCategory.beauty => 'Beauty',
        MeaningCategory.love => 'Love',
        MeaningCategory.success => 'Success',
        MeaningCategory.strength => 'Strength',
        MeaningCategory.peace => 'Peace',
        MeaningCategory.sky => 'Sky',
        MeaningCategory.water => 'Water',
        MeaningCategory.mountain => 'Mountain',
        MeaningCategory.flower => 'Flower',
        MeaningCategory.tree => 'Tree',
        MeaningCategory.sun => 'Sun',
        MeaningCategory.moon => 'Moon',
        MeaningCategory.honor => 'Honor',
        MeaningCategory.virtue => 'Virtue',
        MeaningCategory.happiness => 'Happiness',
        MeaningCategory.grace => 'Grace',
        MeaningCategory.dream => 'Dream',
      };

  String get group => switch (this) {
        MeaningCategory.brightness ||
        MeaningCategory.wisdom ||
        MeaningCategory.courage ||
        MeaningCategory.beauty ||
        MeaningCategory.love ||
        MeaningCategory.success ||
        MeaningCategory.strength ||
        MeaningCategory.peace =>
          'Personality',
        MeaningCategory.sky ||
        MeaningCategory.water ||
        MeaningCategory.mountain ||
        MeaningCategory.flower ||
        MeaningCategory.tree ||
        MeaningCategory.sun ||
        MeaningCategory.moon =>
          'Nature',
        _ => 'Values',
      };
}

/// Keywords matched (as substrings) against a pick's Korean meaning
/// and its English gloss. A keyword that is also a common syllable
/// fragment is deliberately avoided: matching runs on the meaning
/// text only, never on the syllable.
const Map<MeaningCategory, List<String>> _meaningKeywords = {
  MeaningCategory.brightness: ['밝', '빛', 'bright', 'shine', 'shining', 'brilliant', 'light', 'star'],
  MeaningCategory.wisdom: ['지혜', '슬기', 'wise', 'wisdom', 'clever', 'smart', 'to consider'],
  MeaningCategory.courage: ['굳세', '용기', 'brave', 'courage', 'bold', 'firm'],
  MeaningCategory.beauty: ['아름다', '고울', '예쁠', '우아', 'beautiful', 'pretty', 'elegant', 'graceful'],
  MeaningCategory.love: ['사랑', 'love', 'affection'],
  MeaningCategory.success: ['이룰', '성공', 'succeed', 'success', 'achieve', 'accomplish'],
  MeaningCategory.strength: ['굳셀', '힘', 'strong', 'strength', 'sturdy', 'to build'],
  MeaningCategory.peace: ['편안', '평화', 'peace', 'peaceful', 'calm', 'comfortable', 'auspicious'],
  MeaningCategory.sky: ['하늘', 'sky', 'heaven'],
  MeaningCategory.water: ['물', '비', '구름', 'river', 'water', 'rain', 'cloud', 'to swim'],
  MeaningCategory.mountain: ['산', 'mountain'],
  MeaningCategory.flower: ['꽃', 'flower', 'blossom'],
  MeaningCategory.tree: ['나무', '재목', '들보', 'tree', 'wood', 'beam', 'pear tree'],
  MeaningCategory.sun: ['해', '낮', 'sun', 'daytime'],
  MeaningCategory.moon: ['달', 'moon'],
  MeaningCategory.honor: ['영화', '공경', 'honor', 'glory', 'respectful', 'sacred'],
  MeaningCategory.virtue: ['착할', '어질', '은혜', 'virtue', 'goodness', 'kind', 'to give', 'to help'],
  MeaningCategory.happiness: ['기뻐', '행복', '즐거', 'happy', 'joy', 'joyful', 'delight', 'celebration'],
  MeaningCategory.grace: ['은혜', '우아', 'grace', 'graceful', 'favor', 'literary grace'],
  MeaningCategory.dream: ['꿈', 'dream'],
};

/// The meaning categories a hanja pick carries. A pick can carry
/// several (e.g. 하늘 is both Sky and, via its gloss, nothing else).
Set<MeaningCategory> meaningsOf(HanjaPick pick) {
  final found = <MeaningCategory>{};
  if (pick.char.isEmpty) return found;
  final korean = pick.meaning;
  final gloss = englishMeaning(pick).toLowerCase();
  for (final entry in _meaningKeywords.entries) {
    for (final keyword in entry.value) {
      if (korean.contains(keyword) || gloss.contains(keyword)) {
        found.add(entry.key);
        break;
      }
    }
  }
  return found;
}

/// Sound-shape styles. A name can be modern and soft at once.
enum NameStyle { any, modern, classic, soft, strong }

extension NameStyleX on NameStyle {
  String get label => switch (this) {
        NameStyle.any => 'Any style',
        NameStyle.modern => 'Modern',
        NameStyle.classic => 'Classic',
        NameStyle.soft => 'Soft',
        NameStyle.strong => 'Strong',
      };
}

/// Syllables typical of names registered in recent years.
const Set<String> modernSyllables = {
  '서', '하', '윤', '지', '유', '은', '채', '예', '아', '도',
  '준', '시', '이', '리', '나', '린', '소', '다', '보', '연',
  '원', '주', '안', '온', '로', '빈', '우', '율', '한', '오',
  '민', '재', '건', '태', '경', '호', '혁', '석', '규', '동',
  '훈', '선', '현', '운',
};

/// Syllables typical of older-generation names.
const Set<String> classicSyllables = {
  '영', '옥', '숙', '자', '희', '미', '정', '순', '복', '춘',
  '남', '철', '근', '식', '호', '석', '훈', '경', '태', '현',
  '규', '동', '선', '주', '원', '배', '봉', '덕', '길', '만',
  '갑', '을', '병', '기', '수', '진',
};

const Set<int> _tenseChoseong = {1, 4, 8, 10, 12};

bool _isTenseCho(int choIdx) => _tenseChoseong.contains(choIdx);

/// Style tags for an analysis. Pure-Korean names get style tags from
/// their syllables too.
Set<NameStyle> stylesOf(NameAnalysis analysis) {
  final tags = <NameStyle>{};
  final given = analysis.givenName;
  final inLatest = boyRankOf(given) != null || girlRankOf(given) != null;
  final inRecent = rankingYears
      .where((y) => y >= 2020)
      .any((y) =>
          rankingsByYear[y]!.boy.any((r) => r.name == given) ||
          rankingsByYear[y]!.girl.any((r) => r.name == given));
  final syllables = given.split('');
  if (inLatest || inRecent ||
      syllables.every(modernSyllables.contains)) {
    tags.add(NameStyle.modern);
  }
  if (syllables.every(classicSyllables.contains)) {
    tags.add(NameStyle.classic);
  }
  var soft = true;
  var strong = false;
  for (final syllable in syllables) {
    final (cho, _, jong) = decompose(syllable);
    if (_isTenseCho(cho) || jong != 0) soft = false;
    if (_isTenseCho(cho)) strong = true;
    if (jong != 0 && (jong == 1 || jong == 17 || jong == 19)) {
      strong = true;
    }
  }
  if (soft) tags.add(NameStyle.soft);
  if (strong) tags.add(NameStyle.strong);
  return tags;
}

/// Era buckets backed by the bundled ranking data (2016–2025).
enum NameEra { any, current, classic, timeless }

extension NameEraX on NameEra {
  String get label => switch (this) {
        NameEra.any => 'Any era',
        NameEra.current => '2020s names',
        NameEra.classic => 'Classic names',
        NameEra.timeless => 'Timeless names',
      };
}

NameEra eraOf(NameAnalysis analysis) {
  final given = analysis.givenName;
  final inRecent = rankingYears
      .where((y) => y >= 2020)
      .any((y) =>
          rankingsByYear[y]!.boy.any((r) => r.name == given) ||
          rankingsByYear[y]!.girl.any((r) => r.name == given));
  if (inRecent) return NameEra.current;
  if (given.split('').every(classicSyllables.contains)) {
    return NameEra.classic;
  }
  return NameEra.timeless;
}

/// Optional refinements applied on top of the default generation.
/// Everything defaults to "no filter" so the default result list is
/// byte-identical to the unfiltered generation.
class NameFilter {
  final Set<MeaningCategory> meanings;
  final NameStyle style;
  final NameEra era;
  final bool pureKoreanOnly;

  const NameFilter({
    this.meanings = const {},
    this.style = NameStyle.any,
    this.era = NameEra.any,
    this.pureKoreanOnly = false,
  });

  bool get isActive =>
      meanings.isNotEmpty ||
      style != NameStyle.any ||
      era != NameEra.any ||
      pureKoreanOnly;

  NameFilter copyWith({
    Set<MeaningCategory>? meanings,
    NameStyle? style,
    NameEra? era,
    bool? pureKoreanOnly,
  }) =>
      NameFilter(
        meanings: meanings ?? this.meanings,
        style: style ?? this.style,
        era: era ?? this.era,
        pureKoreanOnly: pureKoreanOnly ?? this.pureKoreanOnly,
      );
}

/// Apply [filter] to a score-ordered candidate list, keeping the
/// order. A name passes the meaning filter when ANY of its picks
/// carries ANY selected meaning.
List<NameAnalysis> applyNameFilter(
  List<NameAnalysis> candidates,
  NameFilter filter,
) {
  if (!filter.isActive) return candidates;
  return candidates.where((a) {
    if (filter.pureKoreanOnly && !a.isPureKorean) return false;
    if (filter.meanings.isNotEmpty) {
      final carried = a.picks.expand(meaningsOf).toSet();
      if (carried.intersection(filter.meanings).isEmpty) return false;
    }
    if (filter.style != NameStyle.any &&
        !stylesOf(a).contains(filter.style)) {
      return false;
    }
    if (filter.era != NameEra.any && eraOf(a) != filter.era) return false;
    return true;
  }).toList();
}

/// Hanja alternatives for one syllable, for the "swap character" flow:
/// curated order first, forbidden characters excluded, capped so the
/// sheet stays usable.
List<HanjaPick> hanjaAlternatives(String syllable, {int limit = 20}) {
  return orderedHanja(syllable)
      .where((h) => !forbiddenHanjaChars.contains(h.char))
      .take(limit)
      .toList();
}

/// Re-score a name after swapping one hanja pick. The caller supplies
/// the surname strokes (kept on the saved/generated record).
NameAnalysis reanalyzeWithPicks({
  required String surname,
  required int surnameStrokes,
  required List<HanjaPick> picks,
  required SajuResult saju,
  required Gender gender,
}) {
  return analyzeName(
    surname: surname,
    surnameStrokes: surnameStrokes,
    picks: picks,
    saju: saju,
    gender: gender,
  );
}

/// Assemble a user-built name: the chosen syllables with either the
/// chosen hanja or the best-scoring hanja combo for the saju.
/// Returns null when no hanja can be found for a syllable.
NameAnalysis? assembleName({
  required String surname,
  required int surnameStrokes,
  required List<String> syllables,
  required SajuResult saju,
  required Gender gender,
  List<HanjaPick>? chosenHanja,
}) {
  if (syllables.length != 2) return null;
  final List<HanjaPick> picks;
  if (chosenHanja != null && chosenHanja.length == 2) {
    picks = chosenHanja;
  } else {
    final combo = bestHanjaCombo(
      surname: surname,
      surnameStrokes: surnameStrokes,
      syllables: syllables,
      saju: saju,
      gender: gender,
    );
    if (combo == null) return null;
    picks = combo.picks;
  }
  return analyzeName(
    surname: surname,
    surnameStrokes: surnameStrokes,
    picks: picks,
    saju: saju,
    gender: gender,
  );
}

/// All syllables a user can pick when building a name: the curated
/// recommendation pool, in pool order.
List<String> buildableSyllables() => hanjaBySyllable.keys.toList();
