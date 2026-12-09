import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_soloud/flutter_soloud.dart';

import '../models/time_signature.dart';
import '../models/subdivision.dart';

/// The sound type for each beat dot.
enum BeatSound {
  accent, // Strong click (beat 1 sound)
  normal, // Regular click (beats 2,3,4 sound)
  mute,   // No sound
}

/// High-precision metronome engine using SoLoud for low-latency audio.
///
/// Uses a tight scheduling loop to pre-schedule clicks ahead of time,
/// achieving sample-accurate timing that doesn't drift over time.
class MetronomeEngine extends ChangeNotifier {
  // Audio sources
  AudioSource? _accentSource;
  AudioSource? _normalSource;
  AudioSource? _subdivisionSource;

  // State
  double _bpm = 120.0;
  bool _isPlaying = false;
  int _currentBeat = 0;
  int _currentSubClick = 0;
  int _displayBeat = 0; // The beat the UI should highlight (last played)
  TimeSignature _timeSignature = const TimeSignature();
  SubdivisionType _subdivision = SubdivisionType.none;
  List<BeatSound> _beatSounds = [BeatSound.accent, BeatSound.normal, BeatSound.normal, BeatSound.normal];
  String _selectedSound = 'click_digital';

  // Tempo trainer
  bool _tempoTrainerEnabled = false;
  double _tempoTrainerStartBpm = 80;
  double _tempoTrainerEndBpm = 140;
  double _tempoTrainerIncrementBpm = 5;
  int _tempoTrainerBarsPerStep = 4;
  int _currentTrainerBar = 0;

  // Scheduling
  Timer? _scheduleTimer;
  final Stopwatch _stopwatch = Stopwatch();
  double _nextClickTime = 0; // in seconds from stopwatch start
  int _totalClickIndex = 0;

  // Getters
  double get bpm => _bpm;
  bool get isPlaying => _isPlaying;
  int get currentBeat => _displayBeat;
  int get currentSubClick => _currentSubClick;
  TimeSignature get timeSignature => _timeSignature;
  SubdivisionType get subdivision => _subdivision;
  List<BeatSound> get beatSounds => _beatSounds;
  /// Legacy getter for backward compatibility
  List<bool> get accentPattern => _beatSounds.map((s) => s == BeatSound.accent).toList();
  String get selectedSound => _selectedSound;
  bool get tempoTrainerEnabled => _tempoTrainerEnabled;
  double get tempoTrainerStartBpm => _tempoTrainerStartBpm;
  double get tempoTrainerEndBpm => _tempoTrainerEndBpm;
  double get tempoTrainerIncrementBpm => _tempoTrainerIncrementBpm;
  int get tempoTrainerBarsPerStep => _tempoTrainerBarsPerStep;

  // Callbacks
  VoidCallback? onBeat;
  VoidCallback? onBarComplete;

  MetronomeEngine() {
    _loadSounds();
  }

  Future<void> _loadSounds() async {
    try {
      final soloud = SoLoud.instance;
      if (!soloud.isInitialized) return;
      _accentSource = await soloud.loadAsset('assets/sounds/click_accent.wav');
      _normalSource = await soloud.loadAsset('assets/sounds/click_normal.wav');
      _subdivisionSource =
          await soloud.loadAsset('assets/sounds/click_sub.wav');
    } catch (e) {
      debugPrint('MetronomeEngine: Failed to load sounds: $e');
    }
  }

  // Setters
  set bpm(double value) {
    _bpm = value.clamp(10.0, 400.0);
    notifyListeners();
  }

  set timeSignature(TimeSignature value) {
    _timeSignature = value;
    _updateAccentPattern();
    notifyListeners();
  }

  set subdivision(SubdivisionType value) {
    _subdivision = value;
    notifyListeners();
  }

  set selectedSound(String value) {
    _selectedSound = value;
    _loadSounds();
    notifyListeners();
  }

  void setAccent(int beatIndex, bool accented) {
    if (beatIndex >= 0 && beatIndex < _beatSounds.length) {
      _beatSounds[beatIndex] = accented ? BeatSound.accent : BeatSound.normal;
      notifyListeners();
    }
  }

  /// Cycle through beat sounds on tap: accent → normal → mute → accent
  void cycleBeatSound(int beatIndex) {
    if (beatIndex < 0 || beatIndex >= _beatSounds.length) return;

    switch (_beatSounds[beatIndex]) {
      case BeatSound.accent:
        _beatSounds[beatIndex] = BeatSound.normal;
        break;
      case BeatSound.normal:
        _beatSounds[beatIndex] = BeatSound.mute;
        break;
      case BeatSound.mute:
        _beatSounds[beatIndex] = BeatSound.accent;
        break;
    }
    notifyListeners();
  }

