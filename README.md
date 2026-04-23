# Prism Shift: Air Dodge

A minimalist arcade game built with Flutter and Flame. Dodge spikes, collect shards, and survive as long as you can in this fast-paced reflex challenge.

## Features

- **One-touch gameplay** - Simple tap controls with fluid physics
- **Fever mode** - Build combos to trigger invincible fever states
- **Ghost system** - Race against your previous runs
- **Shop & customization** - Unlock trails and color palettes
- **Haptic feedback & audio** - Immersive sound effects and vibration
- **Google AdMob integration** - Banner, interstitial, and rewarded ads
- **CRT scanline overlay** - Retro aesthetic

## Tech Stack

- **Flutter** - UI framework
- **Flame** - Game engine for Dart
- **Shared Preferences** - Local storage
- **Google Mobile Ads** - Monetization

## Getting Started

### Prerequisites

- Flutter SDK ^3.10.8
- Android Studio / Xcode for emulators

### Run

```bash
flutter pub get
flutter run
```

### Build

```bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# iOS
flutter build ios --release
```

## Project Structure

```
lib/
├── components/     # Player, spikes, shards, background
├── overlays/       # UI screens (menu, HUD, shop, settings)
├── systems/        # Fever, ghost replay, camera shake
├── utils/          # Audio, storage, ads, theme
├── game_engine.dart
└── main.dart
```
