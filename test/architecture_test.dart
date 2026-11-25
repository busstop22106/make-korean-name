import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Mirrors the 작명별 layer rule (AGENTS.md): lib/engine is pure Dart,
// and storage goes through SafePrefs only.
void main() {
  test('engine and data files have no Flutter imports', () {
    final lib = Directory('lib');
    final files = lib
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .where((f) =>
            f.path.contains('/engine/') || f.path.contains('/data/'))
        .toList();
    expect(files, isNotEmpty);
    for (final file in files) {
      final src = file.readAsStringSync();
      expect(src, isNot(contains('package:flutter')),
          reason: '${file.path} imports Flutter');
      expect(src, isNot(contains('dart:ui')), reason: file.path);
    }
  });

  test('SharedPreferences is only touched via SafePrefs', () {
    final lib = Directory('lib');
    final files = lib
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .toList();
    for (final file in files) {
      if (file.path.endsWith('services/safe_prefs.dart')) continue;
      final src = file.readAsStringSync();
      expect(src, isNot(contains('shared_preferences')),
          reason: '${file.path} touches shared_preferences directly');
      expect(src, isNot(contains('SharedPreferences.getInstance')),
          reason: file.path);
    }
  });
}
