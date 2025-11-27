import 'package:flutter/material.dart';

class MuscleGroupSelector extends StatelessWidget {
  final List<String> availableMuscleGroups;
  final List<String> selectedMuscleGroups;
  final Function(List<String>) onSelectionChanged;

  const MuscleGroupSelector({
    super.key,
    required this.availableMuscleGroups,
    required this.selectedMuscleGroups,
    required this.onSelectionChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Muscle Groups',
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
          children: availableMuscleGroups.map((muscle) {
            final isSelected = selectedMuscleGroups.contains(muscle);
            return FilterChip(
              label: Text(muscle),
              selected: isSelected,
              onSelected: (selected) {
                final newSelection = List<String>.from(selectedMuscleGroups);
                if (selected) {
                  newSelection.add(muscle);
                } else {
                  newSelection.remove(muscle);
                }
                onSelectionChanged(newSelection);
              },
              selectedColor: Colors.deepPurple,
              checkmarkColor: Colors.white,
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
