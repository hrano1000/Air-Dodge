
import '../utils/storage_manager.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../game_engine.dart';

class GhostFrame {
  final double x;
  final double y;
  final int shape;
  final double time;

  GhostFrame({required this.x, required this.y, required this.shape, required this.time});

  Map<String, dynamic> toJson() => {'x': x, 'y': y, 's': shape, 't': time};

  factory GhostFrame.fromJson(Map<String, dynamic> json) => GhostFrame(
        x: (json['x'] as num).toDouble(),
        y: (json['y'] as num).toDouble(),
        shape: json['s'] as int,
        time: (json['t'] as num).toDouble(),
      );
}

class GhostRecorder {
  final List<GhostFrame> _frames = [];
  double _timer = 0;
  bool _recording = false;
  static const double _recordInterval = 0.1; // 10Hz

  void startRecording() {
    _frames.clear();
    _timer = 0;
    _recording = true;
  }

  void stopRecording() {
    _recording = false;
  }

  void update(double dt, double x, double y, int shape) {
    if (!_recording) return;
    _timer += dt;
    if (_timer >= _recordInterval) {
      _timer -= _recordInterval;
      _frames.add(GhostFrame(x: x, y: y, shape: shape, time: _frames.length * _recordInterval));
    }
  }

  List<GhostFrame> get frames => List.unmodifiable(_frames);

  Future<void> saveIfHighScore(int score) async {
    if (score > StorageManager.highScore) {
      final json = _frames.map((f) => f.toJson()).toList();
      await StorageManager.saveGhostFrames(json);
    }
  }
}

class GhostPlayer extends PositionComponent with HasGameReference<AirDodgeGame> {
  final List<GhostFrame> frames;
  double _elapsed = 0;
  int _frameIndex = 0;

  GhostPlayer({required this.frames}) : super(size: Vector2.all(32), anchor: Anchor.center);

  void reset() {
    _elapsed = 0;
    _frameIndex = 0;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (frames.isEmpty) return;

    _elapsed += dt;

    // Find the right frame
    while (_frameIndex < frames.length - 1 && frames[_frameIndex + 1].time <= _elapsed) {
      _frameIndex++;
    }

    if (_frameIndex >= frames.length) return;

    final frame = frames[_frameIndex];
    position = Vector2(frame.x, frame.y);
  }

  @override
  void render(Canvas canvas) {
    if (frames.isEmpty || _frameIndex >= frames.length) return;

    final frame = frames[_frameIndex];
    final sides = frame.shape.clamp(3, 8);
    final radius = size.x / 2;
    final center = Offset(radius, radius);

    final path = Path();
    for (int i = 0; i < sides; i++) {
      final angle = (2 * 3.14159 * i / sides) - 3.14159 / 2;
      final x = center.dx + radius * 0.8 * _cos(angle);
      final y = center.dy + radius * 0.8 * _sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.15)
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, paint);

    final borderPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawPath(path, borderPaint);
  }

  double _cos(double x) => x == 0 ? 1.0 : _cosImpl(x);
  double _sin(double x) => x == 0 ? 0.0 : _sinImpl(x);

  double _cosImpl(double angle) {
    // Use dart:math
    return angle.isNaN ? 0 : _mathCos(angle);
  }

  double _sinImpl(double angle) {
    return angle.isNaN ? 0 : _mathSin(angle);
  }

  double _mathCos(double a) {

    // Taylor approximation is slow; just use the real thing
    double result = 1.0;
    double term = 1.0;
    for (int n = 1; n <= 10; n++) {
      term *= -a * a / ((2 * n - 1) * (2 * n));
      result += term;
    }
    return result;
  }

  double _mathSin(double a) {
    double result = a;
    double term = a;
    for (int n = 1; n <= 10; n++) {
      term *= -a * a / ((2 * n) * (2 * n + 1));
      result += term;
    }
    return result;
  }

  static Future<GhostPlayer?> loadFromStorage() async {
    final json = StorageManager.getGhostFrames();
    if (json == null || json.isEmpty) return null;
    final frames = json.map((j) => GhostFrame.fromJson(j)).toList();
    return GhostPlayer(frames: frames);
  }
}
