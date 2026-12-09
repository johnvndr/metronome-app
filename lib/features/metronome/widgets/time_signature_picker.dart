import 'package:flutter/material.dart';
import '../../../core/models/time_signature.dart';
import '../../../shared/theme/app_theme.dart';

class TimeSignaturePickerSheet extends StatelessWidget {
  final TimeSignature current;
  final ValueChanged<TimeSignature> onSelected;

  const TimeSignaturePickerSheet({
    super.key,
    required this.current,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Time Signature',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: TimeSignature.common.map((ts) {
              final isSelected = ts == current;
              return GestureDetector(
                onTap: () => onSelected(ts),
                child: Container(
                  width: 70,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.primaryOrange
                        : AppTheme.cardDark,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? AppTheme.primaryOrange
                          : Colors.white12,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '${ts.numerator}',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: isSelected
                              ? Colors.white
                              : AppTheme.textPrimary,
                        ),
                      ),
                      Container(
                        width: 30,
                        height: 1,
                        color: isSelected
                            ? Colors.white54
                            : AppTheme.textSecondary,
                      ),
                      Text(
                        '${ts.denominator}',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: isSelected
                              ? Colors.white
                              : AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          // Custom time signature
          OutlinedButton.icon(
            onPressed: () => _showCustomDialog(context),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Custom'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.textSecondary,
              side: const BorderSide(color: Colors.white24),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  void _showCustomDialog(BuildContext context) {
    int numerator = current.numerator;
    int denominator = current.denominator;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          backgroundColor: AppTheme.surfaceDark,
          title: const Text(
            'Custom Time Signature',
            style: TextStyle(color: Colors.white),
          ),
          content: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Numerator
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: () => setState(
                        () => numerator = (numerator + 1).clamp(1, 32)),
                    icon: const Icon(Icons.arrow_drop_up,
                        color: Colors.white, size: 32),
                  ),
                  Text(
                    '$numerator',
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(
                        () => numerator = (numerator - 1).clamp(1, 32)),
                    icon: const Icon(Icons.arrow_drop_down,
                        color: Colors.white, size: 32),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  '/',
                  style: TextStyle(fontSize: 36, color: Colors.white54),
                ),
              ),
              // Denominator
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: () {
                      final options = [2, 4, 8, 16];
                      final idx = options.indexOf(denominator);
                      if (idx < options.length - 1) {
                        setState(() => denominator = options[idx + 1]);
                      }
                    },
                    icon: const Icon(Icons.arrow_drop_up,
                        color: Colors.white, size: 32),
                  ),
                  Text(
                    '$denominator',
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      final options = [2, 4, 8, 16];
                      final idx = options.indexOf(denominator);
                      if (idx > 0) {
                        setState(() => denominator = options[idx - 1]);
                      }
                    },
                    icon: const Icon(Icons.arrow_drop_down,
                        color: Colors.white, size: 32),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context);
                onSelected(TimeSignature(
                  numerator: numerator,
                  denominator: denominator,
                ));
              },
              child: const Text('OK'),
            ),
          ],
        ),
      ),
    );
  }
}
