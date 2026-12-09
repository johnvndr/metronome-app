import 'package:flutter/foundation.dart';

class PracticeViewModel extends ChangeNotifier {
  String _selectedTimeRange = 'week';

  String get selectedTimeRange => _selectedTimeRange;

  void setTimeRange(String range) {
    _selectedTimeRange = range;
    notifyListeners();
  }
}
