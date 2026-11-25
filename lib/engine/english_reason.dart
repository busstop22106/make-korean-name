// English display strings for engine results.
//
// The reused engine's summaries and hanja meanings are Korean. The
// v1 UI is English-only, so this file maps the pieces the UI shows
// (dimension titles/grades, element names, the one-line reason, hanja
// glosses) to English. Pure Dart: no Flutter imports.

import '../models.dart';

const Map<String, String> elementNamesEn = {
  '목': 'Wood',
  '화': 'Fire',
  '토': 'Earth',
  '금': 'Metal',
  '수': 'Water',
};

/// '금' → 'Metal (金)'.
String elementLabelEn(String element) {
  const hanja = {'목': '木', '화': '火', '토': '土', '금': '金', '수': '水'};
  final en = elementNamesEn[element] ?? element;
  final ch = hanja[element];
  return ch == null ? en : '$en ($ch)';
}

const Map<String, String> dimensionTitlesEn = {
  'suri': 'Numbers (Suri)',
  'resource': 'Saju balance',
  'sound': 'Sound',
  'yinyang': 'Yin-yang',
  'usability': 'Usability',
};

const Map<String, String> dimensionSummariesEn = {
  'suri': 'Stroke-count fortune of the full name',
  'resource': 'How the hanja elements support your saju',
  'sound': 'Flow of sounds across the name',
  'yinyang': 'Balance of odd and even stroke counts',
  'usability': 'How common and easy to read the name is',
};

const Map<String, String> _gradeLabelsEn = {
  'daegil': 'Very favorable',
  'gil': 'Favorable',
  'mixed': 'Mixed',
  'hyung': 'Unfavorable',
  'harmony': 'Harmonious',
  'skewed': 'Skewed',
  'good': 'Good',
  'normal': 'Fair',
  'caution': 'Needs care',
  'excellent': 'Excellent',
  'partial': 'Partial',
  'lacking': 'Weak',
};

String gradeLabelEn(DimensionScore dimension) =>
    _gradeLabelsEn[dimension.grade.code] ?? dimension.grade.label;

/// The one-line reason on a result card: only genuine strengths, in
/// English. Mirrors the rule in the reused reason_line.dart (saju
/// balance only at 70+, suri only when favorable).
String englishReason(NameAnalysis a) {
  final parts = <String>[];
  final yongsin = a.saju.yongsin;
  if (yongsin != null && a.resource.score >= 70) {
    parts.add('${elementNamesEn[yongsin]} energy balance');
  }
  final suriCode = a.suri.grade.code;
  if (suriCode == SuriGradeCode.daegil || suriCode == SuriGradeCode.gil) {
    parts.add('Favorable numbers');
  }
  if (a.yinyang.score >= 80) parts.add('Yin-yang harmony');
  return parts.join(' · ');
}

/// One-line saju summary for the detail screen.
String sajuSummaryEn(SajuResult saju) {
  final buf = StringBuffer('Day master: ${saju.dayMaster} '
      '(${elementNamesEn[saju.dayElement] ?? saju.dayElement}). ');
  if (saju.yongsin != null) {
    buf.write('Energy your saju needs: '
        '${elementNamesEn[saju.yongsin]}');
    if (saju.huishin != null) {
      buf.write(', with ${elementNamesEn[saju.huishin]} as support');
    }
    buf.write('.');
  } else {
    buf.write('No single balancing element stood out.');
  }
  if (saju.hour == null) {
    buf.write(' Birth time unknown, so this reading uses 6 characters '
        'instead of 8.');
  }
  return buf.toString();
}
