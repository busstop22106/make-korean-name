// The 30-second name-reading quiz: hear (or read) a Korean name
// and pick its English reading. Questions are generated locally
// from the bundled name pools with a seed, so a quiz round is
// reproducible. Pure Dart: no Flutter imports.

import 'deterministic.dart';
import 'pronunciation.dart';
import 'romanization.dart';

/// One quiz question: a Hangul name and four English readings.
class QuizQuestion {
  final String hangulName;
  final List<String> choices;
  final int correctIndex;
  const QuizQuestion({
    required this.hangulName,
    required this.choices,
    required this.correctIndex,
  });

  String get correctAnswer => choices[correctIndex];
}

/// The pool of names the quiz draws from: real given names from the
/// bundled pure-Korean list plus common two-syllable names.
const List<String> _quizNames = [
  '가람', '가온', '가을', '겨울', '나래', '나봄', '누리', '다솜',
  '도윤', '민준', '서준', '하준', '예준', '주원', '지호', '지훈',
  '서연', '지우', '하은', '지아', '서아', '예린', '채원', '수아',
  '차운', '도현', '시우', '건우', '유준', '은우', '선우', '지안',
  '서윤', '지윤', '유나', '은서', '예서', '시아', '하린', '아린',
];

/// Generate [count] questions with [seed]. The same seed always
/// gives the same round. Choices are the correct reading plus three
/// distractors drawn from other names, shuffled with the seed.
List<QuizQuestion> generateQuizQuestions({int count = 10, int seed = 0}) {
  final names = seededShuffle(_quizNames, seed);
  final picked = names.take(count).toList();
  final questions = <QuizQuestion>[];
  for (var i = 0; i < picked.length; i++) {
    final name = picked[i];
    final correct = romanizeGivenName(name);
    final distractors = <String>[];
    for (final other in names) {
      if (other == name) continue;
      final reading = romanizeGivenName(other);
      if (reading != correct && !distractors.contains(reading)) {
        distractors.add(reading);
      }
      if (distractors.length == 3) break;
    }
    while (distractors.length < 3) {
      distractors.add('Name ${distractors.length + 1}');
    }
    final choices = seededShuffle(
      [correct, ...distractors],
      seed + i * 31 + 7,
    );
    questions.add(QuizQuestion(
      hangulName: name,
      choices: choices,
      correctIndex: choices.indexOf(correct),
    ));
  }
  return questions;
}

/// The "sounds like" hint shown after answering, for learning.
String quizHint(String hangulName) {
  return pronunciationGuide(hangulName)
      .map((e) => '${e.$1} ${e.$2}')
      .join(' · ');
}
