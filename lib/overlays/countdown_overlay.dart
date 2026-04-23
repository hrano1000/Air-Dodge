import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../game_engine.dart';
import '../utils/theme.dart';

class CountdownOverlay extends StatelessWidget {
  final Game game;
  const CountdownOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    final dashGame = game as AirDodgeGame;
    
    // We use a StreamBuilder or AnimatedBuilder if we want smooth updates, 
    // but since the game loop updates frequently, 
    // we might need to trigger rebuilds.
    // However, simplest is to use a ValueListenable or just let the game trigger it?
    // Game doesn't trigger Flutter rebuilds automatically.
    // 
    // Better approach: StatefullWidget that ticks?
    // No, the game engine controls the "Resuming" state.
    // 
    // Let's use a ValueNotifier in the game for the timer?
    // 
    // Or simpler: The overlay is just a visual. 
    // The GAME enters "Resuming" state.
    // The overlay can be static "RESUMING..." or generic.
    // 
    // User wants "countdown 3secs".
    // I will use a `StreamBuilder` listening to a stream from the game?
    // Or just a periodic timer in the Overlay itself that calls "resume" on done?
    // 
    // "when user resume it should countdown 3secs before it will continue".
    // 
    // Approach A: Game Engine handles logic. Game exposes `resumeTimer`.
    // Overlay polls `resumeTimer`? No.
    // 
    // Approach B: Overlay handles countdown.
    // 1. User taps Resume in Pause Menu.
    // 2. Pause Menu closes.
    // 3. Game enters "Resuming" (frozen).
    // 4. Countdown Overlay opens.
    // 5. Countdown Overlay runs a 3s Animation/Timer.
    // 6. On complete, Overlay calls `game.setPlaying()` and closes itself.
    
    return Material(
      color: Colors.black.withValues(alpha: 0.7),
      child: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 3.0, end: 0.0),
          duration: const Duration(seconds: 3),
          onEnd: () {
            dashGame.onCountdownFinished();
          },
          builder: (context, value, child) {
            final int seconds = value.ceil();
            return Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.black,
                border: Border.all(color: const Color(0xFF00FF00), width: 4),
              ),
              child: Text(
                seconds > 0 ? '$seconds' : 'GO!',
                style: const TextStyle(
                  fontFamily: 'Press Start 2P',
                  fontSize: 64,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF00FF00),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
