import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:make_korean_name/screens/detail_screen.dart';
import 'package:make_korean_name/screens/input_screen.dart';
import 'package:make_korean_name/engine/saju.dart';
import 'package:make_korean_name/engine/scored_name.dart';
import 'package:make_korean_name/engine/sound_candidates.dart';
import 'package:make_korean_name/models.dart';
import 'package:make_korean_name/theme.dart';

ScoredName _sample() {
  final baby = BabyInfo(
    surname: '이',
    surnameHanja: '李',
    surnameStrokes: 7,
    gender: Gender.boy,
    birth: DateTime(1990, 4, 15),
    birthHour: 10,
  );
  final analysis = generateSoundCandidates(
    baby: baby,
    saju: computeSaju(baby),
    sound: '찰리',
    limit: 1,
  ).first;
  return ScoredName(analysis: analysis, baby: baby);
}

void main() {
  testWidgets('detail screen renders, listens, and swaps a character',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.theme,
        home: DetailScreen(scored: _sample()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('이채미'), findsWidgets);
    expect(find.text('Listen'), findsOneWidget);
    expect(find.text('CHANGE A CHARACTER'), findsOneWidget);
    // Tapping an alternative hanja chip keeps the screen alive and
    // keeps the same given name on screen.
    final chips = find.byType(ChoiceChip);
    expect(chips, findsWidgets);
    await tester.ensureVisible(chips.last);
    await tester.pumpAndSettle();
    await tester.tap(chips.last);
    await tester.pumpAndSettle();
    expect(find.textContaining('이채미'), findsWidgets);
  });

  testWidgets('explore grid opens the learn screen', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.theme,
        home: const InputScreen(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Learn Korean names'));
    await tester.tap(find.text('Learn Korean names'));
    await tester.pumpAndSettle();
    expect(find.text('Learn Korean names'), findsWidgets);
    expect(find.text('GUIDES'), findsOneWidget);
  });

  testWidgets('refine section renders meaning, style, and era chips',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.theme,
        home: const InputScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Refine results (optional)'), findsOneWidget);
    expect(find.text('Brightness'), findsOneWidget);
    expect(find.text('Modern'), findsOneWidget);
    expect(find.text('2020s names'), findsOneWidget);
    expect(find.text('Same result every time'), findsOneWidget);
  });
}
