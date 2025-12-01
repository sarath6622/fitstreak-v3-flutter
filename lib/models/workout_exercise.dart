class WorkoutExercise {
  final String id;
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
  final String? gifUrl;
  final bool isWarmup;

  WorkoutExercise({
    String? id,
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
    this.gifUrl,
    this.isWarmup = false,
  }) : id = id ?? name.toLowerCase().replaceAll(' ', '_');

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
        id: json['id'] as String?,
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
        gifUrl: json['gifUrl'] as String?,
        isWarmup: json['isWarmup'] as bool? ?? false,
      );
    } catch (e) {
      print('ERROR in WorkoutExercise.fromJson: $e');
      print('JSON data: $json');
      rethrow;
    }
  }

  String? get effectiveGifUrl {
    if (gifUrl != null) return gifUrl;
    
    // Fallback for common exercises
    final lowerName = name.toLowerCase();
    if (lowerName.contains('bench press')) return 'https://media.giphy.com/media/v1.Y2lkPTc5MGI3NjExM3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5/3o7TKSjRrfIPjeiVyM/giphy.gif';
    if (lowerName.contains('squat')) return 'https://media.giphy.com/media/v1.Y2lkPTc5MGI3NjExM3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5/l41JRsph73VokN6ik/giphy.gif';
    if (lowerName.contains('deadlift')) return 'https://media.giphy.com/media/v1.Y2lkPTc5MGI3NjExM3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5/pS6QtZCO5I0Kg/giphy.gif';
    if (lowerName.contains('push up') || lowerName.contains('push-up')) return 'https://media.giphy.com/media/v1.Y2lkPTc5MGI3NjExM3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5/3o6Zt9y2JCjs45r21i/giphy.gif';
    if (lowerName.contains('pull up') || lowerName.contains('pull-up')) return 'https://media.giphy.com/media/v1.Y2lkPTc5MGI3NjExM3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5Z3Z5/l0HlPtbGpcnqa0fja/giphy.gif';
    
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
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
      if (gifUrl != null) 'gifUrl': gifUrl,
      'isWarmup': isWarmup,
    };
  }
}
