import 'package:flutter/material.dart';

class PRSection extends StatefulWidget {
  final Map<String, double> prs;

  const PRSection({
    super.key,
    required this.prs,
  });

  @override
  State<PRSection> createState() => _PRSectionState();
}

class _PRSectionState extends State<PRSection> {
  String? _expandedCategory;

  Map<String, List<MapEntry<String, double>>> _groupByCategory() {
    final grouped = <String, List<MapEntry<String, double>>>{};

    for (final entry in widget.prs.entries) {
      // Simple category grouping - can be enhanced with a proper mapping
      final category = _getMuscleGroup(entry.key);
      grouped.putIfAbsent(category, () => []).add(entry);
    }

    return grouped;
  }

  String _getMuscleGroup(String exerciseName) {
    final lower = exerciseName.toLowerCase();

    if (lower.contains('bench') || lower.contains('chest') || lower.contains('press') && !lower.contains('shoulder')) {
      return 'Chest';
    } else if (lower.contains('squat') || lower.contains('leg') || lower.contains('lunge')) {
      return 'Legs';
    } else if (lower.contains('deadlift') || lower.contains('row') || lower.contains('pull')) {
      return 'Back';
    } else if (lower.contains('shoulder') || lower.contains('overhead')) {
      return 'Shoulders';
    } else if (lower.contains('curl') || lower.contains('tricep') || lower.contains('bicep')) {
      return 'Arms';
    }

    return 'Other';
  }

  @override
  Widget build(BuildContext context) {
    final hasPRs = widget.prs.isNotEmpty;
    final grouped = _groupByCategory();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[800]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              const Icon(
                Icons.emoji_events,
                color: Colors.amber,
                size: 22,
              ),
              const SizedBox(width: 8),
              const Text(
                'Personal Records',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // PR List
          if (hasPRs)
            ...grouped.entries.map((categoryEntry) {
              final category = categoryEntry.key;
              final exercises = categoryEntry.value;
              final isExpanded = _expandedCategory == category;

              return Column(
                children: [
                  // Category Header
                  InkWell(
                    onTap: () {
                      setState(() {
                        _expandedCategory = isExpanded ? null : category;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey[850],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey[800]!),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.fitness_center,
                                color: Colors.deepPurple,
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                category,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey[300],
                                ),
                              ),
                            ],
                          ),
                          Icon(
                            isExpanded
                                ? Icons.keyboard_arrow_down
                                : Icons.keyboard_arrow_right,
                            color: Colors.grey[400],
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Exercises in category
                  if (isExpanded)
                    Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 8),
                      child: Column(
                        children: exercises.map((exercise) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey[850]?.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    exercise.key,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Colors.white,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[800],
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '${exercise.value.toStringAsFixed(1)} kg',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.amber,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                ],
              );
            }).toList()
          else
            Text(
              'No PRs recorded yet. Start logging workouts!',
              style: TextStyle(
                fontSize: 14,
                fontStyle: FontStyle.italic,
                color: Colors.grey[400],
              ),
            ),
        ],
      ),
    );
  }
}
