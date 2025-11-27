import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/exercise_progress.dart';
import '../models/workout_exercise.dart';
import '../services/workout_service.dart';
import 'exercise_state_indicator.dart';

class ExerciseCard extends StatelessWidget {
  final WorkoutExercise exercise;
  final ExerciseProgress progress;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final String? lastWorkoutData;

  const ExerciseCard({
    super.key,
    required this.exercise,
    required this.progress,
    required this.onTap,
    this.onLongPress,
    this.lastWorkoutData,
  });

  @override
  Widget build(BuildContext context) {
    switch (progress.state) {
      case ExerciseState.notStarted:
        return _buildNotStartedCard(context);
      case ExerciseState.inProgress:
        return _buildInProgressCard(context);
      case ExerciseState.completed:
        return _buildCompletedCard(context);
    }
  }

  // State A: Not Started
  Widget _buildNotStartedCard(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      onLongPress: onLongPress,
      child: Container(
        padding: const EdgeInsets.all(20),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF1F2937),
          border: Border.all(color: const Color(0xFF374151), width: 2),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            // Icon placeholder
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: Color(0xFF374151),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.fitness_center,
                color: Color(0xFF9CA3AF),
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            
            // Exercise info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exercise.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${exercise.muscleGroup} • ${exercise.sets} × ${exercise.reps}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF9CA3AF),
                    ),
                  ),
                  if (lastWorkoutData != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Last: $lastWorkoutData',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            
            // Progress indicator
            ExerciseStateIndicator(
              completedSets: 0,
              totalSets: exercise.sets,
              activeColor: const Color(0xFF9CA3AF),
              inactiveColor: const Color(0xFF4B5563),
            ),
            const SizedBox(width: 8),
            
            // Chevron
            const Icon(
              Icons.chevron_right,
              color: Color(0xFF9CA3AF),
              size: 24,
            ),
          ],
        ),
      ),
    );
  }

  // State B: In Progress
  Widget _buildInProgressCard(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        onTap();
      },
      onLongPress: onLongPress,
      child: Container(
        padding: const EdgeInsets.all(20),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF7C3AED), Color(0xFF3B82F6)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF7C3AED).withOpacity(0.4),
              blurRadius: 12,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.play_arrow, size: 16, color: Colors.white),
                      SizedBox(width: 4),
                      Text(
                        'NOW LIFTING',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Text(
                  '${progress.completedCount}/${exercise.sets}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Exercise name
            Text(
              exercise.name.toUpperCase(),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            Text(
              'SET ${progress.completedCount + 1} OF ${exercise.sets}',
              style: const TextStyle(
                fontSize: 14,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 12),
            
            // Progress dots
            Row(
              children: List.generate(exercise.sets, (index) {
                final isCompleted = index < progress.completedCount;
                return Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Icon(
                    isCompleted ? Icons.circle : Icons.circle_outlined,
                    size: 12,
                    color: isCompleted ? Colors.white : Colors.white70,
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),
            
            // Continue button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  onTap();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.2),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Continue Workout',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(Icons.arrow_forward, size: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // State C: Completed
  Widget _buildCompletedCard(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      onLongPress: onLongPress,
      child: Container(
        padding: const EdgeInsets.all(20),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF10B981).withOpacity(0.1),
          border: Border.all(color: const Color(0xFF10B981), width: 2),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            // Checkmark icon
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: Color(0xFF10B981),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            
            // Exercise info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        exercise.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.check_circle,
                        color: Color(0xFF10B981),
                        size: 20,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${exercise.muscleGroup} • ${exercise.sets} × ${exercise.reps}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF9CA3AF),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Today: ${progress.getSummary()}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF10B981),
                    ),
                  ),
                ],
              ),
            ),
            
            // Progress indicator
            ExerciseStateIndicator(
              completedSets: progress.completedCount,
              totalSets: exercise.sets,
              activeColor: const Color(0xFF10B981),
            ),
          ],
        ),
      ),
    );
  }
}
