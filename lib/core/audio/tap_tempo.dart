/// Calculates BPM from a series of taps.
///
/// Uses a rolling window of recent taps and averages the intervals
/// to produce a stable BPM reading. Resets automatically after
/// a configurable timeout gap between taps.
class TapTempo {
  final int maxTaps;
  final Duration timeout;

  final List<DateTime> _tapTimes = [];

  TapTempo({
    this.maxTaps = 8,
    this.timeout = const Duration(seconds: 2),
  });

  /// Record a tap and return the calculated BPM, or null if insufficient taps.
  double? tap() {
    final now = DateTime.now();

    // Reset if too long since last tap
    if (_tapTimes.isNotEmpty && now.difference(_tapTimes.last) > timeout) {
      _tapTimes.clear();
    }

    _tapTimes.add(now);

    // Keep only recent taps
    if (_tapTimes.length > maxTaps) {
      _tapTimes.removeAt(0);
    }

    // Need at least 2 taps
    if (_tapTimes.length < 2) return null;

    // Calculate average interval
    double totalMs = 0;
    for (int i = 1; i < _tapTimes.length; i++) {
      totalMs +=
          _tapTimes[i].difference(_tapTimes[i - 1]).inMicroseconds / 1000.0;
    }
    final avgMs = totalMs / (_tapTimes.length - 1);

    // Convert to BPM
    if (avgMs <= 0) return null;
    return 60000.0 / avgMs;
  }

  /// Reset all recorded taps
  void reset() {
    _tapTimes.clear();
  }

  /// Number of taps in the current sequence
  int get tapCount => _tapTimes.length;
}
