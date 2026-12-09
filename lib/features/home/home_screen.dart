import 'package:flutter/material.dart';
import '../../shared/theme/app_theme.dart';
import '../metronome/metronome_screen.dart';
import '../tuner/tuner_screen.dart';
import '../practice/practice_screen.dart';
import '../setlist/setlist_screen.dart';
import '../settings/settings_screen.dart';

/// Main navigation shell with bottom tab bar.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    MetronomeScreen(),
    TunerScreen(),
    PracticeScreen(),
    SetlistScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        backgroundColor: AppTheme.surfaceDark,
        indicatorColor: AppTheme.primaryOrange.withValues(alpha: 0.2),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.speed, color: AppTheme.textSecondary),
            selectedIcon: Icon(Icons.speed, color: AppTheme.primaryOrange),
            label: 'Metronome',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune, color: AppTheme.textSecondary),
            selectedIcon: Icon(Icons.tune, color: AppTheme.primaryOrange),
            label: 'Tuner',
          ),
          NavigationDestination(
            icon: Icon(Icons.timeline, color: AppTheme.textSecondary),
            selectedIcon: Icon(Icons.timeline, color: AppTheme.primaryOrange),
            label: 'Practice',
          ),
          NavigationDestination(
            icon: Icon(Icons.queue_music, color: AppTheme.textSecondary),
            selectedIcon:
                Icon(Icons.queue_music, color: AppTheme.primaryOrange),
            label: 'Setlist',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings, color: AppTheme.textSecondary),
            selectedIcon: Icon(Icons.settings, color: AppTheme.primaryOrange),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
