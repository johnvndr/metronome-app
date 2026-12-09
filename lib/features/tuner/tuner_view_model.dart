import 'package:flutter/foundation.dart';

class TunerViewModel extends ChangeNotifier {
  String _selectedTuningProfile = 'Concert (A=440)';
  bool _showTuningProfiles = false;

  String get selectedTuningProfile => _selectedTuningProfile;
  bool get showTuningProfiles => _showTuningProfiles;

  void selectTuningProfile(String profile) {
    _selectedTuningProfile = profile;
    notifyListeners();
  }

  void toggleTuningProfiles() {
    _showTuningProfiles = !_showTuningProfiles;
    notifyListeners();
  }
}
