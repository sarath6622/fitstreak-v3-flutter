import '../models/workout_exercise.dart';

/// Service for calculating calories burned during workouts
/// Uses MET (Metabolic Equivalent of Task) values for different exercise types
class CalorieService {
  /// Calculate calories burned for a single exercise
  /// 
  /// Formula: Calories = MET × weight (kg) × duration (hours)
  /// Duration is estimated from sets and reps
  static double calculateExerciseCalories({
    required String exerciseName,
    required String muscleGroup,
    required int sets,
    required int reps,
    required double userWeightKg,
    double? weightLifted, // Optional: weight lifted in kg
  }) {
    // Get MET value based on exercise type
    final met = _getMETValue(exerciseName, muscleGroup, weightLifted);
    
    // Estimate duration based on sets and reps
    // Assumption: Each rep takes ~3-4 seconds, plus rest time between sets
    final repDurationMinutes = (reps * 3.5) / 60; // Convert seconds to minutes
    final restTimeMinutes = 1.5; // Average rest between sets
    final totalDurationMinutes = (repDurationMinutes + restTimeMinutes) * sets;
    final durationHours = totalDurationMinutes / 60;
    
    // Calculate calories
    final calories = met * userWeightKg * durationHours;
    
    return calories;
  }
  
  /// Calculate total calories for a workout
  static double calculateWorkoutCalories({
    required List<Map<String, dynamic>> exercises,
    required double userWeightKg,
  }) {
    double totalCalories = 0;
    
    for (final exercise in exercises) {
      final name = exercise['name'] as String? ?? '';
      final muscleGroup = exercise['muscleGroup'] as String? ?? '';
      final sets = exercise['sets'] as int? ?? 0;
      
      // Get reps - could be a string like "8-10" or an int
      int reps = 0;
      final repsValue = exercise['repsPerSet'];
      
      if (repsValue is int) {
        reps = repsValue;
      } else if (repsValue is String) {
        // Parse "8-10" format, take the average
        final parts = repsValue.split('-');
        if (parts.length == 2) {
          final min = int.tryParse(parts[0].trim()) ?? 0;
          final max = int.tryParse(parts[1].trim()) ?? 0;
          reps = ((min + max) / 2).round();
        } else {
          reps = int.tryParse(repsValue) ?? 10; // Default to 10 if can't parse
        }
      } else if (repsValue is List) {
        // It's a list of reps per set - calculate average
        final repsList = repsValue.cast<int>();
        if (repsList.isNotEmpty) {
          final validReps = repsList.where((r) => r > 0).toList();
          if (validReps.isNotEmpty) {
            reps = (validReps.reduce((a, b) => a + b) / validReps.length).round();
          }
        }
      }
      
      // Get weight lifted (if available)
      double? weightLifted;
      final weights = exercise['weight'];
      
      if (weights is List && weights.isNotEmpty) {
        // Calculate average weight used
        final validWeights = weights
            .where((w) => w is num && w > 0)
            .map((w) => (w as num).toDouble())
            .toList();
        if (validWeights.isNotEmpty) {
          weightLifted = validWeights.reduce((a, b) => a + b) / validWeights.length;
        }
      } else if (weights is num) {
        weightLifted = weights.toDouble();
      }

      if (sets > 0 && reps > 0) {
        final exerciseCalories = calculateExerciseCalories(
          exerciseName: name,
          muscleGroup: muscleGroup,
          sets: sets,
          reps: reps,
          userWeightKg: userWeightKg,
          weightLifted: weightLifted,
        );
        totalCalories += exerciseCalories;
      }
    }
    
    return totalCalories;
  }
  
  /// Get MET value for an exercise
  /// MET values reference: https://sites.google.com/site/compendiumofphysicalactivities/
  static double _getMETValue(String exerciseName, String muscleGroup, double? weightLifted) {
    final lowerName = exerciseName.toLowerCase();
    final lowerMuscle = muscleGroup.toLowerCase();
    
    // Base MET values for different exercise categories
    double baseMET = 5.0; // Default moderate intensity
    
    // Compound movements (higher MET)
    if (lowerName.contains('squat') || 
        lowerName.contains('deadlift') ||
        lowerName.contains('clean') ||
        lowerName.contains('snatch')) {
      baseMET = 6.0; // Vigorous weight lifting
    }
    // Bench press and overhead press
    else if (lowerName.contains('bench') || 
             lowerName.contains('overhead press') ||
             lowerName.contains('military press')) {
      baseMET = 5.5;
    }
    // Rows and pull exercises
    else if (lowerName.contains('row') || 
             lowerName.contains('pull') ||
             lowerName.contains('chin')) {
      baseMET = 5.5;
    }
    // Leg exercises
    else if (lowerMuscle.contains('leg') || 
             lowerName.contains('lunge') ||
             lowerName.contains('leg press')) {
      baseMET = 5.5;
    }
    // Isolation exercises (lower MET)
    else if (lowerName.contains('curl') || 
             lowerName.contains('extension') ||
             lowerName.contains('raise') ||
             lowerName.contains('fly')) {
      baseMET = 4.0; // Light to moderate
    }
    // Core exercises
    else if (lowerName.contains('plank') || 
             lowerName.contains('crunch') ||
             lowerName.contains('sit-up') ||
             lowerMuscle.contains('core') ||
             lowerMuscle.contains('abs')) {
      baseMET = 4.5;
    }
    // Cardio exercises
    else if (lowerName.contains('run') || 
             lowerName.contains('sprint') ||
             lowerName.contains('jump')) {
      baseMET = 8.0; // High intensity cardio
    }
    
    // Adjust MET based on weight lifted (if available)
    // Heavier weights = higher intensity
    if (weightLifted != null && weightLifted > 0) {
      // Add up to 2.0 MET for very heavy weights
      // This is a simplified model - adjust as needed
      final weightFactor = (weightLifted / 50).clamp(0.0, 2.0);
      baseMET += weightFactor;
    }
    
    return baseMET;
  }
}
