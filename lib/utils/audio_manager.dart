import 'dart:math';
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'storage_manager.dart';

/// Procedurally generated sound effects — no asset files needed.
/// All sounds are synthesized from raw PCM data at runtime.
class AudioManager {
  static final AudioManager _instance = AudioManager._internal();
  factory AudioManager() => _instance;
  AudioManager._internal();

  bool get enabled => StorageManager.soundEnabled;

  final AudioPlayer _sfxPlayer = AudioPlayer();
  final AudioPlayer _musicPlayer = AudioPlayer();
  final Map<String, Uint8List> _cache = {};

  static const int _sampleRate = 22050;

  Future<void> init() async {
    await _sfxPlayer.setVolume(0.6);
    await _musicPlayer.setVolume(0.2);
    await _musicPlayer.setReleaseMode(ReleaseMode.loop);

    // Pre-generate all sound effects
    _cache['wall_bounce'] = _genWallBounce();
    _cache['jump'] = _genJump();
    _cache['shard_collect'] = _genShardCollect();
    _cache['death'] = _genDeath();
    _cache['fever_start'] = _genFeverStart();
    _cache['fever_end'] = _genFeverEnd();
    _cache['shape_shift'] = _genShapeShift();
    _cache['menu_tap'] = _genMenuTap();
    _cache['purchase'] = _genPurchase();
    _cache['equip'] = _genEquip();
  }

  void play(String name) {
    if (!enabled) return;
    final data = _cache[name];
    if (data == null) return;
    _sfxPlayer.play(BytesSource(data, mimeType: 'audio/wav'));
  }

  // --- Wall Bounce: Short punchy "thwack" with bass ---
  Uint8List _genWallBounce() {
    const duration = 0.08;
    final samples = (duration * _sampleRate).toInt();
    final buf = Float64List(samples);

    for (int i = 0; i < samples; i++) {
      final t = i / _sampleRate;
      final env = (1.0 - t / duration);
      // Low frequency impact + noise crack
      buf[i] = env * env * (
        0.7 * sin(2 * pi * 120 * t * (1 - t * 3)) +
        0.3 * sin(2 * pi * 250 * t)
      );
    }
    return _toWav(buf);
  }

  // --- Jump: Short upward sweep "bwip" ---
  Uint8List _genJump() {
    const duration = 0.1;
    final samples = (duration * _sampleRate).toInt();
    final buf = Float64List(samples);

    for (int i = 0; i < samples; i++) {
      final t = i / _sampleRate;
      final env = 1.0 - t / duration;
      // Frequency sweeps from 300Hz to 900Hz
      final freq = 300 + 600 * (t / duration);
      buf[i] = env * env * 0.5 * sin(2 * pi * freq * t);
    }
    return _toWav(buf);
  }

  // --- Shard Collect: Bright chime "ding" with harmonics ---
  Uint8List _genShardCollect() {
    const duration = 0.25;
    final samples = (duration * _sampleRate).toInt();
    final buf = Float64List(samples);

    for (int i = 0; i < samples; i++) {
      final t = i / _sampleRate;
      final env = exp(-t * 12);
      // Major chord sparkle
      buf[i] = env * 0.35 * (
        sin(2 * pi * 880 * t) +
        0.6 * sin(2 * pi * 1108.7 * t) + // C#5
        0.4 * sin(2 * pi * 1318.5 * t) + // E5  
        0.3 * sin(2 * pi * 1760 * t)      // A5 octave
      );
    }
    return _toWav(buf);
  }

  // --- Death: Heavy distorted drop + crunch ---
  Uint8List _genDeath() {
    const duration = 0.4;
    final samples = (duration * _sampleRate).toInt();
    final buf = Float64List(samples);
    final rng = Random(42);

    for (int i = 0; i < samples; i++) {
      final t = i / _sampleRate;
      final env = exp(-t * 5);
      // Descending freq with distortion
      final freq = 400 * exp(-t * 8);
      final raw = sin(2 * pi * freq * t) + 0.3 * (rng.nextDouble() * 2 - 1);
      // Soft clip distortion
      buf[i] = env * 0.6 * (raw / (1 + raw.abs()));
    }
    return _toWav(buf);
  }

  // --- Fever Start: Ascending arpeggio power chord ---
  Uint8List _genFeverStart() {
    const duration = 0.5;
    final samples = (duration * _sampleRate).toInt();
    final buf = Float64List(samples);
    final notes = [523.25, 659.25, 783.99, 1046.5]; // C5, E5, G5, C6

    for (int i = 0; i < samples; i++) {
      final t = i / _sampleRate;
      double val = 0;
      for (int n = 0; n < notes.length; n++) {
        final noteStart = n * 0.1;
        if (t >= noteStart) {
          final nt = t - noteStart;
          final env = exp(-nt * 6);
          val += env * 0.25 * sin(2 * pi * notes[n] * nt);
        }
      }
      buf[i] = val;
    }
    return _toWav(buf);
  }

