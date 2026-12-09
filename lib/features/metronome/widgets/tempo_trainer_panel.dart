import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/audio/metronome_engine.dart';
import '../../../shared/theme/app_theme.dart';

/// Panel for configuring the tempo trainer (speed trainer).
/// Allows setting start BPM, end BPM, increment, and bars per step.
class TempoTrainerPanel extends StatelessWidget {
  const TempoTrainerPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<MetronomeEngine>(
      builder: (context, engine, _) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.cardDark,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Tempo Trainer',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  Switch(
                    value: engine.tempoTrainerEnabled,
                    onChanged: (value) {
                      engine.setTempoTrainer(enabled: value);
                    },
                    activeThumbColor: AppTheme.primaryOrange,
                  ),
                ],
              ),
              if (engine.tempoTrainerEnabled) ...[
                const SizedBox(height: 16),
                _SliderRow(
                  label: 'Start BPM',
                  value: engine.tempoTrainerStartBpm,
                  min: 10,
                  max: 400,
                  onChanged: (v) =>
                      engine.setTempoTrainer(startBpm: v),
                ),
                _SliderRow(
                  label: 'End BPM',
                  value: engine.tempoTrainerEndBpm,
                  min: 10,
                  max: 400,
                  onChanged: (v) =>
                      engine.setTempoTrainer(endBpm: v),
                ),
                _SliderRow(
                  label: 'Increment',
                  value: engine.tempoTrainerIncrementBpm,
                  min: 1,
                  max: 20,
                  onChanged: (v) =>
                      engine.setTempoTrainer(incrementBpm: v),
                ),
                _SliderRow(
                  label: 'Bars per step',
                  value: engine.tempoTrainerBarsPerStep.toDouble(),
                  min: 1,
                  max: 16,
                  isInt: true,
                  onChanged: (v) =>
                      engine.setTempoTrainer(barsPerStep: v.round()),
                ),
                const SizedBox(height: 12),
                // Visual summary
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.backgroundDark,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${engine.tempoTrainerStartBpm.round()} → '
                    '${engine.tempoTrainerEndBpm.round()} BPM, '
                    '+${engine.tempoTrainerIncrementBpm.round()} every '
                    '${engine.tempoTrainerBarsPerStep} bars',
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _SliderRow extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;
  final bool isInt;

  const _SliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.isInt = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              divisions: isInt ? (max - min).round() : null,
              activeColor: AppTheme.primaryOrange,
              inactiveColor: Colors.white12,
              onChanged: onChanged,
            ),
          ),
          SizedBox(
            width: 40,
            child: Text(
              isInt ? '${value.round()}' : '${value.round()}',
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
