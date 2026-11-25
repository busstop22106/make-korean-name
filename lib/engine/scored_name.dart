// A scored name together with the birth info it was scored with, so
// the detail screen can save and rebuild it. Pure Dart.
import '../models.dart';

class ScoredName {
  final NameAnalysis analysis;
  final BabyInfo baby;
  const ScoredName({required this.analysis, required this.baby});
}

/// Merge two scored lists (e.g. boy + girl runs for a skipped gender),
/// keeping the best score per given name.
List<ScoredName> mergeScoredNames(
  List<ScoredName> a,
  List<ScoredName> b,
  int limit,
) {
  final best = <String, ScoredName>{};
  for (final scored in [...a, ...b]) {
    final prev = best[scored.analysis.givenName];
    if (prev == null || scored.analysis.total > prev.analysis.total) {
      best[scored.analysis.givenName] = scored;
    }
  }
  final list = best.values.toList()
    ..sort((x, y) => y.analysis.total.compareTo(x.analysis.total));
  return list.take(limit).toList();
}
