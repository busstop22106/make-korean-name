import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';

import 'engine/share_link.dart';
import 'screens/input_screen.dart';
import 'screens/shared_name_screen.dart';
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

class KoreanNameApp extends StatefulWidget {
  const KoreanNameApp({super.key});

  @override
  State<KoreanNameApp> createState() => _KoreanNameAppState();
}

class _KoreanNameAppState extends State<KoreanNameApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  late final AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSubscription;

  @override
  void initState() {
    super.initState();
    _appLinks = AppLinks();
    _handleInitialLink();
    _linkSubscription = _appLinks.uriLinkStream.listen(
      _openSharedName,
      onError: (_) {},
    );
  }

  /// A link that cold-started the app. Best-effort: any failure
  /// leaves the normal home screen.
  Future<void> _handleInitialLink() async {
    try {
      final uri = await _appLinks.getInitialLink();
      if (uri != null) _openSharedName(uri);
    } catch (_) {
      // Ignore — link handling must never break startup.
    }
  }

  /// Opens a valid share link as a display-only screen. Invalid
  /// links fall back to the normal home screen (no-op here).
  void _openSharedName(Uri uri) {
    final shared = ShareLinkCodec.tryParse(uri);
    if (shared == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _navigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (context) => SharedNameScreen(shared: shared),
        ),
      );
    });
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'Make Korean Name',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const InputScreen(),
    );
  }
}
