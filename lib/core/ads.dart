import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

/// Rewarded video ads (Google AdMob): the only ads in the app. A player
/// may choose to watch one to open certain items (`adUnlockable` in the
/// catalog); nothing plays by itself, and never during a focus session.
///
/// The unit ids below are Google's public test ids, which always serve a
/// test video. Before release put the real ones from the AdMob console
/// here, and the app ids in AndroidManifest.xml and ios/Runner/Info.plist.
class Ads {
  static const _testRewardedAndroid = 'ca-app-pub-3940256099942544/5224354917';
  static const _testRewardedIos = 'ca-app-pub-3940256099942544/1712485313';

  // Real rewarded unit ids from AdMob; empty means use the test ids.
  static const _rewardedAndroid = 'ca-app-pub-3017821343173608/2786356413';
  static const _rewardedIos = 'ca-app-pub-3017821343173608/1856418122';

  static Future<bool>? _startup;
  static RewardedAd? _ready;
  static bool _loading = false;

  /// Asks for consent where the law needs it (Google's UMP message, set up
  /// in AdMob → Privacy & messaging), then starts the SDK. True when ads
  /// may be requested.
  static Future<bool> _start() async {
    final consent = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () async {
        await ConsentForm.loadAndShowConsentFormIfRequired((_) {});
        if (!consent.isCompleted) consent.complete();
      },
      (_) {
        if (!consent.isCompleted) consent.complete();
      },
    );
    await consent.future;
    if (!await ConsentInformation.instance.canRequestAds()) return false;
    try {
      await MobileAds.instance.initialize();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Whether the player must be offered a way to change their ad consent.
  static Future<bool> privacyOptionsRequired() async {
    if (!supported) return false;
    return await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() ==
        PrivacyOptionsRequirementStatus.required;
  }

  /// Opens the consent form again so the player can change their choice.
  static void showPrivacyOptions() {
    ConsentForm.showPrivacyOptionsForm((_) {});
  }

  static bool get supported =>
      !Platform.environment.containsKey('FLUTTER_TEST') && (Platform.isIOS || Platform.isAndroid);

  static String get rewardedId {
    final real = Platform.isIOS ? _rewardedIos : _rewardedAndroid;
    if (kReleaseMode && real.isNotEmpty) return real;
    return Platform.isIOS ? _testRewardedIos : _testRewardedAndroid;
  }

  /// Starts the SDK and loads a video in the background; safe to repeat.
  static Future<bool> prepare() async {
    if (!supported) return false;
    if (!await (_startup ??= _start())) return false;
    if (_ready != null || _loading) return true;
    _loading = true;
    await RewardedAd.load(
      adUnitId: rewardedId,
      // Not personalised: no tracking, so no App Tracking Transparency prompt.
      request: const AdRequest(nonPersonalizedAds: true),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _ready = ad;
          _loading = false;
        },
        onAdFailedToLoad: (_) => _loading = false,
      ),
    );
    return true;
  }

  /// Plays a video. True once the player has earned the reward; false if
  /// none was ready or they closed it early.
  static Future<bool> showRewarded() async {
    final ad = _ready;
    if (ad == null) {
      unawaited(prepare());
      return false;
    }
    _ready = null;
    final done = Completer<bool>();
    var earned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        if (!done.isCompleted) done.complete(earned);
        unawaited(prepare());
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        if (!done.isCompleted) done.complete(false);
        unawaited(prepare());
      },
    );
    await ad.show(onUserEarnedReward: (_, _) => earned = true);
    return done.future;
  }
}

const _testBannerAndroid = 'ca-app-pub-3940256099942544/9214589741';
const _testBannerIos = 'ca-app-pub-3940256099942544/2435281174';

// Real banner unit ids from AdMob; empty means use the test ids.
const _bannerAndroid = 'ca-app-pub-3017821343173608/4674153154';
const _bannerIos = 'ca-app-pub-3017821343173608/4291009771';

String get _bannerId {
  final real = Platform.isIOS ? _bannerIos : _bannerAndroid;
  if (kReleaseMode && real.isNotEmpty) return real;
  return Platform.isIOS ? _testBannerIos : _testBannerAndroid;
}

/// A quiet banner at the end of a browsing screen (stats, leaderboard);
/// never in a world or while focusing. Takes no room until one loads.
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
    if (!await Ads.prepare()) return;
    final size = AdSize.getInlineAdaptiveBannerAdSize(width, 60);
    if (!mounted) return;
    await _ad?.dispose();
    final ad = BannerAd(
      adUnitId: _bannerId,
      size: size,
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
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(width: ad.size.width.toDouble(), height: 60, child: AdWidget(ad: ad)),
        ),
      ),
    );
  }
}
