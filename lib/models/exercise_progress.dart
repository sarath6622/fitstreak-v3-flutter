import '../models/tracking_models.dart';

enum ExerciseState {
  notStarted,
  inProgress,
  completed,
}

class ExerciseProgress {
  final String exerciseId;
  final int targetSets;
  List<SetData> completedSets;

  ExerciseProgress({
    required this.exerciseId,
    required this.targetSets,
    List<SetData>? completedSets,
  }) : completedSets = completedSets ?? [];

  // Get current state based on completed sets
  ExerciseState get state {
    if (completedSets.isEmpty) return ExerciseState.notStarted;
    if (completedSets.length < targetSets) return ExerciseState.inProgress;
    return ExerciseState.completed;
  }

  // Get number of completed sets
  int get completedCount => completedSets.length;

  // Get total volume for this exercise
  double get totalVolume {
    return completedSets.fold(0.0, (sum, set) => sum + (set.weight * set.reps));
  }

  // Get progress percentage (0.0 to 1.0)
  double get progressPercentage {
    if (targetSets == 0) return 0.0;
    return (completedCount / targetSets).clamp(0.0, 1.0);
  }

  // Add a completed set
  void addSet(SetData set) {
    completedSets.add(set);
  }

  // Get the last completed set (for displaying recent performance)
  SetData? get lastSet {
    return completedSets.isEmpty ? null : completedSets.last;
  }

  // Check if exercise is completed
  bool get isCompleted => state == ExerciseState.completed;

  // Check if exercise is in progress
  bool get isInProgress => state == ExerciseState.inProgress;

  // Check if exercise is not started
  bool get isNotStarted => state == ExerciseState.notStarted;

  // Get formatted summary for display
  String getSummary() {
    if (completedSets.isEmpty) return 'Not started';
    
    final weights = completedSets.map((s) => '${s.weight}kg').join(', ');
    final reps = completedSets.map((s) => s.reps).join(', ');
    return '$weights × $reps reps';
  }

  // Create a copy with optional modifications
  ExerciseProgress copyWith({
    String? exerciseId,
    int? targetSets,
    List<SetData>? completedSets,
  }) {
    return ExerciseProgress(
      exerciseId: exerciseId ?? this.exerciseId,
      targetSets: targetSets ?? this.targetSets,
      completedSets: completedSets ?? List.from(this.completedSets),
    );
  }
}
