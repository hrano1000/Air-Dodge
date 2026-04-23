import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../game_engine.dart';
import '../utils/audio_manager.dart';
import '../utils/theme.dart';

class HudOverlay extends StatefulWidget {
  final Game game;
  const HudOverlay({super.key, required this.game});

  @override
  State<HudOverlay> createState() => _HudOverlayState();
}

class _HudOverlayState extends State<HudOverlay> with SingleTickerProviderStateMixin {
  AirDodgeGame get _game => widget.game as AirDodgeGame;
  int _displayScore = 0;
  int _displayShards = 0;
  bool _showFever = false;
  late AnimationController _feverPulse;

  @override
  void initState() {
    super.initState();
    _feverPulse = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    )..repeat(reverse: true);

    _game.onScoreChanged = () {
      if (mounted) setState(() => _displayScore = _game.score);
    };
    _game.onShardCollected = () {
      if (mounted) setState(() => _displayShards = _game.shardsCollected);
    };
    _game.onFeverStart = () {
      if (mounted) setState(() => _showFever = true);
    };
    _game.onFeverEnd = () {
      if (mounted) setState(() => _showFever = false);
    };
  }

  @override
  void dispose() {
    _feverPulse.dispose();
    _game.onScoreChanged = null;
    _game.onShardCollected = null;
    _game.onFeverStart = null;
    _game.onFeverEnd = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        // Leave space at top for potential banner ad
        padding: const EdgeInsets.only(top: 60, left: 16, right: 16),
        child: Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                // Shard counter (left)
        Positioned(
          left: 0,
          top: 6,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black,
              border: Border.all(color: const Color(0xFFFFFF00), width: 2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.diamond, color: Color(0xFFFFFF00), size: 18),
                const SizedBox(width: 6),
                Text(
                  '$_displayShards',
                  style: const TextStyle(
                    fontFamily: 'Press Start 2P',
                    fontSize: 12,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),

                // Pause Button (right)
        Positioned(
          right: 0,
          top: 0,
          child: GestureDetector(
            onTap: () {
              AudioManager().play('menu_tap');
              _game.togglePause();
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(Icons.pause, color: Colors.white, size: 24),
            ),
          ),
        ),

                // Score (center)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.black,
                        border: Border.all(color: const Color(0xFF00FF00), width: 2),
                      ),
                      child: Text(
                        '$_displayScore',
                        style: const TextStyle(
                          fontFamily: 'Press Start 2P',
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF00FF00),
                        ),
                      ),
                    ),
                    if (_showFever)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black,
                          border: Border.all(color: const Color(0xFFFF0000), width: 2),
                        ),
                        child: const Text(
                          'FEVER!',
                          style: TextStyle(
                            fontFamily: 'Press Start 2P',
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFFF0000),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          ],
        ),
      ),
    );
  }
}
