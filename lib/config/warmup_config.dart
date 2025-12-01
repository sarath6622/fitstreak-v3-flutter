/// Configuration for mandatory daily warmup exercises
class WarmupConfig {
  // Warmup exercise definitions
  static const String pushupName = 'Push-ups';
  static const String pullupName = 'Pull-ups';
  
  // Default sets and reps
  static const int pushupSets = 3;
  static const String pushupReps = '10-12';
  static const int pullupSets = 3;
  static const String pullupReps = '8-10';
  
  // Firestore key for user preference
  static const String settingsKey = 'requireMandatoryWarmup';
  
  /// Get the list of mandatory warmup exercises as data maps
  static List<Map<String, dynamic>> getWarmupExercisesData() {
    return [
      {
        'id': 'warmup_pushups',
        'name': pushupName,
        'muscleGroup': 'Chest',
        'subGroup': 'Upper Chest',
        'equipment': ['Bodyweight'],
        'movementType': 'Push',
        'difficulty': 'Beginner',
        'secondaryMuscleGroups': ['Triceps', 'Shoulders'],
        'primaryMuscleGroup': 'Chest',
        'sets': pushupSets,
        'reps': pushupReps,
        'repsRange': pushupReps,
        'isWarmup': true,
        'gifUrl': 'https://media.giphy.com/media/v1.Y2lkPTc5MGI3NjExM3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5/3o6Zt9y2JCjs45r21i/giphy.gif',
        'notes': '⚡ Daily warmup - complete before main workout',
        'instructions': 'Keep your body straight, lower yourself until chest nearly touches the ground, then push back up.',
      },
      {
        'id': 'warmup_pullups',
        'name': pullupName,
        'muscleGroup': 'Back',
        'subGroup': 'Lats',
        'equipment': ['Pull-up Bar'],
        'movementType': 'Pull',
        'difficulty': 'Intermediate',
        'secondaryMuscleGroups': ['Biceps', 'Forearms'],
        'primaryMuscleGroup': 'Back',
        'sets': pullupSets,
        'reps': pullupReps,
        'repsRange': pullupReps,
        'isWarmup': true,
        'gifUrl': 'https://media.giphy.com/media/v1.Y2lkPTc5MGI3NjExM3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5/l0HlPtbGpcnqa0fja/giphy.gif',
        'notes': '⚡ Daily warmup - complete before main workout',
        'instructions': 'Hang from the bar with arms fully extended, pull yourself up until chin is over the bar, then lower back down.',
      },
    ];
  }
}
