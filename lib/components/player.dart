import 'dart:math';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/particles.dart';
import 'package:flutter/material.dart' hide Image;
import '../game_engine.dart';
import '../utils/theme.dart';

class Player extends PositionComponent with CollisionCallbacks, HasGameReference<AirDodgeGame> {
  // --- Physics ---
  Vector2 velocity = Vector2.zero();
  static const double gravity = 980.0;
  static const double horizontalSpeed = 200.0;
  // Thrust force (upward acceleration)
  static const double thrustForce = 1800.0;
  // Initial jump impulse for tap behavior
  static const double jumpImpulse = -420.0;
  
  bool isThrusting = false;

  // --- Shape ---
  int _currentSides = 3;
  int _targetSides = 3;
  double _morphProgress = 1.0;
  static const double _morphDuration = 0.3;

  // --- Trail ---
  double _trailTimer = 0;

  // --- State ---
  bool isDead = false;

  int get currentSides => _currentSides;

  Player() : super(size: Vector2.all(32), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    velocity = Vector2(horizontalSpeed, 0);
    add(CircleHitbox());
  }

  void reset(Vector2 startPos) {
    position = startPos.clone();
    velocity = Vector2(horizontalSpeed, 0);
    _currentSides = 3;
    _targetSides = 3;
    _morphProgress = 1.0;
    isDead = false;
    isThrusting = false;
    velocity.y = 0;
  }

  void startThrust() {
    isThrusting = true;
  }

  void stopThrust() {
    isThrusting = false;
  }

  void jump() {
    if (!isDead) {
      velocity.y = jumpImpulse;
    }
  }

  void shiftShape(int newSides) {
    if (newSides != _targetSides) {
      _targetSides = newSides;
      _morphProgress = 0.0;
    }
  }

  void boostSpeed(double multiplier) {
    final dir = velocity.x.sign;
    velocity.x = dir * horizontalSpeed * multiplier;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (isDead) return;

    // Apply gravity
    velocity.y += gravity * dt;
    
    // Apply thrust
    if (isThrusting) {
      velocity.y -= thrustForce * dt;
    }

    position += velocity * dt;

    // Clamp vertical position (Ceiling only)
    if (position.y < 16) {
      position.y = 16;
      velocity.y = 0;
    }
    
    // Floor clamping removed for "Floor is Lava" mechanic
    // Death logic handled in GameEngine

    // Morph animation
    if (_morphProgress < 1.0) {
      _morphProgress += dt / _morphDuration;
      if (_morphProgress >= 1.0) {
        _morphProgress = 1.0;
        _currentSides = _targetSides;
      }
    }

    // Dust trail
    _trailTimer += dt;
    final trailConfig = AppTheme.getTrail(game.equippedTrail);
    if (_trailTimer > 0.03) {
      _trailTimer = 0;
      _emitDust(trailConfig);
    }
  }

  void _emitDust(TrailConfig trail) {
    final palette = game.currentPalette;
    final random = Random();

    game.world.add(
      ParticleSystemComponent(
        position: position.clone(),
        particle: Particle.generate(
          count: trail.particleCount,
          lifespan: 0.5,
          generator: (i) {
            final angle = random.nextDouble() * 2 * pi;
            final speed = 20 + random.nextDouble() * 30;
            final vel = Vector2(cos(angle) * speed, sin(angle) * speed);
            final size = 2.0 + random.nextDouble() * 3;
            return AcceleratedParticle(
              speed: vel,
              child: ComputedParticle(
                renderer: (canvas, particle) {
                  final paint = Paint()
                    ..color = palette.player.withValues(alpha: (1.0 - particle.progress) * 0.6)
                    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
                  canvas.drawCircle(Offset.zero, size * (1.0 - particle.progress * 0.5), paint);
                },
              ),
            );
          },
        ),
      ),
    );
  }

  void emitDeathExplosion() {
    final palette = game.currentPalette;
    final random = Random();

    game.world.add(
      ParticleSystemComponent(
        position: position.clone(),
        particle: Particle.generate(
          count: 30,
          lifespan: 0.8,
          generator: (i) {
            final angle = random.nextDouble() * 2 * pi;
            final speed = 80 + random.nextDouble() * 200;
            final vel = Vector2(cos(angle) * speed, sin(angle) * speed);
            final size = 3.0 + random.nextDouble() * 5;
            final color = i % 2 == 0 ? palette.player : palette.accent;
            return AcceleratedParticle(
              speed: vel,
              acceleration: Vector2(0, 200),
              child: ComputedParticle(
                renderer: (canvas, particle) {
                  final paint = Paint()
                    ..color = color.withValues(alpha: (1.0 - particle.progress))
                    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
                  // Draw polygon fragment
                  final path = _buildPolygonPath(3, size * (1.0 - particle.progress * 0.3), particle.progress * pi);
                  canvas.drawPath(path, paint);
                },
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (isDead) return;

    final palette = game.currentPalette;
    final halfSize = size.x / 2;

    // Determine interpolated sides
    final displaySides = _morphProgress < 1.0
        ? _currentSides + ((_targetSides - _currentSides) * Curves.easeInOut.transform(_morphProgress))
        : _currentSides.toDouble();

    // Draw glow
    final glowPaint = Paint()
      ..color = palette.player.withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    final glowPath = _buildPolygonPath(displaySides.round(), halfSize + 4, 0);
    canvas.drawPath(glowPath.shift(Offset(halfSize, halfSize)), glowPaint);

    // Draw main shape
    final mainPaint = Paint()
      ..color = palette.player
      ..style = PaintingStyle.fill;
    final mainPath = _buildPolygonPath(displaySides.round(), halfSize, 0);
    canvas.drawPath(mainPath.shift(Offset(halfSize, halfSize)), mainPaint);

    // Draw border
    final borderPaint = Paint()
      ..color = palette.playerAlt
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawPath(mainPath.shift(Offset(halfSize, halfSize)), borderPaint);
  }

  static Path _buildPolygonPath(int sides, double radius, double rotationOffset) {
    final path = Path();
    final clampedSides = sides.clamp(3, 8);
    for (int i = 0; i < clampedSides; i++) {
      final angle = (2 * pi * i / clampedSides) - pi / 2 + rotationOffset;
      final x = cos(angle) * radius;
      final y = sin(angle) * radius;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }
}
