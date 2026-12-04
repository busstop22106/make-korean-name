import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:make_korean_name/l10n/strings.dart';
import 'package:make_korean_name/screens/input_screen.dart';
import 'package:make_korean_name/theme.dart';

void main() {
  testWidgets('home scroll padding clears the system navigation bar',
      (tester) async {
    // View padding is in physical pixels; use a 1.0 ratio so the
    // 24 logical-pixel system bar stays 24 in the test.
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.padding = const FakeViewPadding(bottom: 24);
    addTearDown(tester.view.resetPadding);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.theme,
        home: const InputScreen(),
      ),
    );
    await tester.pump();
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    final scrollView = tester.widget<SingleChildScrollView>(
      find.byType(SingleChildScrollView),
    );
    final padding = scrollView.padding!.resolve(TextDirection.ltr);
    expect(padding.bottom, 44);
    expect(padding.left, 20);
    expect(padding.top, 20);
  });

  testWidgets('streak banner is not shown on the home screen',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.theme,
        home: const InputScreen(),
      ),
    );
    await tester.pump();
    expect(find.text(Strings.phraseTitle), findsNothing);
    expect(find.text(Strings.languageLabel), findsOneWidget);
  });
}
