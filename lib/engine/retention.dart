// Local-only retention: daily streak, phrase of the day, and
// collectible badge cards. No notifications, no server, no images —
// badge art is drawn with Canvas in the UI. All state is plain data
// persisted as JSON through SafePrefs by the streak service.
// Pure Dart: no Flutter imports.

/// One day the app was opened, as 'yyyy-MM-dd'.
String dayKey(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

/// The current streak: consecutive days ending today or yesterday.
/// [openDays] is the set of day keys the app was opened. A gap of
/// more than one day breaks the streak.
int currentStreak(Set<String> openDays, DateTime today) {
  var streak = 0;
  var cursor = DateTime(today.year, today.month, today.day);
  // A streak is alive if the app was opened today or yesterday.
  if (!openDays.contains(dayKey(cursor))) {
    cursor = cursor.subtract(const Duration(days: 1));
    if (!openDays.contains(dayKey(cursor))) return 0;
  }
  while (openDays.contains(dayKey(cursor))) {
    streak++;
    cursor = cursor.subtract(const Duration(days: 1));
  }
  return streak;
}

/// Add today to the open-day set, keeping the last 60 days.
Set<String> recordOpenDay(Set<String> openDays, DateTime today) {
  final next = Set<String>.of(openDays)..add(dayKey(today));
  if (next.length <= 60) return next;
  final sorted = next.toList()..sort();
  return sorted.sublist(sorted.length - 60).toSet();
}

/// A Korean phrase for the day, rotating with the day of year.
class DailyPhrase {
  final String korean;
  final String romanized;
  final String english;
  const DailyPhrase({
    required this.korean,
    required this.romanized,
    required this.english,
  });
}

const List<DailyPhrase> dailyPhrases = [
  DailyPhrase(korean: '안녕하세요', romanized: 'Annyeonghaseyo', english: 'Hello'),
  DailyPhrase(korean: '감사합니다', romanized: 'Gamsahamnida', english: 'Thank you'),
  DailyPhrase(korean: '좋은 아침이에요', romanized: 'Joeun achimieyo', english: 'Good morning'),
  DailyPhrase(korean: '이름이 뭐예요?', romanized: 'Ireumi mwoyeyo?', english: 'What is your name?'),
  DailyPhrase(korean: '만나서 반가워요', romanized: 'Mannaseo bangawoyo', english: 'Nice to meet you'),
  DailyPhrase(korean: '잘 지냈어요?', romanized: 'Jal jinaesseoyo?', english: 'How have you been?'),
  DailyPhrase(korean: '좋은 하루 보내세요', romanized: 'Joeun haru bonaeseyo', english: 'Have a good day'),
  DailyPhrase(korean: '사랑해요', romanized: 'Saranghaeyo', english: 'I love you'),
  DailyPhrase(korean: '행복하세요', romanized: 'Haengbokhaseyo', english: 'Be happy'),
  DailyPhrase(korean: '힘내세요', romanized: 'Himnaeseyo', english: 'Cheer up / You can do it'),
  DailyPhrase(korean: '맛있게 드세요', romanized: 'Masitge deuseyo', english: 'Enjoy your meal'),
  DailyPhrase(korean: '잘 자요', romanized: 'Jal jayo', english: 'Good night'),
  DailyPhrase(korean: '축하해요', romanized: 'Chukhahaeyo', english: 'Congratulations'),
  DailyPhrase(korean: '괜찮아요', romanized: 'Gwaenchanayo', english: 'It is okay'),
  DailyPhrase(korean: '미안해요', romanized: 'Mianhaeyo', english: 'I am sorry'),
  DailyPhrase(korean: '도와주세요', romanized: 'Dowajuseyo', english: 'Please help me'),
  DailyPhrase(korean: '어디에 있어요?', romanized: 'Eodie isseoyo?', english: 'Where is it?'),
  DailyPhrase(korean: '얼마예요?', romanized: 'Eolmayeyo?', english: 'How much is it?'),
  DailyPhrase(korean: '정말 좋아요', romanized: 'Jeongmal joayo', english: 'I really like it'),
  DailyPhrase(korean: '대단해요', romanized: 'Daedanhaeyo', english: 'Amazing'),
  DailyPhrase(korean: '기쁘네요', romanized: 'Gippeuneyo', english: 'I am glad'),
  DailyPhrase(korean: '오늘 날씨가 좋아요', romanized: 'Oneul nalssiga joayo', english: 'The weather is nice today'),
  DailyPhrase(korean: '한국어를 배우고 있어요', romanized: 'Hangugeoreul baeugo isseoyo', english: 'I am learning Korean'),
  DailyPhrase(korean: '제 이름은 ...이에요', romanized: 'Je ireumeun ...ieyo', english: 'My name is ...'),
  DailyPhrase(korean: '다시 만나요', romanized: 'Dasi mannayo', english: 'See you again'),
  DailyPhrase(korean: '건강하세요', romanized: 'Geonganghaseyo', english: 'Stay healthy'),
  DailyPhrase(korean: '꿈을 이루세요', romanized: 'Kkumeul iruseyo', english: 'Achieve your dreams'),
  DailyPhrase(korean: '오늘도 좋은 날이에요', romanized: 'Oneuldo joeun narieyo', english: 'Today is a good day too'),
  DailyPhrase(korean: '함께 가요', romanized: 'Hamkke gayo', english: 'Let us go together'),
  DailyPhrase(korean: '새해 복 많이 받으세요', romanized: 'Saehae bok mani badeuseyo', english: 'Happy New Year'),
];

DailyPhrase phraseOfTheDay(DateTime date) {
  final dayOfYear =
      DateTime(date.year, date.month, date.day)
              .difference(DateTime(date.year, 1, 1))
              .inDays +
          1;
  return dailyPhrases[(dayOfYear - 1) % dailyPhrases.length];
}

/// A collectible badge, earned locally.
class BadgeDef {
  final String id;
  final String title;
  final String description;
  const BadgeDef({
    required this.id,
    required this.title,
    required this.description,
  });
}

const List<BadgeDef> badgeDefs = [
  BadgeDef(id: 'first_name', title: 'First Name', description: 'Reveal your first Korean name.'),
  BadgeDef(id: 'streak_3', title: '3-Day Streak', description: 'Open the app 3 days in a row.'),
  BadgeDef(id: 'streak_7', title: '7-Day Streak', description: 'Open the app 7 days in a row.'),
  BadgeDef(id: 'streak_30', title: '30-Day Streak', description: 'Open the app 30 days in a row.'),
  BadgeDef(id: 'collector', title: 'Collector', description: 'Save 3 names.'),
  BadgeDef(id: 'sharer', title: 'Sharer', description: 'Share a name card.'),
  BadgeDef(id: 'quiz_star', title: 'Quiz Star', description: 'Score 8 or more in the 30-second quiz.'),
  BadgeDef(id: 'explorer', title: 'Explorer', description: 'Try the birthday-chart game.'),
];

/// The counters badges are computed from. All local.
class RetentionState {
  final Set<String> openDays;
  final int generatedCount;
  final int shareCount;
  final int quizBest;
  final int savedCount;
  final bool playedBirthdayChart;

  const RetentionState({
    this.openDays = const {},
    this.generatedCount = 0,
    this.shareCount = 0,
    this.quizBest = 0,
    this.savedCount = 0,
    this.playedBirthdayChart = false,
  });

  Map<String, dynamic> toJson() => {
        'openDays': openDays.toList(),
        'generatedCount': generatedCount,
        'shareCount': shareCount,
        'quizBest': quizBest,
        'savedCount': savedCount,
        'playedBirthdayChart': playedBirthdayChart,
      };

  static RetentionState fromJson(Map<String, dynamic> json) {
    final days = json['openDays'];
    return RetentionState(
      openDays: days is List
          ? days.whereType<String>().toSet()
          : const {},
      generatedCount: (json['generatedCount'] as num?)?.toInt() ?? 0,
      shareCount: (json['shareCount'] as num?)?.toInt() ?? 0,
      quizBest: (json['quizBest'] as num?)?.toInt() ?? 0,
      savedCount: (json['savedCount'] as num?)?.toInt() ?? 0,
      playedBirthdayChart: json['playedBirthdayChart'] as bool? ?? false,
    );
  }

  RetentionState copyWith({
    Set<String>? openDays,
    int? generatedCount,
    int? shareCount,
    int? quizBest,
    int? savedCount,
    bool? playedBirthdayChart,
  }) =>
      RetentionState(
        openDays: openDays ?? this.openDays,
        generatedCount: generatedCount ?? this.generatedCount,
        shareCount: shareCount ?? this.shareCount,
        quizBest: quizBest ?? this.quizBest,
        savedCount: savedCount ?? this.savedCount,
        playedBirthdayChart: playedBirthdayChart ?? this.playedBirthdayChart,
      );
}

/// Earned badge ids for a state, given today's date for the streak.
Set<String> earnedBadges(RetentionState state, DateTime today) {
  final earned = <String>{};
  final streak = currentStreak(state.openDays, today);
  if (state.generatedCount > 0) earned.add('first_name');
  if (streak >= 3) earned.add('streak_3');
  if (streak >= 7) earned.add('streak_7');
  if (streak >= 30) earned.add('streak_30');
  if (state.savedCount >= 3) earned.add('collector');
  if (state.shareCount > 0) earned.add('sharer');
  if (state.quizBest >= 8) earned.add('quiz_star');
  if (state.playedBirthdayChart) earned.add('explorer');
  return earned;
}

/// True when the stored birth month/day falls within the next
/// [withinDays] days (any year) — for the birthday reminder banner.
bool birthdayIsNear(DateTime birthMonthDay, DateTime today,
    {int withinDays = 7}) {
  for (var i = 0; i <= withinDays; i++) {
    final day = today.add(Duration(days: i));
    if (day.month == birthMonthDay.month && day.day == birthMonthDay.day) {
      return true;
    }
  }
  return false;
}
