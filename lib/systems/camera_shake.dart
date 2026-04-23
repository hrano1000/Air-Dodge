import 'dart:math';
import 'package:flame/components.dart';

class CameraShake {
  double _intensity = 0;
  double _duration = 0;
  double _timer = 0;
  final Random _random = Random();
  Vector2 _offset = Vector2.zero();

  Vector2 get offset => _offset;

  void shake({double intensity = 5.0, double duration = 0.3}) {
    _intensity = intensity;
    _duration = duration;
    _timer = 0;
  }

  void lightShake() => shake(intensity: 3.0, duration: 0.15);
  void heavyShake() => shake(intensity: 10.0, duration: 0.4);

  void update(double dt) {
    if (_timer >= _duration) {
      _offset = Vector2.zero();
      return;
    }

    _timer += dt;
    final progress = (_timer / _duration).clamp(0.0, 1.0);
    final decayedIntensity = _intensity * (1.0 - progress);

    _offset = Vector2(
      (_random.nextDouble() * 2 - 1) * decayedIntensity,
      (_random.nextDouble() * 2 - 1) * decayedIntensity,
    );
  }

  void reset() {
    _intensity = 0;
    _duration = 0;
    _timer = 0;
    _offset = Vector2.zero();
  }
}
