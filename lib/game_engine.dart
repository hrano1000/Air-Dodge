
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:vibration/vibration.dart';

import 'components/player.dart';
import 'components/spike.dart';
import 'components/shard.dart';
import 'components/background.dart';
import 'systems/fever_system.dart';
import 'systems/ghost_system.dart';
import 'systems/camera_shake.dart';
import 'utils/storage_manager.dart';
import 'utils/theme.dart';
import 'utils/audio_manager.dart';
import 'utils/ad_helper.dart';

enum GameState { idle, playing, paused, gameOver }

class AirDodgeGame extends FlameGame with TapCallbacks, HasCollisionDetection, WidgetsBindingObserver {
  // --- State ---
  GameState state = GameState.idle;
  int score = 0;
  int shardsCollected = 0;
  double _gameTime = 0;

  // --- Systems ---
  final FeverSystem feverSystem = FeverSystem();
  final GhostRecorder ghostRecorder = GhostRecorder();
  final CameraShake cameraShake = CameraShake();
  final AudioManager audio = AudioManager();
  AdManager? adManager;

  // --- Components ---
  late Player player;
  late GameBackground background;
  GhostPlayer? ghostPlayer;
  final List<Spike> _activeSpikes = [];
  final List<Shard> _activeShards = [];

  // --- Customization ---
  String equippedTrail = 'trail_default';
  String equippedPalette = 'palette_neon';
  GamePalette get currentPalette => AppTheme.getPalette(equippedPalette);

  // --- Fever ---
  bool get isFeverMode => feverSystem.isFever;

  // --- Callbacks ---
  VoidCallback? onScoreChanged;
  VoidCallback? onGameOver;
  VoidCallback? onShardCollected;
  VoidCallback? onFeverStart;
  VoidCallback? onFeverEnd;

  bool _wasFever = false;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Load customization
    equippedTrail = StorageManager.equippedTrail;
    equippedPalette = StorageManager.equippedPalette;

    // Background (added first, renders behind everything)
    background = GameBackground();
    world.add(background);

    // Player
    player = Player();
    player.position = Vector2(size.x / 2, size.y / 2);
    world.add(player);

    // Load ghost
    ghostPlayer = await GhostPlayer.loadFromStorage();
    if (ghostPlayer != null) {
      world.add(ghostPlayer!);
    }

    // Camera
    camera.viewfinder.anchor = Anchor.topLeft;

    // Show main menu
    overlays.add('MainMenu');