  void setTempoTrainer({
    bool? enabled,
    double? startBpm,
    double? endBpm,
    double? incrementBpm,
    int? barsPerStep,
  }) {
    _tempoTrainerEnabled = enabled ?? _tempoTrainerEnabled;
    _tempoTrainerStartBpm = startBpm ?? _tempoTrainerStartBpm;
    _tempoTrainerEndBpm = endBpm ?? _tempoTrainerEndBpm;
    _tempoTrainerIncrementBpm = incrementBpm ?? _tempoTrainerIncrementBpm;
    _tempoTrainerBarsPerStep = barsPerStep ?? _tempoTrainerBarsPerStep;

    if (_tempoTrainerEnabled && !_isPlaying) {
      _bpm = _tempoTrainerStartBpm;
    }
    notifyListeners();
  }

  void _updateAccentPattern() {
    _beatSounds = List.generate(
      _timeSignature.numerator,
      (i) => i == 0 ? BeatSound.accent : BeatSound.normal,
    );
  }

  /// Start the metronome
  void start() {
    if (_isPlaying) return;

    _isPlaying = true;
    _currentBeat = 0;
    _currentSubClick = 0;
    _displayBeat = 0;
    _totalClickIndex = 0;
    _currentTrainerBar = 0;

    if (_tempoTrainerEnabled) {
      _bpm = _tempoTrainerStartBpm;
    }

    _stopwatch.reset();
    _stopwatch.start();
    _nextClickTime = 0;

    _startScheduling();
    notifyListeners();
  }

  /// Stop the metronome
  void stop() {
    if (!_isPlaying) return;

    _isPlaying = false;
    _stopwatch.stop();
    _scheduleTimer?.cancel();
    _scheduleTimer = null;

    notifyListeners();
  }

  /// Toggle play/stop
  void toggle() {
    if (_isPlaying) {
      stop();
    } else {
      start();
    }
  }

  void _startScheduling() {
    // Use a high-frequency timer to poll the stopwatch.
    // The timing accuracy comes from the Stopwatch, not the timer interval.
    // We only play ONE click per timer callback to avoid bunching.
    _scheduleTimer = Timer.periodic(
      const Duration(milliseconds: 1),
      (_) => _scheduleLoop(),
    );
  }

  void _scheduleLoop() {
    if (!_isPlaying) return;

    final elapsedSeconds =
        _stopwatch.elapsedMicroseconds / 1000000.0;

    // Only fire if it's time for the next click (no look-ahead bunching)
    if (_nextClickTime <= elapsedSeconds) {
      _playClick();
      _advanceToNextClick();
      notifyListeners();
    }
  }

  void _playClick() {
    final soloud = SoLoud.instance;

    final isMainBeat = (_currentSubClick == 0);
    final beatIndex = _currentBeat;

    AudioSource? source;
    double volume = 0.6;

    if (isMainBeat) {
      // Get the beat sound type for this beat
      final beatSound = beatIndex < _beatSounds.length
          ? _beatSounds[beatIndex]
          : BeatSound.normal;

      switch (beatSound) {
        case BeatSound.accent:
          source = _normalSource;
          volume = 1.0;
          break;
        case BeatSound.normal:
          source = _normalSource;
          volume = 0.75;
          break;
        case BeatSound.mute:
          source = null; // No sound
          break;
      }
      // Update the display beat to match what's being played NOW
      _displayBeat = beatIndex;
    } else {
      // Subdivision clicks use the exact same source, just quieter
      source = _normalSource;
      volume = 0.75;
    }

    if (source != null) {
      try {
        soloud.play(source, volume: volume);
      } catch (e) {
        debugPrint('MetronomeEngine: Play error: $e');
      }
    }

    // Notify callback
    if (isMainBeat) {
      onBeat?.call();
    }
  }

  void _advanceToNextClick() {
    final clicksPerBeat = _subdivision.clicksPerBeat;
    final secondsPerBeat = 60.0 / _bpm;
    final secondsPerClick = secondsPerBeat / clicksPerBeat;

    _nextClickTime += secondsPerClick;
    _totalClickIndex++;
    _currentSubClick++;

    if (_currentSubClick >= clicksPerBeat) {
      _currentSubClick = 0;
      _currentBeat++;

      if (_currentBeat >= _timeSignature.numerator) {
        _currentBeat = 0;
        _onBarCompleted();
      }
    }
  }

  void _onBarCompleted() {
    onBarComplete?.call();

    if (_tempoTrainerEnabled) {
      _currentTrainerBar++;
      if (_currentTrainerBar >= _tempoTrainerBarsPerStep) {
        _currentTrainerBar = 0;
        _bpm = (_bpm + _tempoTrainerIncrementBpm)
            .clamp(_tempoTrainerStartBpm, _tempoTrainerEndBpm);
      }
    }
  }

  @override
  void dispose() {
    stop();
    final soloud = SoLoud.instance;
    if (_accentSource != null) soloud.disposeSource(_accentSource!);
    if (_normalSource != null) soloud.disposeSource(_normalSource!);
    if (_subdivisionSource != null) soloud.disposeSource(_subdivisionSource!);
    super.dispose();
  }
}
