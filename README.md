# Metronome Pro

A professional-grade cross-platform metronome app with practice tracker and chromatic tuner. Inspired by Soundbrenner's "The Metronome" app.

## Features

- **Precision Metronome** — Low-latency audio engine with sample-accurate timing (SoLoud)
- **Circular BPM Dial** — Intuitive rotary control for tempo adjustment
- **Time Signatures** — Full support (2/4, 3/4, 4/4, 5/8, 7/8, and custom)
- **Subdivisions** — Quarter, eighth, triplet, sixteenth, quintuplet, sextuplet
- **Tap Tempo** — Tap to detect BPM with rolling average
- **Accent Patterns** — Customizable per-beat accent control
- **Tempo Trainer** — Gradually increase BPM over configurable bar intervals
- **Practice Tracker** — Track daily practice, streaks, and the 10,000-hour challenge
- **Setlist Mode** — Save songs with tempo/time-signature presets for instant recall
- **Chromatic Tuner** — Pitch detection with cents display and reference pitch adjustment
- **Multiple Sounds** — 10+ metronome click sounds

## Supported Platforms

| Platform | Status |
|----------|--------|
| iOS | ✅ Ready |
| Android | ✅ Ready |
| macOS | ✅ Ready |
| Windows | ✅ Ready |
| Linux | ✅ Ready |

## Tech Stack

- **Flutter 3.16+** — Cross-platform UI framework
- **flutter_soloud** — Low-latency audio engine (based on SoLoud C++ library)
- **Provider** — State management
- **sqflite** — Local database for practice history
- **CoreBluetooth / flutter_blue_plus** — BLE wearable support

## Getting Started

### Prerequisites

1. Install [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.16 or later)
2. Install platform tools:
   - **iOS/macOS:** Xcode 15+
   - **Android:** Android Studio with SDK 21+
   - **Windows:** Visual Studio 2022 with C++ workload
   - **Linux:** clang, cmake, ninja-build, pkg-config, libgtk-3-dev

### Setup

```bash
# Clone and enter the project
cd metronome_app

# Generate click sound assets
dart run tool/generate_click_sounds.dart

# Install dependencies
flutter pub get

# Run on your platform
flutter run                  # default connected device
flutter run -d windows       # Windows desktop
flutter run -d macos         # macOS desktop
flutter run -d linux         # Linux desktop
flutter run -d chrome        # Web (experimental)
```

### Building for Release

```bash
# iOS
flutter build ios --release

# Android
flutter build apk --release
flutter build appbundle --release

# macOS
flutter build macos --release

# Windows
flutter build windows --release

# Linux
flutter build linux --release
```

## Project Structure

```
lib/
├── main.dart                          # App entry point
├── core/
│   ├── audio/
│   │   ├── metronome_engine.dart      # Core metronome timing engine
│   │   ├── tuner_engine.dart          # Pitch detection engine
│   │   └── tap_tempo.dart             # Tap tempo calculator
│   ├── data/
│   │   ├── database_helper.dart       # SQLite database
│   │   ├── practice_tracker.dart      # Practice session tracking
│   │   └── setlist_manager.dart       # Setlist CRUD
│   └── models/
│       ├── time_signature.dart        # Time signature model
│       ├── subdivision.dart           # Subdivision types
│       ├── song.dart                  # Song & Setlist models
│       └── practice_session.dart      # Practice session model
├── features/
│   ├── home/
│   │   └── home_screen.dart           # Tab navigation shell
│   ├── metronome/
│   │   ├── metronome_screen.dart      # Main metronome UI
│   │   ├── metronome_view_model.dart  # UI state management
│   │   └── widgets/
│   │       ├── bpm_dial.dart          # Circular BPM control
│   │       ├── beat_indicator.dart    # Beat dot visualization
│   │       ├── subdivision_picker.dart
│   │       ├── time_signature_picker.dart
│   │       └── tempo_trainer_panel.dart
│   ├── tuner/
│   │   ├── tuner_screen.dart          # Tuner UI
│   │   └── tuner_view_model.dart
│   ├── practice/
│   │   ├── practice_screen.dart       # Practice stats UI
│   │   └── practice_view_model.dart
│   ├── setlist/
│   │   └── setlist_screen.dart        # Setlist management UI
│   └── settings/
│       └── settings_screen.dart       # App settings
└── shared/
    └── theme/
        └── app_theme.dart             # Dark/light theme definitions
```

## Audio Architecture

The metronome uses a tight scheduling loop (2ms timer polling) combined with a precise `Stopwatch` to achieve sub-millisecond timing accuracy:

1. A `Stopwatch` tracks real elapsed time from start
2. Every 2ms, the scheduler checks if any clicks should play within a 20ms look-ahead window
3. Clicks are triggered via SoLoud's low-latency playback
4. The beat position advances based on BPM and subdivision math

This approach avoids the drift that `Timer`-based metronomes suffer from.

## License

MIT License

## Credits

Inspired by [The Metronome by Soundbrenner](https://apps.apple.com/us/app/the-metronome-by-soundbrenner/id1048954353).
