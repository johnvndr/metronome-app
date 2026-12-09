import 'package:flutter/foundation.dart';
import 'database_helper.dart';
import '../models/practice_session.dart';

/// Tracks practice time, streaks, and progress toward the 10,000-hour goal.
class PracticeTracker extends ChangeNotifier {
  DateTime? _sessionStart;
  int _currentBpm = 120;

  // Stats
  double _totalHours = 0;
  int _todayMinutes = 0;
  int _currentStreak = 0;
  final int _longestStreak = 0;
  List<PracticeSession> _recentSessions = [];

  // 10,000 hour challenge
  static const double goalHours = 10000;

  // Getters
  bool get isSessionActive => _sessionStart != null;
  double get totalHours => _totalHours;
  int get todayMinutes => _todayMinutes;
  int get currentStreak => _currentStreak;
  int get longestStreak => _longestStreak;
  double get progressPercent => (_totalHours / goalHours * 100).clamp(0, 100);
  List<PracticeSession> get recentSessions => _recentSessions;

  Duration get currentSessionDuration {
    if (_sessionStart == null) return Duration.zero;
    return DateTime.now().difference(_sessionStart!);
  }

  PracticeTracker() {
    _loadStats();
  }

  Future<void> _loadStats() async {
    if (!DatabaseHelper.instance.isAvailable) return;

    try {
      final db = DatabaseHelper.instance;

      _totalHours = await db.getTotalPracticeHours();
      _currentStreak = await db.getCurrentStreak();

      // Today's practice
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);
      final todaySessions = await db.getPracticeSessions(from: startOfDay);
      _todayMinutes = todaySessions.fold<int>(
        0,
        (sum, s) => sum + (s['durationSeconds'] as int) ~/ 60,
      );

      // Recent sessions
      final recent = await db.getPracticeSessions();
      _recentSessions = recent
          .take(20)
          .map((m) => PracticeSession.fromMap(m))
          .toList();

      notifyListeners();
    } catch (e) {
      debugPrint('PracticeTracker: Failed to load stats: $e');
    }
  }

  /// Start tracking a practice session
  void startSession({int bpm = 120}) {
    _sessionStart = DateTime.now();
    _currentBpm = bpm;
    notifyListeners();
  }

  /// End and save the current practice session
  Future<void> endSession({String? instrument, String? notes}) async {
    if (_sessionStart == null) return;

    final duration = DateTime.now().difference(_sessionStart!);

    // Only save if at least 10 seconds
    if (duration.inSeconds < 10) {
      _sessionStart = null;
      notifyListeners();
      return;
    }

    if (DatabaseHelper.instance.isAvailable) {
      final session = {
        'date': DateTime.now().toIso8601String(),
        'durationSeconds': duration.inSeconds,
        'bpm': _currentBpm,
        'instrument': instrument,
        'notes': notes,
      };

      await DatabaseHelper.instance.insertPracticeSession(session);
    }
    _sessionStart = null;

    await _loadStats();
  }

  /// Update BPM during active session
  void updateBpm(int bpm) {
    _currentBpm = bpm;
  }

  /// Get practice data for chart display (last 7 days)
  Future<List<MapEntry<DateTime, int>>> getWeeklyData() async {
    final now = DateTime.now();

    // Initialize empty days
    final Map<String, int> dailyMinutes = {};
    for (int i = 0; i < 7; i++) {
      final date = now.subtract(Duration(days: i));
      final key = '${date.year}-${date.month}-${date.day}';
      dailyMinutes[key] = 0;
    }

    if (DatabaseHelper.instance.isAvailable) {
      try {
        final weekAgo = now.subtract(const Duration(days: 7));
        final sessions = await DatabaseHelper.instance.getPracticeSessions(
          from: weekAgo,
        );

        for (final session in sessions) {
          final date = DateTime.parse(session['date'] as String);
          final key = '${date.year}-${date.month}-${date.day}';
          dailyMinutes[key] = (dailyMinutes[key] ?? 0) +
              (session['durationSeconds'] as int) ~/ 60;
        }
      } catch (e) {
        debugPrint('PracticeTracker: Failed to get weekly data: $e');
      }
    }

    return dailyMinutes.entries.map((e) {
      final parts = e.key.split('-');
      return MapEntry(
        DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2])),
        e.value,
      );
    }).toList()
      ..sort((a, b) => a.key.compareTo(b.key));
  }
}
