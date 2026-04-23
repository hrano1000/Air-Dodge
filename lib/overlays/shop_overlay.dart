import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../game_engine.dart';
import '../utils/storage_manager.dart';
import '../utils/theme.dart';
import '../utils/audio_manager.dart';

class ShopOverlay extends StatefulWidget {
  final Game game;
  const ShopOverlay({super.key, required this.game});

  @override
  State<ShopOverlay> createState() => _ShopOverlayState();
}

class _ShopOverlayState extends State<ShopOverlay> {
  AirDodgeGame get _game => widget.game as AirDodgeGame;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black,
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      AudioManager().play('menu_tap');
                      _game.overlays.remove('Shop');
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
                    'SHOP',
                    style: TextStyle(
                      fontFamily: 'Press Start 2P',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  // Shard balance
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      border: Border.all(color: const Color(0xFFFFFF00), width: 2),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.diamond, color: Color(0xFFFFFF00), size: 16),
                        const SizedBox(width: 6),
                        Text(
                          '${StorageManager.totalShards}',
                          style: const TextStyle(
                            fontFamily: 'Press Start 2P',
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFFFFF00),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  // Color Palettes section
                  _sectionHeader('COLOR PALETTES'),
                  const SizedBox(height: 12),
                  ...AppTheme.palettes.entries.map((e) => _buildPaletteCard(e.key, e.value)),

                  const SizedBox(height: 24),

                  // Trails section
                  _sectionHeader('TRAILS'),
                  const SizedBox(height: 12),
                  ...AppTheme.trails.entries.map((e) => _buildTrailCard(e.key, e.value)),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontFamily: 'Press Start 2P',
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildPaletteCard(String id, GamePalette palette) {
    final owned = palette.cost == 0 || StorageManager.ownedItems.contains(id);
    final equipped = StorageManager.equippedPalette == id;
    final canAfford = StorageManager.totalShards >= palette.cost;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: equipped
            ? palette.player
            : Colors.black,
        border: Border.all(
          color: equipped
              ? palette.player
              : Colors.white,
          width: 2,
        ),
      ),
      child: Row(
        children: [
          // Color preview dots
          Row(
            children: [
              _colorDot(palette.player),
              _colorDot(palette.accent),
              _colorDot(palette.spike),
            ],
          ),
          const SizedBox(width: 14),
          // Name
          Expanded(
            child: Text(
              palette.name,
              style: TextStyle(
                fontFamily: 'Press Start 2P',
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: equipped ? Colors.black : Colors.white,
              ),
            ),
          ),
          // Action button
          if (equipped)
            _badge('EQUIPPED', palette.player)
          else if (owned)
            _actionButton('EQUIP', palette.player, () async {
              await StorageManager.setEquippedPalette(id);
              AudioManager().play('equip');
              setState(() {});
            }, equipped: false)
          else
            _actionButton(
              '◆ ${palette.cost}',
              canAfford ? const Color(0xFFFFFF00) : Colors.white,
              canAfford
                  ? () async {
                      await StorageManager.purchaseItem(id, palette.cost);
                      await StorageManager.setEquippedPalette(id);
                      AudioManager().play('purchase');
                      setState(() {});
                    }
                  : null,
              equipped: false,
            ),
        ],
      ),
    );
  }

  Widget _buildTrailCard(String id, TrailConfig trail) {
    final owned = trail.cost == 0 || StorageManager.ownedItems.contains(id);
    final equipped = StorageManager.equippedTrail == id;
    final canAfford = StorageManager.totalShards >= trail.cost;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: equipped
            ? const Color(0xFF00FF00)
            : Colors.black,
        border: Border.all(
          color: equipped
              ? const Color(0xFF00FF00)
              : Colors.white,
          width: 2,
        ),
      ),
      child: Row(
        children: [
          // Particle preview
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF00FF00),
            ),
            child: Center(
              child: Text(
                '•' * trail.particleCount.clamp(1, 5),
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  trail.name,
                  style: TextStyle(
                    fontFamily: 'Press Start 2P',
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: equipped ? Colors.black : Colors.white,
                  ),
                ),
                Text(
                  '${trail.particleCount} particles',
                  style: const TextStyle(
                    fontFamily: 'Press Start 2P',
                    fontSize: 8,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          if (equipped)
            _badge('EQUIPPED', const Color(0xFF00FF00))
          else if (owned)
            _actionButton('EQUIP', const Color(0xFF00FF00), () async {
              await StorageManager.setEquippedTrail(id);
              AudioManager().play('equip');
              setState(() {});
            }, equipped: false)
          else
            _actionButton(
              '◆ ${trail.cost}',
              canAfford ? const Color(0xFFFFFF00) : Colors.white,
              canAfford
                  ? () async {
                      await StorageManager.purchaseItem(id, trail.cost);
                      await StorageManager.setEquippedTrail(id);
                      AudioManager().play('purchase');
                      setState(() {});
                    }
                  : null,
              equipped: false,
            ),
        ],
      ),
    );
  }

  Widget _colorDot(Color color) {
    return Container(
      width: 12,
      height: 12,
      margin: const EdgeInsets.only(right: 4),
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: Colors.white, width: 1),
      ),
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'Press Start 2P',
          fontSize: 8,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      ),
    );
  }

  Widget _actionButton(String text, Color color, VoidCallback? onTap, {bool equipped = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: onTap == null ? Colors.black : color,
          border: Border.all(color: color, width: 2),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontFamily: 'Press Start 2P',
            fontSize: 8,
            fontWeight: FontWeight.bold,
            color: onTap == null ? color : Colors.black,
          ),
        ),
      ),
    );
  }
}
