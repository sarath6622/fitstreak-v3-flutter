import 'package:flutter/material.dart';

class DurationSelector extends StatelessWidget {
  final String selectedDuration;
  final Function(String) onDurationChanged;

  static const List<String> durations = [
    '30 min',
    '45 min',
    '60 min',
    '90 min',
    '120 min',
  ];

  const DurationSelector({
    super.key,
    required this.selectedDuration,
    required this.onDurationChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Workout Duration',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: durations.map((duration) {
            final isSelected = selectedDuration == duration;
            return ChoiceChip(
              label: Text(duration),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  onDurationChanged(duration);
                }
              },
              selectedColor: Colors.deepPurple,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.grey[300],
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
              backgroundColor: Colors.grey[850],
              side: BorderSide(
                color: isSelected ? Colors.deepPurple : Colors.grey[700]!,
                width: 1,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
