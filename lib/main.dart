import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'game_engine.dart';
import 'utils/storage_manager.dart';
import 'utils/consent_manager.dart';
import 'utils/ad_helper.dart';
import 'utils/theme.dart';
import 'utils/audio_manager.dart';
import 'overlays/main_menu.dart';
import 'overlays/game_over.dart';
import 'overlays/hud_overlay.dart';
import 'overlays/shop_overlay.dart';
import 'overlays/settings_overlay.dart';
import 'overlays/pause_overlay.dart';
import 'overlays/privacy_policy_overlay.dart';
import 'overlays/countdown_overlay.dart';
import 'overlays/crt_scanline_overlay.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Fullscreen immersive
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  // Initialize storage
  await StorageManager.init();

  // Initialize AdMob
  await MobileAds.instance.initialize();

  // UMP Consent
  final consentManager = ConsentManager();
  await consentManager.initialize();

  // Initialize audio
  await AudioManager().init();

  runApp(const AirDodgeApp());
}

class AirDodgeApp extends StatelessWidget {
  const AirDodgeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Prism Shift: Air Dodge',
      theme: AppTheme.themeData,
      debugShowCheckedModeBanner: false,
      home: const GameScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late AirDodgeGame _game;
  late AdManager _adManager;


  @override
  void initState() {
    super.initState();
    _game = AirDodgeGame();
    _adManager = AdManager();
    _game.adManager = _adManager;

    // Load ads
    _adManager.loadBannerAd(onLoaded: () {
      if (mounted) setState(() {});
    });
    _adManager.loadInterstitialAd();
    _adManager.loadRewardedAd();

    // Game over callback for ad logic
    _game.onGameOver = () {
      _adManager.onGameOver();

      // Show interstitial after 4 game overs
      if (_adManager.shouldShowInterstitial()) {
        _adManager.showInterstitial(onDismissed: () {});
      }
    };
  }

  @override
  void dispose() {
    _adManager.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        
        // Handle hardware back button based on active overlays
        if (_game.overlays.isActive('Shop') ||
            _game.overlays.isActive('Settings') || 
            _game.overlays.isActive('PrivacyPolicy')) {
          _game.returnToMenu();
        } else if (_game.state == GameState.playing) {
          _game.togglePause();
        } else if (_game.overlays.isActive('PauseMenu')) {
          _game.togglePause(); // Resumes via countdown
        } else if (_game.state == GameState.idle || _game.overlays.isActive('MainMenu')) {
          // If at main menu, allow the app to close
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Column(
            children: [
              // Banner Ad (top) - Now taking up dedicated space instead of overlaying
              if (_adManager.isBannerLoaded && _adManager.bannerAd != null)
                Container(
                  alignment: Alignment.center,
                  width: _adManager.bannerAd!.size.width.toDouble(),
                  height: _adManager.bannerAd!.size.height.toDouble(),
                  child: AdWidget(ad: _adManager.bannerAd!),
                ),
              
              // Game UI
              Expanded(
                child: CRTScanlineOverlay(
                  opacity: 0.08,
                  child: GameWidget<AirDodgeGame>(
                    game: _game,
                    overlayBuilderMap: {
                      'MainMenu': (context, game) => MainMenuOverlay(game: game),
                      'GameOver': (context, game) => GameOverOverlay(game: game),
                      'HUD': (context, game) => HudOverlay(game: game),
                      'Shop': (context, game) => ShopOverlay(game: game),
                      'Settings': (context, game) => SettingsOverlay(game: game),
                      'PauseMenu': (context, game) => PauseOverlay(game: game),
                      'Countdown': (context, game) => CountdownOverlay(game: game),
                      'PrivacyPolicy': (context, game) => PrivacyPolicyOverlay(game: game),
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
