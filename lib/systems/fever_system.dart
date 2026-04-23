import 'dart:collection';

class FeverSystem {
  final _wallHitTimes = Queue<double>();
  static const int _requiredHits = 5;
  static const double _timeWindow = 10.0; // seconds
  static const double _feverDuration = 5.0; // seconds

  bool _isFever = false;
  double _feverTimer = 0;

  bool get isFever => _isFever;
  double get feverProgress => _isFever ? (_feverTimer / _feverDuration).clamp(0, 1) : 0;

  void onWallHit(double gameTime) {
    _wallHitTimes.addLast(gameTime);

    // Keep only recent hits
    while (_wallHitTimes.length > _requiredHits) {
      _wallHitTimes.removeFirst();
    }

    // Check for fever activation
    if (!_isFever && _wallHitTimes.length >= _requiredHits) {
      final span = _wallHitTimes.last - _wallHitTimes.first;
      if (span <= _timeWindow) {
        _activateFever();
      }
    }
  }

  void _activateFever() {
    _isFever = true;
    _feverTimer = _feverDuration;
    _wallHitTimes.clear();
  }

  void update(double dt) {
    if (_isFever) {
      _feverTimer -= dt;
      if (_feverTimer <= 0) {
        _isFever = false;
        _feverTimer = 0;
      }
    }
  }

  void reset() {
    _wallHitTimes.clear();
    _isFever = false;
    _feverTimer = 0;
  }

  /// Score multiplier
  int get scoreMultiplier => _isFever ? 2 : 1;

  /// Speed multiplier
  double get speedMultiplier => _isFever ? 1.3 : 1.0;
}
