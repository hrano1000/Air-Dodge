import 'dart:math';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../game_engine.dart';

enum WallSide { left, right }

class Spike extends PositionComponent with CollisionCallbacks, HasGameReference<AirDodgeGame> {
  final WallSide side;

  Spike({required this.side, required Vector2 position, required Vector2 size})
      : super(position: position, size: size, anchor: Anchor.topLeft);

  @override
  Future<void> onLoad() async {
    add(RectangleHitbox());
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final palette = game.currentPalette;
    final paint = Paint()..color = palette.spike;
    final glowPaint = Paint()
      ..color = palette.spike.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    final toothWidth = 20.0;
    final toothCount = (size.y / toothWidth).ceil();

    for (int i = 0; i < toothCount; i++) {
      final yStart = i * toothWidth;
      final yEnd = min((i + 1) * toothWidth, size.y);
      final yMid = (yStart + yEnd) / 2;

      final path = Path();
      if (side == WallSide.left) {
        path.moveTo(0, yStart);
        path.lineTo(size.x, yMid);
        path.lineTo(0, yEnd);
      } else {
        path.moveTo(size.x, yStart);
        path.lineTo(0, yMid);
        path.lineTo(size.x, yEnd);
      }
      path.close();

      canvas.drawPath(path, glowPaint);
      canvas.drawPath(path, paint);
    }
  }

  /// Generate spikes for a wall, ensuring at least 30% safe zone.
  static List<Spike> generateForWall(WallSide side, double screenHeight, double screenWidth) {
    final random = Random();
    final spikes = <Spike>[];
    final spikeDepth = 28.0;
    final minSafeZone = screenHeight * 0.30;

    // Generate 1-3 spike clusters
    final clusterCount = 1 + random.nextInt(3);
    final totalSpikeHeight = screenHeight - minSafeZone;
    final maxClusterHeight = totalSpikeHeight / clusterCount;

    double usedHeight = 0;
    for (int c = 0; c < clusterCount; c++) {
      final clusterHeight = 40.0 + random.nextDouble() * (maxClusterHeight - 40).clamp(0, 200);
      if (usedHeight + clusterHeight > totalSpikeHeight) break;

      // Random Y within remaining area
      final maxY = screenHeight - clusterHeight - 20;
      final yPos = 20 + random.nextDouble() * (maxY - 20).clamp(0, maxY);

      // Check overlap with existing spikes
      bool overlaps = false;
      for (final existing in spikes) {
        if (yPos < existing.position.y + existing.size.y + 40 &&
            yPos + clusterHeight > existing.position.y - 40) {
          overlaps = true;
          break;
        }
      }
      if (overlaps) continue;

      final xPos = side == WallSide.left ? 0.0 : screenWidth - spikeDepth;
      spikes.add(Spike(
        side: side,
        position: Vector2(xPos, yPos),
        size: Vector2(spikeDepth, clusterHeight),
      ));
      usedHeight += clusterHeight;
    }

    return spikes;
  }
}
