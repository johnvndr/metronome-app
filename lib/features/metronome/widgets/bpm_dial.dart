import 'dart:math';
import 'package:flutter/material.dart';
import '../../../shared/theme/app_theme.dart';

/// A circular dial widget for adjusting BPM via rotary gesture.
class BpmDial extends StatefulWidget {
  final double bpm;
  final ValueChanged<double> onBpmChanged;
  final bool isPlaying;

  const BpmDial({
    super.key,
    required this.bpm,
    required this.onBpmChanged,
    required this.isPlaying,
  });

  @override
  State<BpmDial> createState() => _BpmDialState();
}

class _BpmDialState extends State<BpmDial> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  double _previousAngle = 0;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = min(constraints.maxWidth, constraints.maxHeight) - 40;
        final center = Offset(size / 2, size / 2);

        return Center(
          child: SizedBox(
            width: size,
            height: size,
            child: GestureDetector(
              onPanStart: (details) {
                _previousAngle = _getAngle(details.localPosition, center);
              },
              onPanUpdate: (details) {
                final currentAngle =
                    _getAngle(details.localPosition, center);
                var delta = currentAngle - _previousAngle;

                // Handle wrapping around 360/0 boundary
                if (delta > pi) delta -= 2 * pi;
                if (delta < -pi) delta += 2 * pi;

                // Convert angle delta to BPM change
                // Full rotation = ~200 BPM change
                final bpmDelta = delta / (2 * pi) * 200;
                final newBpm = (widget.bpm + bpmDelta).clamp(10.0, 400.0);
                widget.onBpmChanged(newBpm);

                _previousAngle = currentAngle;
              },
              child: CustomPaint(
                size: Size(size, size),
                painter: _BpmDialPainter(
                  bpm: widget.bpm,
                  isPlaying: widget.isPlaying,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  double _getAngle(Offset position, Offset center) {
    return atan2(position.dy - center.dy, position.dx - center.dx);
  }
}

class _BpmDialPainter extends CustomPainter {
  final double bpm;
  final bool isPlaying;

  _BpmDialPainter({required this.bpm, required this.isPlaying});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Outer ring
    final outerRingPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(center, radius - 5, outerRingPaint);

    // BPM arc (shows position in 10-400 range)
    final progress = (bpm - 10) / 390; // 0 to 1
    final sweepAngle = progress * 2 * pi;
    final arcPaint = Paint()
      ..color = isPlaying ? AppTheme.primaryOrange : AppTheme.primaryOrange.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - 15),
      -pi / 2, // Start from top
      sweepAngle,
      false,
      arcPaint,
    );

    // Tick marks
    final tickPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..strokeWidth = 1;

    for (int i = 0; i < 40; i++) {
      final angle = (i / 40) * 2 * pi - pi / 2;
      final isLargeTick = i % 10 == 0;
      final innerR = radius - (isLargeTick ? 30 : 25);
      final outerR = radius - 20;

      canvas.drawLine(
        Offset(
          center.dx + cos(angle) * innerR,
          center.dy + sin(angle) * innerR,
        ),
        Offset(
          center.dx + cos(angle) * outerR,
          center.dy + sin(angle) * outerR,
        ),
        tickPaint..strokeWidth = isLargeTick ? 2 : 1,
      );
    }

    // Indicator dot at current position
    final indicatorAngle = -pi / 2 + sweepAngle;
    final indicatorPaint = Paint()
      ..color = AppTheme.primaryOrange
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(
        center.dx + cos(indicatorAngle) * (radius - 15),
        center.dy + sin(indicatorAngle) * (radius - 15),
      ),
      8,
      indicatorPaint,
    );

    // Inner circle
    final innerCirclePaint = Paint()
      ..color = AppTheme.cardDark
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius * 0.55, innerCirclePaint);

    // Inner circle border
    final innerBorderPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(center, radius * 0.55, innerBorderPaint);
  }

  @override
  bool shouldRepaint(covariant _BpmDialPainter oldDelegate) {
    return oldDelegate.bpm != bpm || oldDelegate.isPlaying != isPlaying;
  }
}
