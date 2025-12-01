import 'dart:math';
import '../models/tracking_models.dart';

class ProgressionTarget {
  final String exerciseName;
  final double targetWeight;
  final int targetReps;
  final int targetSets;
  final String reasoning;

  ProgressionTarget({
    required this.exerciseName,
    required this.targetWeight,
    required this.targetReps,
    required this.targetSets,
    required this.reasoning,
  });

  @override
  String toString() {
    return '$exerciseName: ${targetWeight}kg x $targetReps reps ($targetSets sets) - $reasoning';
  }
}

class ProgressionService {
  // Standard increments
  static const double _minWeightIncrement = 2.5; // kg
  
  /// Calculate the next logical step for an exercise based on history
  ProgressionTarget? calculateProgression(
    String exerciseName,
    List<WorkoutHistory> history,
  ) {
    if (history.isEmpty) return null;

    // Sort history by date descending (just in case)
    history.sort((a, b) => b.date.compareTo(a.date));

    // Find the most recent session with this exercise
    // Note: The history passed in is expected to be filtered for this exercise already
    // but we'll double check or assume the caller handled it.
    // Actually, WorkoutService.getExerciseHistory returns a list of WorkoutHistory 
    // where each entry contains the specific exercise data.
    
    final lastSession = history.first;
    
    // Analyze the last session
    if (lastSession.sets.isEmpty) return null;

    // Check if all sets were completed successfully
    // We assume the "target" was what they did, or we infer it.
    // For simplicity, let's look at the best set (highest weight/reps)
    // or check if they hit a standard rep range (e.g. 8-12).
    
    bool allSetsCompleted = lastSession.sets.every((s) => s.isCompleted);
    double lastWeight = lastSession.sets.first.weight;
    int lastReps = lastSession.sets.first.reps;
    int lastSets = lastSession.sets.length;

    // Logic:
    // 1. If they did > 12 reps, increase weight.
    // 2. If they did < 8 reps, decrease weight or keep same and build reps.
    // 3. If they did 8-12 reps and completed all sets, increase weight slightly.
    
    // Refined Logic (Double Progression):
    // Target is usually 3 sets of 8-12.
    // If they hit 3 sets of 12, bump weight.
    // If they hit 3 sets of < 12, keep weight, aim for more reps.
    
    double newWeight = lastWeight;
    int newReps = lastReps;
    int newSets = lastSets > 0 ? lastSets : 3;
    String reasoning = '';

    // Check for "graduation" (hitting the top of the rep range)
    bool hitTopRange = lastSession.sets.every((s) => s.reps >= 12);
    
    if (hitTopRange && allSetsCompleted) {
      // Progressive Overload: Increase Weight
      newWeight += _minWeightIncrement;
      newReps = 8; // Reset to bottom of range
      reasoning = 'You crushed 12 reps last time! Increasing weight by ${_minWeightIncrement}kg. Aim for 8 reps.';
    } else {
      // Volume Overload: Increase Reps
      if (lastReps < 12) {
        newReps = min(lastReps + 1, 12);
        reasoning = 'Keep weight at ${newWeight}kg and try to squeeze out ${newReps} reps (Progressive Overload).';
      } else {
        // They are at 12 but maybe missed a set?
        // Or just maintain.
        newReps = 12;
        reasoning = 'Maintain performance. Focus on perfect form.';
      }
    }

    return ProgressionTarget(
      exerciseName: exerciseName,
      targetWeight: newWeight,
      targetReps: newReps,
      targetSets: newSets,
      reasoning: reasoning,
    );
  }

  /// Identify "Main Lifts" for a given muscle group
  /// These are the exercises we want to enforce progression on.
  String? getMainLiftForMuscle(String muscleGroup) {
    switch (muscleGroup.toLowerCase()) {
      case 'chest':
        return 'Bench Press (Barbell)';
      case 'back':
        return 'Deadlift (Barbell)'; // or Pull Up
      case 'legs':
        return 'Squat (Barbell)';
      case 'shoulders':
        return 'Overhead Press (Barbell)';
      case 'triceps':
        return 'Triceps Dip'; // or Close Grip Bench
      case 'biceps':
        return 'Barbell Curl';
      default:
        return null;
    }
  }
}
