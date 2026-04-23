import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../game_engine.dart';

class GameBackground extends Component with HasGameReference<AirDodgeGame> {
  double _feverPulse = 0;
  double _gridOffset = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _gridOffset = (_gridOffset + dt * 20) % 40;

    if (game.isFeverMode) {
      _feverPulse += dt * 4;
    } else {
      _feverPulse = 0;
    }
  }

  @override
  void render(Canvas canvas) {
    final palette = game.currentPalette;
    final size = game.size;

    // Background gradient
    Color bgColor;
    if (game.isFeverMode) {
      final t = (sin(_feverPulse) + 1) / 2;
      final colors = palette.feverColors;
      final idx = (_feverPulse * 0.5).floor() % colors.length;
      final nextIdx = (idx + 1) % colors.length;
      bgColor = Color.lerp(colors[idx], colors[nextIdx], t)!.withValues(alpha: 0.15);
    } else {
      bgColor = palette.background;
    }

    final rect = Rect.fromLTWH(0, 0, size.x, size.y);
    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [bgColor, palette.backgroundAlt],
    );
    canvas.drawRect(rect, Paint()..shader = gradient.createShader(rect));

    // Subtle grid lines for depth
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.03)
      ..strokeWidth = 0.5;

    // Horizontal grid
    for (double y = _gridOffset; y < size.y; y += 40) {
      canvas.drawLine(Offset(0, y), Offset(size.x, y), gridPaint);
    }

    // Vertical grid
    for (double x = 0; x < size.x; x += 40) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.y), gridPaint);
    }

    // Wall indicators (glowing edges)
    final wallGlow = Paint()
      ..shader = LinearGradient(
        colors: [
          palette.accent.withValues(alpha: game.isFeverMode ? 0.4 : 0.1),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, 8, size.y));
    canvas.drawRect(Rect.fromLTWH(0, 0, 8, size.y), wallGlow);

    final rightWallGlow = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          palette.accent.withValues(alpha: game.isFeverMode ? 0.4 : 0.1),
        ],
      ).createShader(Rect.fromLTWH(size.x - 8, 0, 8, size.y));
    canvas.drawRect(Rect.fromLTWH(size.x - 8, 0, 8, size.y), rightWallGlow);

    // Fever mode border pulse
    if (game.isFeverMode) {
      final pulseAlpha = (sin(_feverPulse * 3) + 1) / 2 * 0.3;
      final feverBorder = Paint()
        ..color = palette.feverColors[0].withValues(alpha: pulseAlpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawRect(rect.deflate(2), feverBorder);
    }
  }
}
