import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../game_engine.dart';
import '../utils/storage_manager.dart';
import '../utils/audio_manager.dart';
import '../utils/theme.dart';

class MainMenuOverlay extends StatelessWidget {
  final Game game;
  const MainMenuOverlay({super.key, required this.game});

  AirDodgeGame get _game => game as AirDodgeGame;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black,
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(flex: 2),
              // Title
              _buildTitle(),
              const SizedBox(height: 8),
              _buildSubtitle(),
              const Spacer(flex: 1),
              // Play button
              _buildPlayButton(),
              const SizedBox(height: 40),
              // Stats row
              _buildStatsRow(),
              const SizedBox(height: 32),
              // Bottom buttons
              _buildBottomButtons(context),
              const Spacer(flex: 1),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF00FF00), width: 2),
      ),
      child: const Text(
        'AIR DODGE',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'Press Start 2P',
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: Color(0xFF00FF00),
          height: 1.5,
        ),
      ),
    );
  }

  Widget _buildSubtitle() {
    return const SizedBox.shrink();
  }

  Widget _buildPlayButton() {
    return GestureDetector(
      onTap: () {
        AudioManager().play('menu_tap');
        _game.startGame();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 24),
        decoration: BoxDecoration(
          color: const Color(0xFF00FF00),
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: const Text(
          'START',
          style: TextStyle(
            fontFamily: 'Press Start 2P',
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _StatBox(
          icon: Icons.emoji_events,
          label: 'BEST',
          value: '${StorageManager.highScore}',
          color: const Color(0xFFFFD700),
        ),
        const SizedBox(width: 32),
        _StatBox(
          icon: Icons.diamond,
          label: 'SHARDS',
          value: '${StorageManager.totalShards}',
          color: const Color(0xFF00CCFF),
        ),
      ],
    );
  }

  Widget _buildBottomButtons(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _IconBtn(
          icon: Icons.shopping_bag_outlined,
          label: 'SHOP',
          onTap: () {
            AudioManager().play('menu_tap');
            _game.overlays.remove('MainMenu');
            _game.overlays.add('Shop');
          },
        ),
        const SizedBox(width: 24),
        _IconBtn(
          icon: Icons.settings_outlined,
          label: 'SETTINGS',
          onTap: () {
            AudioManager().play('menu_tap');
            _game.overlays.remove('MainMenu');
            _game.overlays.add('Settings');
          },
        ),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatBox({required this.icon, required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black,
        border: Border.all(color: color, width: 2),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Press Start 2P',
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Press Start 2P',
              fontSize: 8,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _IconBtn({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.black,
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Press Start 2P',
                fontSize: 10,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
