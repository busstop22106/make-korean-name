import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:make_korean_name/engine/share_link.dart';
import 'package:make_korean_name/screens/shared_name_screen.dart';
import 'package:make_korean_name/theme.dart';

const _hanjaName = SharedName(
  surname: '이',
  givenName: '채미',
  surnameHanja: '李',
  hanja: '彩美',
  romanization: 'Lee Chae-mi',
  score: 91,
  meaning: 'bright · beautiful',
);

const _pureKoreanName = SharedName(
  surname: '김',
  givenName: '하늘',
  romanization: 'Kim Ha-neul',
  score: 85,
  meaning: 'a native Korean word',
);

void main() {
  group('ShareLinkCodec', () {
    test('round-trips a hanja name', () {
      final uri = ShareLinkCodec.buildUri(_hanjaName);
      expect(ShareLinkCodec.tryParse(uri), _hanjaName);
    });

    test('round-trips a pure Korean name with empty hanja', () {
      final uri = ShareLinkCodec.buildUri(_pureKoreanName);
      final parsed = ShareLinkCodec.tryParse(uri);
      expect(parsed, _pureKoreanName);
      expect(parsed!.isPureKorean, isTrue);
      expect(parsed.hanjaName, '');
    });

    test('builds a link on the share page host and path', () {
      final link = ShareLinkCodec.buildLink(_hanjaName);
      expect(link, startsWith(ShareLinkCodec.baseUrl));
      expect(link, contains('surname='));
      expect(link, contains('score=91'));
    });

    test('encodes only the result — no birth or input params', () {
      final uri = ShareLinkCodec.buildUri(_hanjaName);
      expect(
        uri.queryParameters.keys,
        {'surname', 'given', 'shanja', 'hanja', 'roman', 'score', 'meaning'},
      );
    });

    test('accepts the path without a trailing slash', () {
      final link = ShareLinkCodec.buildLink(_hanjaName)
          .replaceFirst('/s/?', '/s?');
      expect(ShareLinkCodec.tryParseLink(link), _hanjaName);
    });

    test('rejects a wrong host', () {
      final uri = ShareLinkCodec.buildUri(_hanjaName)
          .replace(host: 'example.com');
      expect(ShareLinkCodec.tryParse(uri), isNull);
    });

    test('rejects a wrong path', () {
      final uri = ShareLinkCodec.buildUri(_hanjaName)
          .replace(path: '/other/page');
      expect(ShareLinkCodec.tryParse(uri), isNull);
    });

    test('rejects missing params', () {
      final uri = Uri.parse(
        '${ShareLinkCodec.baseUrl}?surname=%EC%9D%B4&given=%EC%B1%84%EB%AF%B8',
      );
      expect(ShareLinkCodec.tryParse(uri), isNull);
    });

    test('rejects a non-numeric score', () {
      final link = ShareLinkCodec.buildLink(_hanjaName)
          .replaceAll('score=91', 'score=high');
      expect(ShareLinkCodec.tryParseLink(link), isNull);
    });

    test('rejects an out-of-range score', () {
      final link = ShareLinkCodec.buildLink(_hanjaName)
          .replaceAll('score=91', 'score=140');
      expect(ShareLinkCodec.tryParseLink(link), isNull);
    });

    test('rejects non-Hangul names', () {
      final uri = ShareLinkCodec.buildUri(_hanjaName)
          .replace(queryParameters: {
        'surname': 'Lee',
        'given': 'Chae',
        'roman': 'Lee Chae-mi',
        'score': '91',
      });
      expect(ShareLinkCodec.tryParse(uri), isNull);
    });

    test('tryParseLink returns null for garbage', () {
      expect(ShareLinkCodec.tryParseLink('not a url'), isNull);
      expect(ShareLinkCodec.tryParseLink(''), isNull);
      expect(
        ShareLinkCodec.tryParseLink('https://busstop22106.github.io/'),
        isNull,
      );
    });
  });

  testWidgets('shared name screen renders the shared name', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.theme,
        home: const SharedNameScreen(shared: _hanjaName),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('이채미'), findsWidgets);
    expect(find.textContaining('彩美'), findsWidgets);
    expect(find.text('Lee Chae-mi'), findsOneWidget);
    expect(find.text('Score 91 / 100'), findsOneWidget);
    expect(find.text('bright'), findsOneWidget);
    expect(find.text('beautiful'), findsOneWidget);
    expect(find.text('Make your own name'), findsOneWidget);
    // No ads, no save button on the display-only screen.
    expect(find.text('Save'), findsNothing);
  });

  testWidgets('shared name screen renders a pure Korean name',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.theme,
        home: const SharedNameScreen(shared: _pureKoreanName),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('김하늘'), findsWidgets);
    expect(find.text('Kim Ha-neul'), findsOneWidget);
    expect(find.textContaining('no hanja'), findsOneWidget);
  });

  testWidgets('shared name screen CTA opens the input screen',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.theme,
        home: const SharedNameScreen(shared: _hanjaName),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Make your own name'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Korean name?'), findsOneWidget);
  });
}
