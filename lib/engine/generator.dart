import '../data/hanja.dart';
import '../data/pure_korean_names.dart';
import '../models.dart';
import 'hanja_order.dart';
import 'pure_korean.dart';
import 'scoring.dart';

/// 돌림자 위치 — 고정할 음절이 이름 2자 중 첫 음절인지 끝 음절인지.
/// (2026-11-24)
enum DolimjaPosition { first, second }

/// 돌림자 조건 — 이름 짓기에서 한 음절을 고정한다.
/// 음절만 지정하고 한자는 앱이 고른다 (용신·희신 우선 상위 2개 중 채점).
/// (2026-11-24)
class DolimjaConstraint {
  final String syllable; // 고정할 음절 (예: '도')
  final DolimjaPosition position;
  const DolimjaConstraint({required this.syllable, required this.position});
}

/// 돌림자 입력 검증 — 이름 짓기 폼에서 쓴다.
/// 빈 입력이면 조건 없음(null), 틀리면 에러 문구를 돌려준다.
/// 쓸 수 있는 한자가 없는 음절(전체 DB에도 없음)도 에러다.
({DolimjaConstraint? constraint, String? error}) resolveDolimjaInput(
  String input,
  DolimjaPosition position,
) {
  final syllable = input.trim();
  if (syllable.isEmpty) return (constraint: null, error: null);
  if (!RegExp(r'^[가-힣]$').hasMatch(syllable)) {
    return (constraint: null, error: '한글 한 음절을 입력해주세요. (예: 도)');
  }
  final constraint = DolimjaConstraint(syllable: syllable, position: position);
  if (_candidates(syllable).isEmpty) {
    return (
      constraint: null,
      error: '‘$syllable’ 음절에 쓸 수 있는 한자가 없어요. 다른 음절을 입력해주세요.'
    );
  }
  return (constraint: constraint, error: null);
}

/// 음절의 한자 후보 — curated(추천 풀) 우선, 없으면 전체 DB 상위 20자.
/// 불용문자는 자동 추천에서 제외한다 (bestHanjaCombo의 candidates와 같은
/// 규칙). 돌림자처럼 성별 음절 풀에 없는 음절에도 한자를 고를 수 있게
/// 한다. (2026-11-24)
List<HanjaPick> _candidates(String syllable) {
  final curated = hanjaBySyllable[syllable];
  final List<HanjaPick> pool = (curated != null && curated.isNotEmpty)
      ? curated
      : orderedHanja(syllable).take(20).toList();
  return pool.where((h) => !forbiddenHanjaChars.contains(h.char)).toList();
}

/// 성별별 이름 음절 풀 (첫자 × 끝자)
const List<String> _boyFirst = [
  '준', '도', '하', '시', '현', '민', '재', '건', '태', '경',
  '호', '혁', '석', '규', '동', '훈', '선', '주', '원', '이', '지',
];
const List<String> _boySecond = [
  '준', '우', '현', '민', '재', '건', '혁', '석', '훈', '율',
  '한', '온', '안', '오', '원', '주', '로', '빈',
];
const List<String> _girlFirst = [
  '서', '하', '윤', '지', '유', '은', '채', '예', '소', '미',
  '다', '보', '단', '희', '아', '연', '나', '이', '리', '시',
];
const List<String> _girlSecond = [
  '서', '아', '윤', '하', '은', '지', '유', '연', '예', '나',
  '린', '소', '미', '리', '원', '주', '안', '다',
];

/// 용신/희신 매칭 우선으로 한자 후보 정렬 후 상위 2개만 사용.
/// 풀에 없는 음절은 전체 DB에서 후보를 고른다 (돌림자용).
List<HanjaPick> _topHanja(String syllable, SajuResult saju) {
  final candidates = _candidates(syllable);
  if (candidates.isEmpty) return [];
  candidates.sort((a, b) {
    int w(HanjaPick h) {
      if (h.element == saju.yongsin) return 0;
      if (h.element == saju.huishin) return 1;
      return 2;
    }
    final c = w(a).compareTo(w(b));
    if (c != 0) return c;
    return a.strokes.compareTo(b.strokes);
  });
  return candidates.take(2).toList();
}

bool _hasBadWord(String name) {
  for (final w in badWords) {
    if (name.contains(w)) return true;
  }
  return false;
}

/// 후보 이름 생성 → 분석 → 상위 N개 반환.
/// [dolimja]가 있으면 해당 음절을 고정하고 나머지 음절만 바꿔 채점한다.
/// 고정 음절이 성별 음절 풀에 없어도 전체 DB에서 한자를 고르고,
/// 쓸 수 있는 한자가 없으면 빈 목록을 돌려준다. (2026-11-24)
List<NameAnalysis> generateNames(
  BabyInfo baby,
  SajuResult saju, {
  int limit = 60,
  DolimjaConstraint? dolimja,
}) {
  final d = dolimja;
  final boy = baby.gender == Gender.boy;
  final firsts = d != null && d.position == DolimjaPosition.first
      ? [d.syllable]
      : (boy ? _boyFirst : _girlFirst);
  final seconds = d != null && d.position == DolimjaPosition.second
      ? [d.syllable]
      : (boy ? _boySecond : _girlSecond);
  final best = <String, NameAnalysis>{};

  for (final f in firsts) {
    for (final s in seconds) {
      if (f == s) continue;
      final given = '$f$s';
      if (awkwardPairs.contains(given)) continue;
      final full = '${baby.surname}$given';
      if (_hasBadWord(full)) continue;
      final fOpts = _topHanja(f, saju);
      final sOpts = _topHanja(s, saju);
      if (fOpts.isEmpty || sOpts.isEmpty) continue;

      NameAnalysis? top;
      for (final fh in fOpts) {
        for (final sh in sOpts) {
          final a = analyzeName(
            surname: baby.surname,
            surnameStrokes: baby.surnameStrokes,
            picks: [fh, sh],
            saju: saju,
            gender: baby.gender,
          );
          if (top == null || a.total > top.total) top = a;
        }
      }
      if (top != null) {
        final prev = best[given];
        if (prev == null || top.total > prev.total) best[given] = top;
      }
    }
  }

  final list = best.values.toList()
    ..sort((a, b) => b.total.compareTo(a.total));
  return list.take(limit).toList();
}

/// 순우리말 이름 후보 → 분석 → 상위 N개 반환
/// 성별 성향이 반대인 이름은 제외하고, 공통 이름은 남녀 모두 포함해요.
List<NameAnalysis> generatePureKoreanNames(
  BabyInfo baby,
  SajuResult saju, {
  int limit = 60,
}) {
  final results = <NameAnalysis>[];
  for (final n in pureKoreanNames) {
    if (n.gender == PureNameGender.boy && baby.gender == Gender.girl) {
      continue;
    }
    if (n.gender == PureNameGender.girl && baby.gender == Gender.boy) {
      continue;
    }
    results.add(analyzePureKoreanName(
      surname: baby.surname,
      surnameStrokes: baby.surnameStrokes,
      givenName: n.name,
      saju: saju,
      gender: baby.gender,
    ));
  }
  results.sort((a, b) => b.total.compareTo(a.total));
  return results.take(limit).toList();
}
