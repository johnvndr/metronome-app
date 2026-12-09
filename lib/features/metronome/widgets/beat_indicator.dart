import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/audio/metronome_engine.dart';
import '../../../shared/theme/app_theme.dart';

/// Row of dots representing beats in a measure.
/// Tap a dot to cycle its sound: accent → normal → mute → accent.
class BeatIndicator extends StatelessWidget {
  final int totalBeats;
  final int currentBeat;
  final List<BeatSound> beatSounds;
  final bool isPlaying;
  final ValueChanged<int>? onBeatTap;

  const BeatIndicator({
    super.key,
    required this.totalBeats,
    required this.currentBeat,
    required this.beatSounds,
    required this.isPlaying,
    this.onBeatTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(totalBeats, (index) {
          final isActive = isPlaying && index == currentBeat;
          final sound = index < beatSounds.length
              ? beatSounds[index]
              : BeatSound.normal;

          return GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              onBeatTap?.call(index);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 80),
              margin: const EdgeInsets.symmetric(horizontal: 6),
              width: isActive ? 24 : 18,
              height: isActive ? 24 : 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _getColor(isActive, sound),
                border: sound == BeatSound.mute
                    ? Border.all(
                        color: Colors.white24,
                        width: 1.5,
                      )
                    : null,
                boxShadow: isActive && sound != BeatSound.mute
                    ? [
                        BoxShadow(
                          color: _getColor(isActive, sound).withValues(alpha: 0.6),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ]
                    : null,
              ),
              child: sound == BeatSound.mute
                  ? Center(
                      child: Container(
                        width: isActive ? 8 : 6,
                        height: 2,
                        color: Colors.white38,
                      ),
                    )
                  : null,
            ),
          );
        }),
      ),
    );
  }

  Color _getColor(bool isActive, BeatSound sound) {
    switch (sound) {
      case BeatSound.accent:
        return isActive ? AppTheme.accentBeat : AppTheme.accentBeat.withValues(alpha: 0.4);
      case BeatSound.normal:
        return isActive ? AppTheme.beatActive : AppTheme.beatInactive;
      case BeatSound.mute:
        return Colors.transparent;
    }
  }
}
