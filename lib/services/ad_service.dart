import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/constants.dart';

/// Wraps AdMob load/show logic for banner, interstitial and rewarded ads.
///
/// Uses Google's official **test** ad unit IDs. Replace these with the real
/// IDs (and the App ID in AndroidManifest.xml) before a Play Store release.
class AdService {
  AdService._();
  static final AdService instance = AdService._();

  // ---- Test ad unit IDs (replace before release) ----
  static const String bannerAdUnitId =
      'ca-app-pub-3940256099942544/6300978111';
  static const String interstitialAdUnitId =
      'ca-app-pub-3940256099942544/1033173712';
  static const String rewardedAdUnitId =
      'ca-app-pub-3940256099942544/5224354917';

  InterstitialAd? _interstitial;
  RewardedAd? _rewarded;

  Future<void> init() async {
    await MobileAds.instance.initialize();
    _loadInterstitial();
    _loadRewarded();
  }

  // ------------------------------------------------------------ Interstitial -
  void _loadInterstitial() {
    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitial = ad,
        onAdFailedToLoad: (error) {
          debugPrint('Interstitial failed to load: $error');
          _interstitial = null;
        },
      ),
    );
  }

  /// Shows an interstitial respecting the frequency cap of once every
  /// [AppConstants.interstitialEverySessions] completed sessions.
  Future<void> showInterstitialIfDue() async {
    final prefs = await SharedPreferences.getInstance();
    final count = (prefs.getInt(AppConstants.keyInterstitialCounter) ?? 0) + 1;
    await prefs.setInt(AppConstants.keyInterstitialCounter, count);

    if (count % AppConstants.interstitialEverySessions != 0) return;

    final ad = _interstitial;
    if (ad == null) {
      _loadInterstitial();
      return;
    }
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _interstitial = null;
        _loadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _interstitial = null;
        _loadInterstitial();
      },
    );
    await ad.show();
  }

  // --------------------------------------------------------------- Rewarded --
  void _loadRewarded() {
    RewardedAd.load(
      adUnitId: rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) => _rewarded = ad,
        onAdFailedToLoad: (error) {
          debugPrint('Rewarded failed to load: $error');
          _rewarded = null;
        },
      ),
    );
  }

  /// Shows the rewarded ad. Returns true if the user earned the reward.
  Future<bool> showRewarded() async {
    final ad = _rewarded;
    if (ad == null) {
      _loadRewarded();
      return false;
    }

    var earned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _rewarded = null;
        _loadRewarded();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _rewarded = null;
        _loadRewarded();
      },
    );

    await ad.show(
      onUserEarnedReward: (_, _) => earned = true,
    );
    return earned;
  }
}
