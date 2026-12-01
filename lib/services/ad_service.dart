import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Ads: banner only, Google test IDs only.
///
/// TODO (MacBook): replace the test IDs below with the real AdMob IDs
/// from the AdMob console, and put the real app ID in
/// android/app/src/main/AndroidManifest.xml
/// (com.google.android.gms.ads.APPLICATION_ID). Do NOT ship the test
/// app ID to production.
class AdService {
  /// TODO (MacBook): replace with the real AdMob app ID.
  static const String testAppId = 'ca-app-pub-2198921607879570~2467622799';

  /// TODO (MacBook): replace with the real banner ad unit ID.
  static const String testBannerAdUnitId =
      'ca-app-pub-2198921607879570/8500171966';

  static bool _initialized = false;

  /// Initialize Mobile Ads. Never throws — ads are optional.
  static Future<void> initialize() async {
    if (_initialized) return;
    try {
      await MobileAds.instance.initialize();
      _initialized = true;
    } catch (e) {
      debugPrint('AdService: initialize failed: $e');
    }
  }
}

/// A banner ad pinned to the bottom of the results screen.
/// Shows nothing (zero height) until the ad loads or if it fails.
class BannerAdWidget extends StatefulWidget {
  const BannerAdWidget({super.key});

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  BannerAd? _ad;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _ad = BannerAd(
      size: AdSize.banner,
      adUnitId: AdService.testBannerAdUnitId,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('BannerAdWidget: failed to load: $error');
          ad.dispose();
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (!_loaded || ad == null) return const SizedBox.shrink();
    return SizedBox(
      width: ad.size.width.toDouble(),
      height: ad.size.height.toDouble(),
      child: AdWidget(ad: ad),
    );
  }
}
