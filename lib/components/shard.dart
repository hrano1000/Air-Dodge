import 'dart:math';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/particles.dart';
import 'package:flutter/material.dart';
import '../game_engine.dart';

class Shard extends PositionComponent with CollisionCallbacks, HasGameReference<AirDodgeGame> {
  double _rotationAngle = 0;
  double _bobOffset = 0;
  final double _bobSpeed;
  final Vector2 _basePosition;
  bool collected = false;

  Shard({required Vector2 position})
      : _basePosition = position.clone(),
        _bobSpeed = 2.0 + Random().nextDouble() * 2.0,
        super(position: position, size: Vector2.all(18), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    add(CircleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (collected) return;

    _rotationAngle += dt * 2.5;
    _bobOffset = sin(_rotationAngle * _bobSpeed) * 4;
    position.y = _basePosition.y + _bobOffset;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (collected) return;

    final palette = game.currentPalette;
    final center = Offset(size.x / 2, size.y / 2);
    final radius = size.x / 2;

    // Outer glow
    canvas.drawCircle(
      center,
      radius + 6,
      Paint()
        ..color = palette.shard.withValues(alpha: 0.15)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    // Inner glow
    canvas.drawCircle(
      center,
      radius + 2,
      Paint()
        ..color = palette.shard.withValues(alpha: 0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    // Diamond shape
    final path = Path();
    final r = radius;
    path.moveTo(center.dx, center.dy - r); // top
    path.lineTo(center.dx + r * 0.7, center.dy); // right
    path.lineTo(center.dx, center.dy + r); // bottom
    path.lineTo(center.dx - r * 0.7, center.dy); // left
    path.close();

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(_rotationAngle * 0.3);
    canvas.translate(-center.dx, -center.dy);

    canvas.drawPath(path, Paint()..color = palette.shard);
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    canvas.restore();
  }

  void collect() {
    collected = true;

    final palette = game.currentPalette;
    final random = Random();

    // Burst particles
    game.world.add(
      ParticleSystemComponent(
        position: position.clone(),
        particle: Particle.generate(
          count: 12,
          lifespan: 0.5,
          generator: (i) {
            final angle = (2 * pi * i / 12);
            final speed = 60 + random.nextDouble() * 80;
            final vel = Vector2(cos(angle) * speed, sin(angle) * speed);
            return AcceleratedParticle(
              speed: vel,
              child: ComputedParticle(
                renderer: (canvas, particle) {
                  canvas.drawCircle(
                    Offset.zero,
                    3.0 * (1.0 - particle.progress),
                    Paint()
                      ..color = palette.shard.withValues(alpha: 1.0 - particle.progress)
                      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
                  );
                },
              ),
            );
          },
        ),
      ),
    );

    removeFromParent();
  }

  /// Randomly spawn shards in the playfield
  static List<Shard> spawnForWall(double screenWidth, double screenHeight) {
    final random = Random();
    final shards = <Shard>[];

    // 20% chance to spawn a shard per wall bounce
    if (random.nextDouble() < 0.20) {
      final x = 60 + random.nextDouble() * (screenWidth - 120);
      final y = 60 + random.nextDouble() * (screenHeight - 120);
      shards.add(Shard(position: Vector2(x, y)));
    }

    return shards;
  }
}
