import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';

/// Chromatic tuner engine using pitch detection.
///
/// Detects the fundamental frequency of audio input and maps it
/// to the nearest musical note, reporting how many cents sharp or flat.
class TunerEngine extends ChangeNotifier {
  // State
  bool _isListening = false;
  String _detectedNote = '-';
  int _detectedOctave = 4;
  double _detectedFrequency = 0;
  double _centsOff = 0; // -50 to +50
  double _referenceA4 = 440.0;
  bool _isInTune = false;

  // Getters
  bool get isListening => _isListening;
  String get detectedNote => _detectedNote;
  int get detectedOctave => _detectedOctave;
  double get detectedFrequency => _detectedFrequency;
  double get centsOff => _centsOff;
  double get referenceA4 => _referenceA4;
  bool get isInTune => _isInTune;
  String get fullNoteName => '$_detectedNote$_detectedOctave';

  // Note names
  static const List<String> _noteNames = [
    'C', 'C#', 'D', 'D#', 'E', 'F',
    'F#', 'G', 'G#', 'A', 'A#', 'B',
  ];

  // Tuning profiles
  static const Map<String, double> tuningProfiles = {
    'Concert (A=440)': 440.0,
    'Baroque (A=415)': 415.0,
    'Classical (A=432)': 432.0,
    'Verdi (A=435)': 435.0,
    'Boston Symphony (A=442)': 442.0,
    'Berlin Philharmonic (A=443)': 443.0,
  };

  set referenceA4(double value) {
    _referenceA4 = value.clamp(400.0, 480.0);
    notifyListeners();
  }

  /// Start listening for audio input
  Future<void> start() async {
    if (_isListening) return;

    _isListening = true;
    notifyListeners();

    // Note: In production, this would use platform-specific audio input
    // via a plugin like `record` or `flutter_audio_capture`.
    // The pitch detection algorithm (YIN or autocorrelation) runs on
    // the incoming audio buffer.
    //
    // For cross-platform support:
    // - iOS/macOS: AVAudioEngine with input tap
    // - Android: AudioRecord with native pitch detection
    // - Windows/Linux: miniaudio capture
    //
    // The flutter_soloud plugin provides capture capabilities.
    // Below is the processing pipeline that would run on each audio frame.
    _startCapture();
  }

  /// Stop listening
  void stop() {
    _isListening = false;
    _detectedNote = '-';
    _detectedFrequency = 0;
    _centsOff = 0;
    notifyListeners();
  }

  void _startCapture() {
    // Placeholder for audio capture initialization.
    // In production, hook into platform audio input and call
    // _processFrequency() with detected pitch.
    //
    // Example integration with flutter_soloud capture:
    // SoLoud.instance.startCapture();
    // Timer.periodic(Duration(milliseconds: 50), (_) {
    //   final fft = SoLoud.instance.getCaptureFFT();
    //   final frequency = _detectPitchFromFFT(fft);
    //   _processFrequency(frequency);
    // });
  }

  /// Process a detected frequency and update note/cents
  void processFrequency(double frequency) {
    if (frequency <= 0 || frequency > 20000) {
      _detectedNote = '-';
      _centsOff = 0;
      _isInTune = false;
      notifyListeners();
      return;
    }

    _detectedFrequency = frequency;

    // Calculate semitones from A4
    final semitones = 12 * log(frequency / _referenceA4) / log(2);
    final roundedSemitones = semitones.round();

    // Note index (A = 9 in our note array starting from C)
    final noteIndex = ((roundedSemitones % 12) + 9 + 12) % 12;
    _detectedNote = _noteNames[noteIndex];

    // Octave
    _detectedOctave = 4 + ((roundedSemitones + 9) / 12).floor();

    // Cents deviation
    _centsOff = (semitones - roundedSemitones) * 100;

    // Consider "in tune" if within 5 cents
    _isInTune = _centsOff.abs() < 5.0;

    notifyListeners();
  }

  /// Get the expected frequency for a given note
  static double noteToFrequency(String note, int octave,
      {double a4 = 440.0}) {
    final noteIndex = _noteNames.indexOf(note);
    if (noteIndex == -1) return 0;

    // Semitones from A4
    final semitones = (noteIndex - 9) + (octave - 4) * 12;
    return a4 * pow(2, semitones / 12);
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }
}
