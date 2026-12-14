import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

/// Banner ads (Google AdMob). Never shown while focusing or in a world:
/// only on browsing screens such as Stats.
///
/// The unit ids below are Google's public test ids, which always serve a
/// "Test Ad". Before release put the real ones from the AdMob console
/// here, and the app ids in AndroidManifest.xml and ios/Runner/Info.plist.
class Ads {
  static const _testBannerAndroid = 'ca-app-pub-3940256099942544/9214589741';
  static const _testBannerIos = 'ca-app-pub-3940256099942544/2435281174';

  // Real banner unit ids from AdMob; empty means use the test ids.
  static const _bannerAndroid = '';
  static const _bannerIos = '';

  static bool _started = false;

  static bool get supported =>
      !Platform.environment.containsKey('FLUTTER_TEST') && (Platform.isIOS || Platform.isAndroid);

  static String get bannerId {
    final real = Platform.isIOS ? _bannerIos : _bannerAndroid;
    if (kReleaseMode && real.isNotEmpty) return real;
    return Platform.isIOS ? _testBannerIos : _testBannerAndroid;
  }

  /// Starts the SDK once; safe to call again.
  static Future<void> start() async {
    if (!supported || _started) return;
    _started = true;
    try {
      await MobileAds.instance.initialize();
    } catch (_) {
      // No ads is fine.
    }
  }
}

/// A banner as wide as its parent; takes no room until an ad has loaded
/// (or ever, when there is none).
class AdBanner extends StatefulWidget {
  const AdBanner({super.key, this.padding = const EdgeInsets.symmetric(vertical: 8)});
  final EdgeInsets padding;

  @override
  State<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends State<AdBanner> {
  BannerAd? _ad;
  bool _loaded = false;
  int? _width;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!Ads.supported) return;
    final w = MediaQuery.sizeOf(context).width.truncate() - 32;
    if (w == _width || w <= 0) return;
    _width = w;
    _load(w);
  }

  Future<void> _load(int width) async {
    await Ads.start();
    final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width);
    if (!mounted || size == null) return;
    await _ad?.dispose();
    final ad = BannerAd(
      adUnitId: Ads.bannerId,
      size: size,
      // Not personalised: no tracking, so no App Tracking Transparency prompt.
      request: const AdRequest(nonPersonalizedAds: true),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          if (identical(_ad, ad)) _ad = null;
          if (mounted) setState(() => _loaded = false);
        },
      ),
    );
    _ad = ad;
    _loaded = false;
    await ad.load();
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
    return Padding(
      padding: widget.padding,
      child: Center(
        child: SizedBox(
          width: ad.size.width.toDouble(),
          height: ad.size.height.toDouble(),
          child: ClipRRect(borderRadius: BorderRadius.circular(12), child: AdWidget(ad: ad)),
        ),
      ),
    );
  }
}
