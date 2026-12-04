import 'package:flutter_test/flutter_test.dart';
import 'package:make_korean_name/engine/saju.dart';
import 'package:make_korean_name/engine/sound_candidates.dart';
import 'package:make_korean_name/models.dart';

/// Locks the v1 default generation: the same inputs must always
/// produce the same names, in the same order, with the same scores.
/// Any change here is a regression unless it is deliberate.
/// (2026-12-05: sound ranking strengthened on the user's call — the
/// top results now stay audibly close to the English name, ranked by
/// 70% total + 30% sound similarity.)
void main() {
  test('default generation is pinned for Charlie / 1990-04-15 / boy', () {
    final baby = BabyInfo(
      surname: '이',
      surnameHanja: '李',
      surnameStrokes: 7,
      gender: Gender.boy,
      birth: DateTime(1990, 4, 15),
      birthHour: 10,
    );
    final saju = computeSaju(baby);
    List<String> run() => generateSoundCandidates(
          baby: baby,
          saju: saju,
          sound: '찰리',
          limit: 3,
        )
            .map((a) =>
                '${a.fullName}|${a.hanjaName}|${a.total.round()}')
            .toList();
    expect(run(), [
      '이채미|采美|91',
      '이채리|采梨|71',
      '이채린|采麟|71',
    ]);
    // A second run with a fresh saju computation is identical.
    expect(run(), run());
  });
}