    // Observe lifecycle
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void onRemove() {
    WidgetsBinding.instance.removeObserver(this);
    super.onRemove();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      if (this.state == GameState.playing) {
        togglePause();
      }
    }
  }

  void startGame() {
    state = GameState.playing;
    score = 0;
    shardsCollected = 0;
    _gameTime = 0;

    // Reset systems
    feverSystem.reset();
    cameraShake.reset();
    ghostRecorder.startRecording();
    _wasFever = false;

    // Reset player
    player.reset(Vector2(size.x / 2, size.y / 2));
    player.boostSpeed(1.0);

    // Clear old obstacles
    _clearSpikes();
    _clearShards();

    // Reset ghost
    ghostPlayer?.reset();

    // Reload customization
    equippedTrail = StorageManager.equippedTrail;
    equippedPalette = StorageManager.equippedPalette;

    // Show HUD
    overlays.remove('MainMenu');
    overlays.remove('GameOver');
    overlays.remove('Shop');
    overlays.remove('Settings');
    overlays.add('HUD');
  }

  void gameOver() {
    if (state != GameState.playing) return;
    state = GameState.gameOver;

    ghostRecorder.stopRecording();
    player.isDead = true;
    player.stopThrust();
    player.emitDeathExplosion();
    cameraShake.heavyShake();
    audio.play('death');

    // Haptic
    if (StorageManager.hapticsEnabled) {
      Vibration.vibrate(duration: 100);
    }

    // Save scores
    _saveResults();

    // Clear HUD, show game over
    overlays.remove('HUD');
    overlays.add('GameOver');

    onGameOver?.call();
  }

  Future<void> _saveResults() async {
    // Save ghost if new high score
    await ghostRecorder.saveIfHighScore(score);

    if (score > StorageManager.highScore) {
      await StorageManager.setHighScore(score);
      // Reload ghost for next run
      ghostPlayer?.removeFromParent();
      ghostPlayer = await GhostPlayer.loadFromStorage();
      if (ghostPlayer != null) {
        world.add(ghostPlayer!);
      }
    }

    await StorageManager.addShards(shardsCollected);
  }

  void continueAfterSaveMe() {
    state = GameState.playing;
    
    // Clear obstacles so the player doesn't spawn on spikes
    _clearSpikes();
    _clearShards();

    // Reset player position to middle of screen
    player.reset(Vector2(size.x / 2, size.y / 2));
    player.isDead = false;
    player.velocity.y = Player.jumpImpulse; // Small upward boost on respawn

    // Use the countdown overlay instead of jumping straight to HUD
    overlays.remove('GameOver');
    state = GameState.paused;
    overlays.add('Countdown');
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (state == GameState.playing) {
      player.jump(); // Initial jump impulse
      player.startThrust(); // Start continuous thrust
      audio.play('jump'); // Play sound on start of thrust

      if (StorageManager.hapticsEnabled) {
        Vibration.vibrate(duration: 5); // Lighter vibration for continuous input
      }
    }
  }

  @override
  void onTapUp(TapUpEvent event) {
    player.stopThrust();
  }

  @override
  void onTapCancel(TapCancelEvent event) {
    player.stopThrust();
  }

  @override
  void update(double dt) {
    if (state == GameState.paused) return;
    super.update(dt);
    
    if (state != GameState.playing) return;

    _gameTime += dt;

    // Update systems
    feverSystem.update(dt);
    cameraShake.update(dt);

    // Fever callbacks
    if (feverSystem.isFever && !_wasFever) {
      _wasFever = true;
      onFeverStart?.call();
      audio.play('fever_start');
      player.boostSpeed(feverSystem.speedMultiplier);
    } else if (!feverSystem.isFever && _wasFever) {
      _wasFever = false;
      onFeverEnd?.call();
      audio.play('fever_end');
      player.boostSpeed(1.0);
    }

    // Ghost recording
    ghostRecorder.update(dt, player.position.x, player.position.y, player.currentSides);

    // Camera shake offset
    camera.viewfinder.position = cameraShake.offset;

    // --- Floor Collision (Lava) ---
    if (player.position.y >= size.y - player.size.y / 2) {
      gameOver();
    }

    // --- Wall Collision ---
    _checkWallBounce();

    // --- Spike Collision ---
    _checkSpikeCollision();

    // --- Shard Collision ---
    _checkShardCollision();

    // --- Shape Shifting ---
    _updateShape();
  }

  void togglePause() {
    if (state == GameState.playing) {
      state = GameState.paused;
      player.stopThrust();
      overlays.add('PauseMenu');
    } else if (state == GameState.paused) {
      // Resume requested -> Show countdown
      overlays.remove('PauseMenu');
      overlays.add('Countdown');
      // Game remains 'paused' until countdown finishes via onCountdownFinished()
    }
  }

  void onCountdownFinished() {
    overlays.remove('Countdown');
    overlays.add('HUD');
    state = GameState.playing;
  }

  void _checkWallBounce() {
    final playerX = player.position.x;
    final playerRadius = player.size.x / 2;

    if (playerX - playerRadius <= 0 || playerX + playerRadius >= size.x) {
      // Reverse horizontal velocity
      player.velocity.x = -player.velocity.x;

      // Clamp position
      if (playerX - playerRadius <= 0) {
        player.position.x = playerRadius;
      } else {
        player.position.x = size.x - playerRadius;
      }

      // Score
      score += feverSystem.scoreMultiplier;
      onScoreChanged?.call();
      audio.play('wall_bounce');

      // Track fever
      feverSystem.onWallHit(_gameTime);

      // Screen shake
      cameraShake.lightShake();

      // Haptic
      if (StorageManager.hapticsEnabled) {
        Vibration.vibrate(duration: 15);
      }

      // Generate new obstacles on the APPROACHING wall
      _regenerateObstacles();
    }
  }

  void _regenerateObstacles() {
    _clearSpikes();
    _clearShards();

    // Determine which wall we're now heading toward
    final side = player.velocity.x > 0 ? WallSide.right : WallSide.left;

    // Generate spikes
    final spikes = Spike.generateForWall(side, size.y, size.x);
    for (final spike in spikes) {
      world.add(spike);
      _activeSpikes.add(spike);
    }

    // Maybe spawn a shard
    final shards = Shard.spawnForWall(size.x, size.y);
    for (final shard in shards) {
      world.add(shard);
      _activeShards.add(shard);
    }
  }

  void _checkSpikeCollision() {
    for (final spike in _activeSpikes) {
      if (_rectOverlap(player, spike)) {
        gameOver();
        return;
      }
    }
  }

  void _checkShardCollision() {
    final toRemove = <Shard>[];
    for (final shard in _activeShards) {
      if (!shard.collected && _circleOverlap(player, shard, 24)) {
        shard.collect();
        shardsCollected++;
        onShardCollected?.call();
        audio.play('shard_collect');

        if (StorageManager.hapticsEnabled) {
          Vibration.vibrate(duration: 20);
        }
        toRemove.add(shard);
      }
    }
    for (final s in toRemove) {
      _activeShards.remove(s);
    }
  }

  void _updateShape() {
    // Every 5 points: 3 → 4 → 5 → 6 → 7 → 8
    final targetSides = 3 + (score ~/ 5);
    final clampedSides = targetSides.clamp(3, 8);
    if (clampedSides != player.currentSides) {
      audio.play('shape_shift');
    }
    player.shiftShape(clampedSides);
  }

  bool _rectOverlap(PositionComponent a, PositionComponent b) {
    final aLeft = a.position.x - a.size.x / 2;
    final aRight = a.position.x + a.size.x / 2;
    final aTop = a.position.y - a.size.y / 2;
    final aBottom = a.position.y + a.size.y / 2;

    final bLeft = b.position.x;
    final bRight = b.position.x + b.size.x;
    final bTop = b.position.y;
    final bBottom = b.position.y + b.size.y;

    return aLeft < bRight && aRight > bLeft && aTop < bBottom && aBottom > bTop;
  }

  bool _circleOverlap(PositionComponent a, PositionComponent b, double radius) {
    return a.position.distanceTo(b.position) < radius;
  }

  void _clearSpikes() {
    for (final spike in _activeSpikes) {
      spike.removeFromParent();
    }
    _activeSpikes.clear();
  }

  void _clearShards() {
    for (final shard in _activeShards) {
      shard.removeFromParent();
    }
    _activeShards.clear();
  }

  void returnToMenu() {
    state = GameState.idle;
    _clearSpikes();
    _clearShards();
    player.reset(Vector2(size.x / 2, size.y / 2));
    player.isDead = true; // Don't render while in menu

    overlays.remove('HUD');
    overlays.remove('GameOver');
    overlays.remove('Shop');
    overlays.remove('Settings');
    overlays.remove('PrivacyPolicy');
    overlays.remove('PauseMenu');
    overlays.remove('Countdown'); // Ensure countdown is removed
    overlays.add('MainMenu');
  }
}
