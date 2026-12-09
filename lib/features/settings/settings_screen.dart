import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/audio/metronome_engine.dart';
import '../../shared/theme/app_theme.dart';
import '../metronome/metronome_view_model.dart';
import '../metronome/widgets/tempo_trainer_panel.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<MetronomeEngine>(
      builder: (context, engine, _) {
        return Scaffold(
          backgroundColor: AppTheme.backgroundDark,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  const Text(
                    'Settings',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Tempo Trainer
                  const TempoTrainerPanel(),
                  const SizedBox(height: 20),

                  // Sound Selection
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.cardDark,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Metronome Sound',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Material(
                          color: Colors.transparent,
                          child: Column(
                            children: MetronomeViewModel.availableSounds.map(
                              (sound) => ListTile(
                                title: Text(
                                  sound.name,
                                  style: const TextStyle(color: AppTheme.textPrimary),
                                ),
                                leading: Radio<String>(
                                  value: sound.id,
                                  groupValue: engine.selectedSound,
                                  activeColor: AppTheme.primaryOrange,
                                  onChanged: (value) {
                                    if (value != null) engine.selectedSound = value;
                                  },
                                ),
                                onTap: () => engine.selectedSound = sound.id,
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Accent Pattern Editor
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.cardDark,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Accent Pattern',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Tap beats to cycle: accent → normal → mute',
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: List.generate(
                            engine.timeSignature.numerator,
                            (index) {
                              final sound = index < engine.beatSounds.length
                                  ? engine.beatSounds[index]
                                  : BeatSound.normal;
                              return GestureDetector(
                                onTap: () => engine.cycleBeatSound(index),
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _getBeatColor(sound),
                                    border: Border.all(
                                      color: _getBeatBorderColor(sound),
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${index + 1}',
                                      style: TextStyle(
                                        color: sound == BeatSound.accent
                                            ? Colors.black
                                            : sound == BeatSound.mute
                                                ? Colors.white24
                                                : AppTheme.textSecondary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // About section
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.cardDark,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'About',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Metronome Pro v1.0.0',
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'A professional metronome with practice tracker and tuner.',
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Color _getBeatColor(BeatSound sound) {
    switch (sound) {
      case BeatSound.accent:
        return AppTheme.accentBeat;
      case BeatSound.normal:
        return AppTheme.backgroundDark;
      case BeatSound.mute:
        return Colors.transparent;
    }
  }

  Color _getBeatBorderColor(BeatSound sound) {
    switch (sound) {
      case BeatSound.accent:
        return AppTheme.accentBeat;
      case BeatSound.normal:
        return Colors.white24;
      case BeatSound.mute:
        return Colors.white12;
    }
  }
}
