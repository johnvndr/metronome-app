import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/audio/metronome_engine.dart';
import '../../core/models/subdivision.dart';
import '../../shared/theme/app_theme.dart';
import 'metronome_view_model.dart';
import 'widgets/bpm_dial.dart';
import 'widgets/beat_indicator.dart';
import 'widgets/subdivision_picker.dart';
import 'widgets/time_signature_picker.dart';

class MetronomeScreen extends StatelessWidget {
  const MetronomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<MetronomeEngine, MetronomeViewModel>(
      builder: (context, engine, viewModel, _) {
        return Scaffold(
          backgroundColor: AppTheme.backgroundDark,
          body: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 16),

                // Beat indicators
                BeatIndicator(
                  totalBeats: engine.timeSignature.numerator,
                  currentBeat: engine.currentBeat,
                  beatSounds: engine.beatSounds,
                  isPlaying: engine.isPlaying,
                  onBeatTap: (index) => engine.cycleBeatSound(index),
                ),

                const SizedBox(height: 24),

                // BPM Display
                GestureDetector(
                  onTap: () => _showBpmInput(context, engine),
                  child: Text(
                    '${engine.bpm.round()}',
                    style: const TextStyle(
                      fontSize: 80,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                const Text(
                  'BPM',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppTheme.textSecondary,
                  ),
                ),

                const SizedBox(height: 24),

                // Circular BPM Dial
                Expanded(
                  child: BpmDial(
                    bpm: engine.bpm,
                    onBpmChanged: (newBpm) => engine.bpm = newBpm,
                    isPlaying: engine.isPlaying,
                  ),
                ),

                const SizedBox(height: 16),

                // Time signature & subdivision row
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Time Signature button
                      _ControlChip(
                        label: engine.timeSignature.toString(),
                        icon: Icons.music_note,
                        onTap: () => _showTimeSignatureSheet(context, engine),
                      ),
                      // Subdivision button
                      _ControlChip(
                        label: engine.subdivision.displayName,
                        icon: Icons.grid_on,
                        onTap: () => _showSubdivisionSheet(context, engine),
                      ),
                      // Tap Tempo
                      _ControlChip(
                        label: 'TAP',
                        icon: Icons.touch_app,
                        onTap: () {
                          HapticFeedback.lightImpact();
                          final bpm = viewModel.handleTap();
                          if (bpm != null) {
                            engine.bpm = bpm.roundToDouble();
                          }
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Play/Stop button
                GestureDetector(
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    engine.toggle();
                  },
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: engine.isPlaying
                          ? Colors.red.shade600
                          : AppTheme.primaryOrange,
                      boxShadow: [
                        BoxShadow(
                          color: (engine.isPlaying
                                  ? Colors.red
                                  : AppTheme.primaryOrange)
                              .withValues(alpha: 0.4),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Icon(
                      engine.isPlaying ? Icons.stop : Icons.play_arrow,
                      size: 40,
                      color: Colors.white,
                    ),
                  ),
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showBpmInput(BuildContext context, MetronomeEngine engine) {
    final controller = TextEditingController(text: '${engine.bpm.round()}');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceDark,
        title: const Text('Set BPM', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          style: const TextStyle(color: Colors.white, fontSize: 24),
          decoration: const InputDecoration(
            hintText: '10 - 400',
            hintStyle: TextStyle(color: AppTheme.textSecondary),
          ),
          onSubmitted: (value) {
            final bpm = double.tryParse(value);
            if (bpm != null) engine.bpm = bpm;
            Navigator.pop(ctx);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final bpm = double.tryParse(controller.text);
              if (bpm != null) engine.bpm = bpm;
              Navigator.pop(ctx);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showTimeSignatureSheet(BuildContext context, MetronomeEngine engine) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => TimeSignaturePickerSheet(
        current: engine.timeSignature,
        onSelected: (ts) {
          engine.timeSignature = ts;
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showSubdivisionSheet(BuildContext context, MetronomeEngine engine) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SubdivisionPickerSheet(
        current: engine.subdivision,
        onSelected: (sub) {
          engine.subdivision = sub;
          Navigator.pop(context);
        },
      ),
    );
  }
}

class _ControlChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _ControlChip({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: AppTheme.cardDark,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: AppTheme.textSecondary),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
