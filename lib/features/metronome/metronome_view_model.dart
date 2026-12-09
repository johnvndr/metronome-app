import 'package:flutter/foundation.dart';
import '../../core/audio/tap_tempo.dart';

/// ViewModel coordinating metronome UI state with the audio engine.
class MetronomeViewModel extends ChangeNotifier {
  final TapTempo _tapTempo = TapTempo();

  // UI state
  bool _showSubdivisionPicker = false;
  bool _showTimeSignaturePicker = false;
  bool _showTempoTrainer = false;
  bool _showSoundPicker = false;

  // Available sounds
  static const List<MetronomeSound> availableSounds = [
    MetronomeSound(id: 'click_digital', name: 'Digital Click'),
    MetronomeSound(id: 'click_wood', name: 'Wood Block'),
    MetronomeSound(id: 'click_rimshot', name: 'Rim Shot'),
    MetronomeSound(id: 'click_cowbell', name: 'Cowbell'),
    MetronomeSound(id: 'click_hihat', name: 'Hi-Hat'),
    MetronomeSound(id: 'click_clap', name: 'Hand Clap'),
    MetronomeSound(id: 'click_beep_high', name: 'Beep (High)'),
    MetronomeSound(id: 'click_beep_low', name: 'Beep (Low)'),
    MetronomeSound(id: 'click_stick', name: 'Drum Stick'),
    MetronomeSound(id: 'click_shaker', name: 'Shaker'),
  ];

  // Getters
  bool get showSubdivisionPicker => _showSubdivisionPicker;
  bool get showTimeSignaturePicker => _showTimeSignaturePicker;
  bool get showTempoTrainer => _showTempoTrainer;
  bool get showSoundPicker => _showSoundPicker;

  /// Handle a tap tempo input, returns calculated BPM or null
  double? handleTap() {
    return _tapTempo.tap();
  }

  void resetTapTempo() {
    _tapTempo.reset();
  }

  void toggleSubdivisionPicker() {
    _showSubdivisionPicker = !_showSubdivisionPicker;
    notifyListeners();
  }

  void toggleTimeSignaturePicker() {
    _showTimeSignaturePicker = !_showTimeSignaturePicker;
    notifyListeners();
  }

  void toggleTempoTrainer() {
    _showTempoTrainer = !_showTempoTrainer;
    notifyListeners();
  }

  void toggleSoundPicker() {
    _showSoundPicker = !_showSoundPicker;
    notifyListeners();
  }

  void closeAllPickers() {
    _showSubdivisionPicker = false;
    _showTimeSignaturePicker = false;
    _showTempoTrainer = false;
    _showSoundPicker = false;
    notifyListeners();
  }
}

class MetronomeSound {
  final String id;
  final String name;

  const MetronomeSound({required this.id, required this.name});
}
