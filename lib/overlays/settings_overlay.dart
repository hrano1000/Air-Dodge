import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../game_engine.dart';
import '../utils/storage_manager.dart';
import '../utils/audio_manager.dart';
import '../utils/theme.dart';

class SettingsOverlay extends StatefulWidget {
  final Game game;
  const SettingsOverlay({super.key, required this.game});

  @override
  State<SettingsOverlay> createState() => _SettingsOverlayState();
}

class _SettingsOverlayState extends State<SettingsOverlay> {
  AirDodgeGame get _game => widget.game as AirDodgeGame;
  late bool _hapticsEnabled;
  late bool _soundEnabled;

  @override
  void initState() {
    super.initState();
    _hapticsEnabled = StorageManager.hapticsEnabled;
    _soundEnabled = StorageManager.soundEnabled;
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      AudioManager().play('menu_tap');
                      _game.overlays.remove('Settings');
                      _game.overlays.add('MainMenu');
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.black,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    'SETTINGS',
                    style: TextStyle(
                      fontFamily: 'Press Start 2P',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  const SizedBox(height: 8),

                  // Sound Toggle
                  _buildSettingTile(
                    icon: _soundEnabled ? Icons.volume_up : Icons.volume_off,
                    title: 'Sound Effects',
                    subtitle: 'Game audio and feedback',
                    trailing: _buildPixelToggle(
                      value: _soundEnabled,
                      onChanged: (value) async {
                        await StorageManager.setSoundEnabled(value);
                        setState(() => _soundEnabled = value);
                        if (value) AudioManager().play('menu_tap');
                      },
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Haptics Toggle
                  _buildSettingTile(
                    icon: _hapticsEnabled ? Icons.vibration : Icons.smartphone_outlined,
                    title: 'Haptic Feedback',
                    subtitle: 'Vibrate on actions',
                    trailing: _buildPixelToggle(
                      value: _hapticsEnabled,
                      onChanged: (value) async {
                        await StorageManager.setHapticsEnabled(value);
                        setState(() => _hapticsEnabled = value);
                        if (value) {
                          HapticFeedback.lightImpact();
                        }
                      },
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Privacy Policy
                  GestureDetector(
                    onTap: () {
                      AudioManager().play('menu_tap');
                      _game.overlays.add('PrivacyPolicy');
                    },
                    child: _buildSettingTile(
                      icon: Icons.privacy_tip_outlined,
                      title: 'Privacy Policy',
                      subtitle: 'View our privacy policy',
                      trailing: const Icon(
                        Icons.arrow_forward_ios,
                        color: Colors.white,
                        size: 14,
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // About
                  _buildSettingTile(
                    icon: Icons.info_outline,
                    title: 'About',
                    subtitle: 'Air Dodge v1.0.3',
                    trailing: const SizedBox(),
                  ),

                  const SizedBox(height: 48),

                  // Version info
                  Center(
                    child: Text(
                      'Made with Flame Engine',
                      style: const TextStyle(
                        fontFamily: 'Press Start 2P',
                        fontSize: 8,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget trailing,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black,
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF00FF00),
            ),
            child: Icon(icon, color: Colors.black, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Press Start 2P',
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontFamily: 'Press Start 2P',
                    fontSize: 8,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }

  Widget _buildPixelToggle({
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: Container(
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
    );
  }
}
