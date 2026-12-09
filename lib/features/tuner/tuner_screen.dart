import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/audio/tuner_engine.dart';
import '../../shared/theme/app_theme.dart';
import 'tuner_view_model.dart';

class TunerScreen extends StatelessWidget {
  const TunerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<TunerEngine, TunerViewModel>(
      builder: (context, tuner, viewModel, _) {
        return Scaffold(
          backgroundColor: AppTheme.backgroundDark,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const SizedBox(height: 32),

                  // Note display
                  Text(
                    tuner.detectedNote,
                    style: TextStyle(
                      fontSize: 80,
                      fontWeight: FontWeight.bold,
                      color: tuner.isInTune
                          ? AppTheme.accentGreen
                          : AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    tuner.detectedFrequency > 0
                        ? '${tuner.detectedFrequency.toStringAsFixed(1)} Hz'
                        : 'Play a note...',
                    style: const TextStyle(
                      fontSize: 18,
                      color: AppTheme.textSecondary,
                    ),
                  ),

                  const SizedBox(height: 48),

                  // Cents indicator
                  _CentsIndicator(cents: tuner.centsOff, isInTune: tuner.isInTune),

                  const SizedBox(height: 48),

                  // Flat / Sharp labels
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 32),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '♭ Flat',
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                        Text(
                          'Sharp ♯',
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  // Reference pitch selector
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.cardDark,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Reference Pitch',
                              style: TextStyle(color: AppTheme.textSecondary),
                            ),
                            Text(
                              'A4 = ${tuner.referenceA4.round()} Hz',
                              style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Slider(
                          value: tuner.referenceA4,
                          min: 400,
                          max: 480,
                          divisions: 80,
                          activeColor: AppTheme.primaryOrange,
                          inactiveColor: Colors.white12,
                          onChanged: (value) {
                            tuner.referenceA4 = value;
                          },
                        ),
                        // Quick presets
                        Wrap(
                          spacing: 8,
                          children: [
                            _PresetChip(
                              label: '440',
                              isSelected: tuner.referenceA4 == 440,
                              onTap: () => tuner.referenceA4 = 440,
                            ),
                            _PresetChip(
                              label: '442',
                              isSelected: tuner.referenceA4 == 442,
                              onTap: () => tuner.referenceA4 = 442,
                            ),
                            _PresetChip(
                              label: '432',
                              isSelected: tuner.referenceA4 == 432,
                              onTap: () => tuner.referenceA4 = 432,
                            ),
                            _PresetChip(
                              label: '415',
                              isSelected: tuner.referenceA4 == 415,
                              onTap: () => tuner.referenceA4 = 415,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Start/Stop listening
                  ElevatedButton.icon(
                    onPressed: () {
                      if (tuner.isListening) {
                        tuner.stop();
                      } else {
                        tuner.start();
                      }
                    },
                    icon: Icon(
                      tuner.isListening ? Icons.mic_off : Icons.mic,
                    ),
                    label: Text(
                      tuner.isListening ? 'Stop' : 'Start Tuner',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: tuner.isListening
                          ? Colors.red.shade600
                          : AppTheme.primaryOrange,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CentsIndicator extends StatelessWidget {
  final double cents;
  final bool isInTune;

  const _CentsIndicator({required this.cents, required this.isInTune});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      child: CustomPaint(
        size: const Size(double.infinity, 60),
        painter: _CentsPainter(cents: cents, isInTune: isInTune),
      ),
    );
  }
}

class _CentsPainter extends CustomPainter {
  final double cents;
  final bool isInTune;

  _CentsPainter({required this.cents, required this.isInTune});

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;

    // Background bar
    final bgPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.1)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(centerX, centerY),
          width: size.width - 64,
          height: 8,
        ),
        const Radius.circular(4),
      ),
      bgPaint,
    );

    // Center marker
    final centerPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.5)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(centerX, centerY),
        width: 2,
        height: 24,
      ),
      centerPaint,
    );

    // Indicator position (-50 to +50 cents mapped to width)
    final barWidth = size.width - 64;
    final offset = (cents / 50.0) * (barWidth / 2);
    final indicatorX = centerX + offset;

    final indicatorColor = isInTune ? AppTheme.accentGreen : AppTheme.primaryOrange;
    final indicatorPaint = Paint()
      ..color = indicatorColor
      ..style = PaintingStyle.fill;

    // Draw indicator triangle
    final path = Path()
      ..moveTo(indicatorX - 8, centerY + 16)
      ..lineTo(indicatorX + 8, centerY + 16)
      ..lineTo(indicatorX, centerY + 4)
      ..close();
    canvas.drawPath(path, indicatorPaint);

    // Glow effect when in tune
    if (isInTune) {
      final glowPaint = Paint()
        ..color = AppTheme.accentGreen.withValues(alpha: 0.3)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(indicatorX, centerY + 12), 12, glowPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CentsPainter oldDelegate) {
    return oldDelegate.cents != cents || oldDelegate.isInTune != isInTune;
  }
}

class _PresetChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _PresetChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Chip(
        label: Text(label),
        backgroundColor:
            isSelected ? AppTheme.primaryOrange : AppTheme.backgroundDark,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : AppTheme.textSecondary,
          fontSize: 12,
        ),
        side: BorderSide(
          color: isSelected ? AppTheme.primaryOrange : Colors.white24,
        ),
      ),
    );
  }
}
