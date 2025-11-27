import 'package:flutter/material.dart';

class ExerciseStateIndicator extends StatelessWidget {
  final int completedSets;
  final int totalSets;
  final Color? activeColor;
  final Color? inactiveColor;
  final bool showCounter;

  const ExerciseStateIndicator({
    super.key,
    required this.completedSets,
    required this.totalSets,
    this.activeColor,
    this.inactiveColor,
    this.showCounter = true,
  });

  @override
  Widget build(BuildContext context) {
    final active = activeColor ?? const Color(0xFF10B981);
    final inactive = inactiveColor ?? const Color(0xFF4B5563);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Progress dots
        Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(totalSets, (index) {
            final isCompleted = index < completedSets;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Icon(
                isCompleted ? Icons.circle : Icons.circle_outlined,
                size: 8,
                color: isCompleted ? active : inactive,
              ),
            );
          }),
        ),
        
        if (showCounter) ...[
          const SizedBox(height: 4),
          Text(
            '$completedSets/$totalSets',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: completedSets == totalSets ? active : Colors.white70,
            ),
          ),
        ],
      ],
    );
  }
}
