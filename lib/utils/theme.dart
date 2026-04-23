import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // --- Color Palettes ---
  static const Map<String, GamePalette> palettes = {
    'palette_classic': GamePalette(
      name: 'Classic Arcade',
      background: Color(0xFF000000),
      backgroundAlt: Color(0xFF001100),
      player: Color(0xFF00FF00),
      playerAlt: Color(0xFF00CC00),
      accent: Color(0xFF00FFFF),
      spike: Color(0xFFFF00FF),
      shard: Color(0xFFFFFF00),
      text: Color(0xFFFFFFFF),
      feverColors: [Color(0xFFFF0000), Color(0xFFFFFF00), Color(0xFF00FFFF)],
      cost: 0,
    ),
    'palette_gameboy': GamePalette(
      name: 'Game Boy',
      background: Color(0xFF0F380F),
      backgroundAlt: Color(0xFF306230),
      player: Color(0xFF8BAC0F),
      playerAlt: Color(0xFF9BBC0F),
      accent: Color(0xFF8BAC0F),
      spike: Color(0xFF306230),
      shard: Color(0xFF9BBC0F),
      text: Color(0xFF8BAC0F),
      feverColors: [Color(0xFF8BAC0F), Color(0xFF306230), Color(0xFF0F380F)],
      cost: 50,
    ),
    'palette_neon_retro': GamePalette(
      name: 'Neon Retro',
      background: Color(0xFF1A0033),
      backgroundAlt: Color(0xFF2D1B4E),
      player: Color(0xFF00FF00),
      playerAlt: Color(0xFF00CC00),
      accent: Color(0xFFFF00FF),
      spike: Color(0xFFFF6600),
      shard: Color(0xFFFFFF00),
      text: Color(0xFFFFFFFF),
      feverColors: [Color(0xFFFF00FF), Color(0xFF00FFFF), Color(0xFFFFFF00)],
      cost: 100,
    ),
  };

  static GamePalette getPalette(String id) => palettes[id] ?? palettes['palette_classic']!;

  // --- Trail Configs ---
  static const Map<String, TrailConfig> trails = {
    'trail_default': TrailConfig(name: 'Standard', particleCount: 3, fadeSpeed: 2.0, cost: 0),
    'trail_comet': TrailConfig(name: 'Comet', particleCount: 8, fadeSpeed: 1.5, cost: 30),
    'trail_stardust': TrailConfig(name: 'Stardust', particleCount: 12, fadeSpeed: 1.0, cost: 75),
    'trail_blaze': TrailConfig(name: 'Blaze', particleCount: 15, fadeSpeed: 0.8, cost: 120),
  };

  static TrailConfig getTrail(String id) => trails[id] ?? trails['trail_default']!;

  // --- Pixel Font Text Style ---
  static TextStyle pixelFont({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color color = Colors.white,
    double? letterSpacing,
    double? height,
  }) {
    return GoogleFonts.pressStart2p(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  // --- Legacy Orbitron Text Style (for fallback) ---
  static TextStyle orbitron({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color color = Colors.white,
    double? letterSpacing,
    double? height,
  }) {
    return GoogleFonts.orbitron(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  // --- Theme Data ---
  static ThemeData get themeData => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF000000),
        textTheme: GoogleFonts.pressStart2pTextTheme(const TextTheme(
          displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: Colors.white),
          displayMedium: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white),
          headlineMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
          bodyLarge: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: Colors.white70),
          bodyMedium: TextStyle(fontSize: 10, fontWeight: FontWeight.w400, color: Colors.white60),
          labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
        )),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF00FF00).withValues(alpha: 0.2),
            foregroundColor: const Color(0xFF00FF00),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      );
}

class GamePalette {
  final String name;
  final Color background;
  final Color backgroundAlt;
  final Color player;
  final Color playerAlt;
  final Color accent;
  final Color spike;
  final Color shard;
  final Color text;
  final List<Color> feverColors;
  final int cost;

  const GamePalette({
    required this.name,
    required this.background,
    required this.backgroundAlt,
    required this.player,
    required this.playerAlt,
    required this.accent,
    required this.spike,
    required this.shard,
    required this.text,
    required this.feverColors,
    required this.cost,
  });
}

class TrailConfig {
  final String name;
  final int particleCount;
  final double fadeSpeed;
  final int cost;

  const TrailConfig({
    required this.name,
    required this.particleCount,
    required this.fadeSpeed,
    required this.cost,
  });
}
