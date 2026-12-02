import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:make_korean_name/screens/input_screen.dart';
import 'package:make_korean_name/theme.dart';

/// Simulates the real background/foreground lifecycle sequence
/// (resumed -> inactive -> hidden -> paused -> hidden -> inactive ->
/// resumed). The framework asserts on invalid transitions, so the
/// shorthand paused -> resumed cannot be used.
Future<void> _backgroundAndForeground(WidgetTester tester) async {
  final binding = WidgetsBinding.instance;
  binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
  binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
  await tester.pump();
  binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
  binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  await tester.pump();
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('input screen renders the form', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.theme,
        home: const InputScreen(),
      ),
    );
    expect(find.text('Make Korean Name'), findsWidgets);
    expect(find.text("What's your\nKorean name?"), findsOneWidget);
    expect(find.text('Reveal my name'), findsOneWidget);
    expect(find.text("I don't know"), findsOneWidget);
  });

  testWidgets('keyboard returns after background and foreground',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.theme,
        home: const InputScreen(),
      ),
    );
    final nameField = find.byType(TextField).first;
    await tester.tap(nameField);
    await tester.enterText(nameField, 'Gg');
    await tester.pump();
    final focusNode = tester.widget<TextField>(nameField).focusNode;
    expect(focusNode?.hasFocus, isTrue);

    await _backgroundAndForeground(tester);
    expect(focusNode?.hasFocus, isTrue);
  });

  testWidgets('keyboard stays hidden when field was not being edited',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.theme,
        home: const InputScreen(),
      ),
    );
    await _backgroundAndForeground(tester);
    final focusNode =
        tester.widget<TextField>(find.byType(TextField).first).focusNode;
    expect(focusNode?.hasFocus, isFalse);
  });

  testWidgets('keyboard stays hidden when dismissed before backgrounding',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.theme,
        home: const InputScreen(),
      ),
    );
    final nameField = find.byType(TextField).first;
    await tester.tap(nameField);
    await tester.enterText(nameField, 'Gg');
    await tester.pump();
    final focusNode = tester.widget<TextField>(nameField).focusNode;
    expect(focusNode?.hasFocus, isTrue);

    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    expect(focusNode?.hasFocus, isFalse);

    await _backgroundAndForeground(tester);
    expect(focusNode?.hasFocus, isFalse);
  });
}