  // --- Fever End: Descending "power down" sweep ---
  Uint8List _genFeverEnd() {
    const duration = 0.3;
    final samples = (duration * _sampleRate).toInt();
    final buf = Float64List(samples);

    for (int i = 0; i < samples; i++) {
      final t = i / _sampleRate;
      final env = 1.0 - t / duration;
      final freq = 800 * (1 - t / duration) + 100;
      buf[i] = env * env * 0.4 * sin(2 * pi * freq * t);
    }
    return _toWav(buf);
  }

  // --- Shape Shift: "Morphing" wobble ---
  Uint8List _genShapeShift() {
    const duration = 0.2;
    final samples = (duration * _sampleRate).toInt();
    final buf = Float64List(samples);

    for (int i = 0; i < samples; i++) {
      final t = i / _sampleRate;
      final env = exp(-t * 8);
      // FM synthesis wobble
      final mod = sin(2 * pi * 30 * t) * 200;
      buf[i] = env * 0.4 * sin(2 * pi * (600 + mod) * t);
    }
    return _toWav(buf);
  }

  // --- Menu Tap: Soft click ---
  Uint8List _genMenuTap() {
    const duration = 0.04;
    final samples = (duration * _sampleRate).toInt();
    final buf = Float64List(samples);

    for (int i = 0; i < samples; i++) {
      final t = i / _sampleRate;
      final env = 1.0 - t / duration;
      buf[i] = env * env * 0.3 * sin(2 * pi * 1200 * t);
    }
    return _toWav(buf);
  }

  // --- Purchase: Cash register "ka-ching" ---
  Uint8List _genPurchase() {
    const duration = 0.35;
    final samples = (duration * _sampleRate).toInt();
    final buf = Float64List(samples);

    for (int i = 0; i < samples; i++) {
      final t = i / _sampleRate;
      double val = 0;
      // Two-tone bell
      if (t < 0.15) {
        final env = exp(-t * 15);
        val = env * 0.4 * sin(2 * pi * 1500 * t);
      }
      if (t > 0.1) {
        final t2 = t - 0.1;
        final env = exp(-t2 * 10);
        val += env * 0.5 * (
          sin(2 * pi * 2000 * t2) +
          0.5 * sin(2 * pi * 2500 * t2)
        );
      }
      buf[i] = val;
    }
    return _toWav(buf);
  }

  // --- Equip: Short "lock in" confirmation ---
  Uint8List _genEquip() {
    const duration = 0.15;
    final samples = (duration * _sampleRate).toInt();
    final buf = Float64List(samples);

    for (int i = 0; i < samples; i++) {
      final t = i / _sampleRate;
      final env = exp(-t * 12);
      buf[i] = env * 0.4 * (
        sin(2 * pi * 800 * t) +
        0.5 * sin(2 * pi * 1200 * t)
      );
    }
    return _toWav(buf);
  }

  /// Convert Float64 buffer to WAV bytes (16-bit PCM mono)
  Uint8List _toWav(Float64List samples) {
    final numSamples = samples.length;
    final dataSize = numSamples * 2;
    final fileSize = 44 + dataSize;
    final wav = ByteData(fileSize);

    // RIFF header
    wav.setUint8(0, 0x52); // R
    wav.setUint8(1, 0x49); // I
    wav.setUint8(2, 0x46); // F
    wav.setUint8(3, 0x46); // F
    wav.setUint32(4, fileSize - 8, Endian.little);
    wav.setUint8(8, 0x57);  // W
    wav.setUint8(9, 0x41);  // A
    wav.setUint8(10, 0x56); // V
    wav.setUint8(11, 0x45); // E

    // fmt chunk
    wav.setUint8(12, 0x66); // f
    wav.setUint8(13, 0x6D); // m
    wav.setUint8(14, 0x74); // t
    wav.setUint8(15, 0x20); // space
    wav.setUint32(16, 16, Endian.little);     // chunk size
    wav.setUint16(20, 1, Endian.little);      // PCM
    wav.setUint16(22, 1, Endian.little);      // mono
    wav.setUint32(24, _sampleRate, Endian.little);
    wav.setUint32(28, _sampleRate * 2, Endian.little); // byte rate
    wav.setUint16(32, 2, Endian.little);      // block align
    wav.setUint16(34, 16, Endian.little);     // bits per sample

    // data chunk
    wav.setUint8(36, 0x64); // d
    wav.setUint8(37, 0x61); // a
    wav.setUint8(38, 0x74); // t
    wav.setUint8(39, 0x61); // a
    wav.setUint32(40, dataSize, Endian.little);

    // samples
    for (int i = 0; i < numSamples; i++) {
      final clamped = samples[i].clamp(-1.0, 1.0);
      final int16 = (clamped * 32767).toInt().clamp(-32768, 32767);
      wav.setInt16(44 + i * 2, int16, Endian.little);
    }

    return wav.buffer.asUint8List();
  }

  void dispose() {
    _sfxPlayer.dispose();
    _musicPlayer.dispose();
  }
}
