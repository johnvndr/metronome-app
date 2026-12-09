import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:provider/provider.dart';
import 'package:flutter_soloud/flutter_soloud.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'core/audio/metronome_engine.dart';
import 'core/audio/tuner_engine.dart';
import 'core/data/practice_tracker.dart';
import 'core/data/setlist_manager.dart';
import 'core/data/database_helper.dart';
import 'features/metronome/metronome_view_model.dart';
import 'features/tuner/tuner_view_model.dart';
import 'features/practice/practice_view_model.dart';
import 'features/home/home_screen.dart';
import 'shared/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize sqflite FFI for desktop platforms (Windows, Linux, macOS)
  if (!kIsWeb) {
    if (Platform.isWindows || Platform.isLinux) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    await DatabaseHelper.instance.database;
  }

  // Initialize SoLoud audio engine
  try {
    await SoLoud.instance.init();
  } catch (e) {
    debugPrint('SoLoud init failed (may not be supported on this platform): $e');
  }

  runApp(const MetronomeApp());
}

class MetronomeApp extends StatelessWidget {
  const MetronomeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MetronomeEngine()),
        ChangeNotifierProvider(create: (_) => MetronomeViewModel()),
        ChangeNotifierProvider(create: (_) => TunerEngine()),
        ChangeNotifierProvider(create: (_) => TunerViewModel()),
        ChangeNotifierProvider(create: (_) => PracticeTracker()),
        ChangeNotifierProvider(create: (_) => PracticeViewModel()),
        ChangeNotifierProvider(create: (_) => SetlistManager()),
      ],
      child: MaterialApp(
        title: 'Metronome Pro',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.dark,
        home: const HomeScreen(),
      ),
    );
  }
}
