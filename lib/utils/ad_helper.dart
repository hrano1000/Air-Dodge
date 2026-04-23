import 'dart:io';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdHelper {
  // ---- Test Ad Unit IDs ----
  static String get bannerAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-5482335697005737/9732743418';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-5482335697005737/1248107520';
    }
    throw UnsupportedError('Unsupported platform');
  }

  static String get interstitialAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-5482335697005737/5501854366';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-5482335697005737/8935025857';
    }
    throw UnsupportedError('Unsupported platform');
  }

  static String get rewardedAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-5482335697005737/8320782336';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-5482335697005737/3974343215';
    }
    throw UnsupportedError('Unsupported platform');
  }
}

class AdManager {
  // --- Banner ---
  BannerAd? bannerAd;
  bool isBannerLoaded = false;

  // --- Interstitial ---
  InterstitialAd? _interstitialAd;
  int _gameOverCount = 0;
  DateTime? _lastInterstitialTime;
  static const int _gameOversBeforeAd = 4;
  static const Duration _interstitialCooldown = Duration(minutes: 2);

  // --- Rewarded ---
  RewardedAd? _rewardedAd;
  bool _usedSaveMeThisGame = false;

  bool get canShowSaveMe => _rewardedAd != null && !_usedSaveMeThisGame;

  // --- Initialization ---
  void loadBannerAd({required Function() onLoaded}) {
    bannerAd = BannerAd(
      adUnitId: AdHelper.bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          isBannerLoaded = true;
          onLoaded();
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          isBannerLoaded = false;
        },
      ),
    )..load();
  }

  void loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: AdHelper.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _interstitialAd = null;
              loadInterstitialAd();
            },
          );
        },
        onAdFailedToLoad: (error) {
          _interstitialAd = null;
        },
      ),
    );
  }

  void loadRewardedAd() {
    RewardedAd.load(
      adUnitId: AdHelper.rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
        },
        onAdFailedToLoad: (error) {
          _rewardedAd = null;
        },
      ),
    );
  }

  // --- Show Logic ---
  void onGameOver() {
    _gameOverCount++;
  }

  bool shouldShowInterstitial() {
    if (_interstitialAd == null) return false;
    if (_gameOverCount < _gameOversBeforeAd) return false;
    if (_lastInterstitialTime != null &&
        DateTime.now().difference(_lastInterstitialTime!) < _interstitialCooldown) {
      return false;
    }
    return true;
  }

  void showInterstitial({required Function() onDismissed}) {
    if (_interstitialAd == null) return;
    _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _interstitialAd = null;
        _gameOverCount = 0;
        _lastInterstitialTime = DateTime.now();
        loadInterstitialAd();
        onDismissed();
      },
    );
    _interstitialAd!.show();
  }

  void showRewardedAd({required Function() onRewarded}) {
    if (_rewardedAd == null) return;
    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _rewardedAd = null;
        loadRewardedAd();
      },
    );
    _rewardedAd!.show(
      onUserEarnedReward: (ad, reward) {
        _usedSaveMeThisGame = true;
        onRewarded();
      },
    );
  }

  void resetForNewGame() {
    _usedSaveMeThisGame = false;
  }

  void dispose() {
    bannerAd?.dispose();
    _interstitialAd?.dispose();
    _rewardedAd?.dispose();
  }
}
