import 'dart:developer';

import '../data/suri81.dart';
import '../models.dart';
import 'saju.dart';

/// 추천 카드에 붙는 근거 한 줄 — 'AI가 골랐어요' 같은 막연한 문장 대신
/// 계산 결과가 뒷받침하는 좋은 점만 금색 문장으로 쓴다.
/// - {오행} 기운 보완: 용신이 있고 사주 보완 점수가 70점 이상일 때만
///   (낮으면 근거가 안 된다). '용신'이라는 말 대신 '금 기운 보완'처럼
///   보여준다. (2026-11-24)
/// - 수리: 대길·길일 때만. 반길반흉·흉수는 금색 문구에 넣지 않고
///   상세 화면의 수리 상세에서 안내한다. (2026-11-24)
/// - 음양: 80점 이상일 때만
/// 순수 함수 — 화면에서 분리됨.
/// 수리 종합 등급은 코드로 판정한다. suri.grade.code는
/// 81수리 등급 코드(daegil/gil/mixed/hyung)와 같은 값이라
/// 표시 문구를 다시 라벨로 되돌리는 역매핑이 필요 없다.
String _suriReasonLabel(DimensionGrade grade) {
  switch (grade.code) {
    case 'hyung':
      return '흉';
    case 'mixed':
      return '반길반흉';
    case 'daegil':
      return '대길';
    case 'gil':
      return '길';
    default:
      // scoring.dart가 만드는 코드는 위 4가지뿐이라 도달하지 않는다.
      // 도달하면 디버그에서 바로 잡을 수 있게 assert하고, 릴리스에서는
      // 예전 기본값(suriGradeLabel이 모르는 입력에 돌려주던 '흉')을
      // 그대로 돌려줘 동작이 바뀌지 않는다.
      assert(false, 'unknown suri grade: ${grade.code}');
      log('unknown suri grade: ${grade.code}');
      return suriGradeLabel(grade.code);
  }
}

String recommendReason(NameAnalysis a) {
  final parts = <String>[];
  final yongsin = a.saju.yongsin;
  if (yongsin != null && a.resource.score >= 70) {
    parts.add('${elementNames[yongsin]} 기운 보완');
  }
  // 금색 문구는 좋은 점만 — 반길반흉·흉수는 상세 화면에서 안내한다. (2026-11-24)
  final suriCode = a.suri.grade.code;
  if (suriCode == SuriGradeCode.daegil || suriCode == SuriGradeCode.gil) {
    parts.add('수리 ${_suriReasonLabel(a.suri.grade)}');
  }
  if (a.yinyang.score >= 80) parts.add('음양 조화');
  return parts.join(' · ');
}
