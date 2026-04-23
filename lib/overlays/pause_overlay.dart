import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../game_engine.dart';
import '../utils/storage_manager.dart';
import '../utils/audio_manager.dart';
import '../utils/theme.dart';

class PauseOverlay extends StatefulWidget {
  final Game game;
  const PauseOverlay({super.key, required this.game});

  @override
  State<PauseOverlay> createState() => _PauseOverlayState();
}

class _PauseOverlayState extends State<PauseOverlay> {
  bool _soundEnabled = true;
  bool _hapticsEnabled = true;

  AirDodgeGame get _game => widget.game as AirDodgeGame;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() {
      _soundEnabled = StorageManager.soundEnabled;
      _hapticsEnabled = StorageManager.hapticsEnabled;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black,
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.black,
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black,
                  border: Border.all(color: const Color(0xFF00FF00), width: 2),
                ),
                child: const Text(
                  'PAUSED',
                  style: TextStyle(
                    fontFamily: 'Press Start 2P',
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF00FF00),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Resume Button
              _buildButton(
                label: 'RESUME',
                icon: Icons.play_arrow_rounded,
                color: const Color(0xFF00FFAA),
                onTap: () {
                  AudioManager().play('menu_tap');
                  _game.togglePause();
                },
                isPrimary: true,
              ),
              const SizedBox(height: 16),

              // Sound Toggle
              _buildToggle(
                label: 'Sound Effects',
                value: _soundEnabled,
                onChanged: (val) async {
                  await StorageManager.setSoundEnabled(val);
                  setState(() => _soundEnabled = val);
                  if (val) AudioManager().play('menu_tap');
                },
              ),

              // Haptics Toggle
              _buildToggle(
                label: 'Vibration',
                value: _hapticsEnabled,
                onChanged: (val) async {
                  await StorageManager.setHapticsEnabled(val);
                  setState(() => _hapticsEnabled = val);
                  if (_soundEnabled) AudioManager().play('menu_tap');
                },
              ),
              const SizedBox(height: 24),

              // Quit Button
              _buildButton(
                label: 'QUIT TO MENU',
                icon: Icons.exit_to_app_rounded,
                color: const Color(0xFFFF3366),
                onTap: () {
                  AudioManager().play('menu_tap');
                  _game.returnToMenu();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    bool isPrimary = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        decoration: BoxDecoration(
          color: isPrimary ? color : Colors.black,
          border: Border.all(color: color, width: 2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isPrimary ? Colors.black : color, size: 24),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Press Start 2P',
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isPrimary ? Colors.black : color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToggle({
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Press Start 2P',
                fontSize: 10,
                color: Colors.white,
              ),
            ),
            Container(
              width: 40,
              height: 24,
              decoration: BoxDecoration(
                color: value ? const Color(0xFF00FF00) : Colors.black,
                border: Border.all(color: value ? Colors.black : Colors.white, width: 2),
              ),
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: AnimatedAlign(
                  duration: const Duration(milliseconds: 150),
                  alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: value ? Colors.black : Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
