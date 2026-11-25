import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:make_korean_name/screens/input_screen.dart';
import 'package:make_korean_name/theme.dart';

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
}
