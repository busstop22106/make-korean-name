import 'package:flutter_test/flutter_test.dart';
import 'package:make_korean_name/engine/retention.dart';

void main() {
  test('dayKey formats the local date', () {
    expect(dayKey(DateTime(2026, 12, 3, 23, 59)), '2026-12-03');
    expect(dayKey(DateTime(2026, 1, 5)), '2026-01-05');
  });

  test('currentStreak counts consecutive days only', () {
    final today = DateTime(2026, 12, 3);
    expect(currentStreak({'2026-12-03', '2026-12-02', '2026-12-01'}, today), 3);
    expect(currentStreak({'2026-12-03', '2026-12-01'}, today), 1);
    // A streak is still alive if the app was opened yesterday.
    expect(currentStreak({'2026-12-02'}, today), 1);
    expect(currentStreak({'2026-12-01'}, today), 0);
    expect(currentStreak({}, today), 0);
  });

  test('recordOpenDay adds today without duplicates', () {
    final days = recordOpenDay({'2026-12-02'}, DateTime(2026, 12, 3));
    expect(days, {'2026-12-02', '2026-12-03'});
    expect(recordOpenDay(days, DateTime(2026, 12, 3)), days);
  });

  test('phraseOfTheDay rotates and repeats after the list', () {
    final first = phraseOfTheDay(DateTime(2026, 1, 1));
    expect(first.korean, dailyPhrases.first.korean);
    expect(
      phraseOfTheDay(DateTime(2026, 1, 2)).korean,
      isNot(first.korean),
    );
    expect(
      phraseOfTheDay(DateTime(2026, 1, 1 + dailyPhrases.length)).korean,
      first.korean,
    );
    for (final phrase in dailyPhrases) {
      expect(phrase.romanized, isNotEmpty);
      expect(phrase.english, isNotEmpty);
    }
  });

  test('earnedBadges follows the counters', () {
    final today = DateTime(2026, 12, 3);
    const empty = RetentionState();
    expect(earnedBadges(empty, today), isEmpty);
    const firstName = RetentionState(generatedCount: 1);
    expect(earnedBadges(firstName, today), contains('first_name'));
    const streak3 = RetentionState(
      openDays: {'2026-12-03', '2026-12-02', '2026-12-01'},
    );
    expect(earnedBadges(streak3, today), contains('streak_3'));
    expect(earnedBadges(streak3, today), isNot(contains('streak_7')));
    const collector = RetentionState(savedCount: 3);
    expect(earnedBadges(collector, today), contains('collector'));
    const quizStar = RetentionState(quizBest: 8);
    expect(earnedBadges(quizStar, today), contains('quiz_star'));
    const explorer = RetentionState(playedBirthdayChart: true);
    expect(earnedBadges(explorer, today), contains('explorer'));
    expect(badgeDefs.map((b) => b.id), containsAll([
      'first_name', 'streak_3', 'streak_7', 'streak_30',
      'collector', 'sharer', 'quiz_star', 'explorer',
    ]));
  });

  test('birthdayIsNear looks a week ahead, any year', () {
    final today = DateTime(2026, 12, 3);
    expect(birthdayIsNear(DateTime(1990, 12, 3), today), isTrue);
    expect(birthdayIsNear(DateTime(1990, 12, 10), today), isTrue);
    expect(birthdayIsNear(DateTime(1990, 12, 11), today), isFalse);
    expect(birthdayIsNear(DateTime(1990, 12, 2), today), isFalse);
    expect(birthdayIsNear(DateTime(1990, 1, 1), DateTime(2026, 12, 30)), isTrue);
  });
}
