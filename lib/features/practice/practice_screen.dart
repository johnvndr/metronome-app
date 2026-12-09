import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/data/practice_tracker.dart';
import '../../shared/theme/app_theme.dart';

class PracticeScreen extends StatelessWidget {
  const PracticeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PracticeTracker>(
      builder: (context, tracker, _) {
        return Scaffold(
          backgroundColor: AppTheme.backgroundDark,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),

                  // Header stats
                  const Text(
                    'Practice',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Stats cards
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          title: 'Today',
                          value: '${tracker.todayMinutes}',
                          unit: 'min',
                          icon: Icons.today,
                          color: AppTheme.primaryOrange,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          title: 'Streak',
                          value: '${tracker.currentStreak}',
                          unit: 'days',
                          icon: Icons.local_fire_department,
                          color: Colors.orange,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          title: 'Total',
                          value: tracker.totalHours.toStringAsFixed(1),
                          unit: 'hours',
                          icon: Icons.access_time,
                          color: AppTheme.accentGreen,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          title: 'Goal',
                          value: '${tracker.progressPercent.toStringAsFixed(2)}%',
                          unit: '10,000 hrs',
                          icon: Icons.emoji_events,
                          color: AppTheme.accentBeat,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  // 10,000 hour progress bar
                  const Text(
                    '10,000 Hour Challenge',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: tracker.progressPercent / 100,
                      minHeight: 12,
                      backgroundColor: AppTheme.cardDark,
                      valueColor: const AlwaysStoppedAnimation(
                        AppTheme.primaryOrange,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${tracker.totalHours.toStringAsFixed(1)} / 10,000 hours',
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Weekly chart placeholder
                  const Text(
                    'This Week',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _WeeklyChart(tracker: tracker),

                  const SizedBox(height: 32),

                  // Recent sessions
                  const Text(
                    'Recent Sessions',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (tracker.recentSessions.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Text(
                          'No practice sessions yet.\nStart the metronome to begin tracking!',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      ),
                    )
                  else
                    ...tracker.recentSessions.take(10).map(
                          (session) => _SessionTile(
                            date: session.date,
                            minutes: session.durationMinutes.round(),
                            bpm: session.bpm,
                          ),
                        ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String unit;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.unit,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 6),
              Text(
                title,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            unit,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyChart extends StatelessWidget {
  final PracticeTracker tracker;

  const _WeeklyChart({required this.tracker});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<MapEntry<DateTime, int>>>(
      future: tracker.getWeeklyData(),
      builder: (context, snapshot) {
        final data = snapshot.data ?? [];
        final maxMinutes =
            data.isEmpty ? 60 : data.map((e) => e.value).reduce((a, b) => a > b ? a : b);
        final chartMax = maxMinutes == 0 ? 60 : maxMinutes;

        return Container(
          height: 120,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.cardDark,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: data.map((entry) {
              final height = (entry.value / chartMax) * 80;
              final dayNames = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
              final dayIndex = (entry.key.weekday - 1) % 7;

              return Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '${entry.value}',
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 24,
                    height: height.clamp(4.0, 80.0),
                    decoration: BoxDecoration(
                      color: entry.value > 0
                          ? AppTheme.primaryOrange
                          : Colors.white12,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    dayNames[dayIndex],
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        );
      },
    );
  }
}

class _SessionTile extends StatelessWidget {
  final DateTime date;
  final int minutes;
  final int bpm;

  const _SessionTile({
    required this.date,
    required this.minutes,
    required this.bpm,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.music_note, color: AppTheme.primaryOrange, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${date.day}/${date.month}/${date.year}',
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 14,
                  ),
                ),
                Text(
                  '$bpm BPM',
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '$minutes min',
            style: const TextStyle(
              color: AppTheme.primaryOrange,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
