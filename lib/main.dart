import 'package:flutter/material.dart';

import 'screens/input_screen.dart';
import 'services/ad_service.dart';
import 'services/locale_service.dart';
import 'services/safe_prefs.dart';
import 'services/streak_service.dart';
import 'theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SafePrefs.warmUp();
  await LocaleService.load();
  await AdService.initialize();
  await StreakService.recordOpen();
  runApp(const KoreanNameApp());
}

class KoreanNameApp extends StatelessWidget {
  const KoreanNameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Make Korean Name',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const InputScreen(),
    );
  }
}
