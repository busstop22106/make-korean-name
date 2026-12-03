import 'package:flutter_test/flutter_test.dart';
import 'package:make_korean_name/engine/quiz.dart';

void main() {
  test('quiz generation is seeded and well-formed', () {
    final first = generateQuizQuestions(seed: 42);
    final second = generateQuizQuestions(seed: 42);
    expect(first, hasLength(10));
    expect(
      first.map((q) => q.hangulName).toList(),
      second.map((q) => q.hangulName).toList(),
    );
    for (final question in first) {
      expect(question.choices, hasLength(4));
      expect(question.choices, contains(question.correctAnswer));
      expect(question.choices.toSet(), hasLength(4));
    }
  });

  test('different seeds give different rounds', () {
    final a = generateQuizQuestions(seed: 1);
    final b = generateQuizQuestions(seed: 2);
    expect(
      a.map((q) => q.hangulName).toList(),
      isNot(b.map((q) => q.hangulName).toList()),
    );
  });

  test('quizHint reads the name aloud in English', () {
    final hint = quizHint('차운');
    expect(hint, contains('차'));
    expect(hint, contains('운'));
  });
}
