import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../game_engine.dart';
import '../utils/storage_manager.dart';
import '../utils/audio_manager.dart';
import '../utils/theme.dart';


class GameOverOverlay extends StatefulWidget {
  final Game game;
  const GameOverOverlay({super.key, required this.game});

  @override
  State<GameOverOverlay> createState() => _GameOverOverlayState();
}

class _GameOverOverlayState extends State<GameOverOverlay> {
  AirDodgeGame get _game => widget.game as AirDodgeGame;

  bool get _isNewHighScore => _game.score >= StorageManager.highScore && _game.score > 0;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black,
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Game Over text
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    border: Border.all(color: const Color(0xFFFF0000), width: 2),
                  ),
                  child: const Text(
                    'GAME OVER',
                    style: TextStyle(
                      fontFamily: 'Press Start 2P',
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFF0000),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Score
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    border: Border.all(color: const Color(0xFFFFFF00), width: 2),
                  ),
                  child: Text(
                    '${_game.score}',
                    style: const TextStyle(
                      fontFamily: 'Press Start 2P',
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFFFF00),
                    ),
                  ),
                ),
                if (_isNewHighScore)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      border: Border.all(color: const Color(0xFF00FF00), width: 2),
                    ),
                    child: const Text(
                      'NEW BEST!',
                      style: TextStyle(
                        fontFamily: 'Press Start 2P',
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF00FF00),
                      ),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'BEST: ${StorageManager.highScore}',
                      style: const TextStyle(
                        fontFamily: 'Press Start 2P',
                        fontSize: 10,
                        color: Colors.white,
                      ),
                    ),
                  ),

                if (_game.shardsCollected > 0) ...[
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.diamond, color: Color(0xFFFFFF00), size: 18),
                      const SizedBox(width: 6),
                      Text(
                        '+${_game.shardsCollected}',
                        style: const TextStyle(
                          fontFamily: 'Press Start 2P',
                          fontSize: 12,
                          color: Color(0xFFFFFF00),
                        ),
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 32),

                // Restart button (most prominent)
                _buildButton(
                  label: 'RESTART',
                  color: const Color(0xFF00FFAA),
                  onTap: () {
                    AudioManager().play('menu_tap');
                    _game.startGame();
                  },
                  isPrimary: true,
                ),

                const SizedBox(height: 12),

                // Save Me button (only if available)
                if (_game.adManager?.canShowSaveMe ?? false) ...[
                  _buildButton(
                    label: '▶ SAVE ME (AD)',
                    color: const Color(0xFFFFCC00),
                    onTap: () {
                      AudioManager().play('menu_tap');
                      _game.adManager?.showRewardedAd(
                        onRewarded: () {
                          _game.continueAfterSaveMe();
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                ],

                const SizedBox(height: 12),

                // Menu button
                _buildButton(
                  label: 'MENU',
                  color: Colors.white.withValues(alpha: 0.5),
                  onTap: () => _game.returnToMenu(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildButton({
    required String label,
    required Color color,
    required VoidCallback onTap,
    bool isPrimary = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: isPrimary ? 18 : 14),
        decoration: BoxDecoration(
          color: isPrimary ? color : Colors.black,
          border: Border.all(color: color, width: 2),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Press Start 2P',
            fontSize: isPrimary ? 16 : 12,
            fontWeight: FontWeight.bold,
            color: isPrimary ? Colors.black : color,
          ),
        ),
      ),
    );
  }
}
