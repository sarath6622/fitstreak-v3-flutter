class WorkoutExercise {
  final String name;
  final String muscleGroup;
  final String subGroup;
  final List<String> equipment;
  final String movementType;
  final String difficulty;
  final List<String> secondaryMuscleGroups;
  final int sets;
  final String reps;
  final String? notes;

  WorkoutExercise({
    required this.name,
    required this.muscleGroup,
    required this.subGroup,
    required this.equipment,
    required this.movementType,
    required this.difficulty,
    required this.secondaryMuscleGroups,
    required this.sets,
    required this.reps,
    this.notes,
  });

  factory WorkoutExercise.fromJson(Map<String, dynamic> json) {
    try {
      // Helper to safely convert to List<String>
      List<String> toStringList(dynamic value) {
        if (value == null) return [];
        if (value is List) return value.cast<String>();
        if (value is String) return [value];
        return [];
      }

      return WorkoutExercise(
        name: json['name'] as String,
        muscleGroup: json['muscleGroup'] as String,
        subGroup: json['subGroup'] as String? ?? '',
        equipment: toStringList(json['equipment']),
        movementType: json['movementType'] as String? ?? '',
        difficulty: json['difficulty'] as String? ?? '',
        secondaryMuscleGroups: toStringList(json['secondaryMuscleGroups']),
        sets: json['sets'] as int,
        reps: json['reps'] as String,
        notes: json['notes'] as String?,
      );
    } catch (e) {
      print('ERROR in WorkoutExercise.fromJson: $e');
      print('JSON data: $json');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'muscleGroup': muscleGroup,
      'subGroup': subGroup,
      'equipment': equipment,
      'movementType': movementType,
      'difficulty': difficulty,
      'secondaryMuscleGroups': secondaryMuscleGroups,
      'sets': sets,
      'repsPerSet': reps,
      if (notes != null) 'notes': notes,
    };
  }
}
