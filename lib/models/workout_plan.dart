import 'package:cloud_firestore/cloud_firestore.dart';

class WorkoutPlan {
  final String? id;
  final String name;
  final String? description;
  final List<WorkoutExerciseDetail> exercises;
  final DateTime createdAt;
  final String? notes;

  WorkoutPlan({
    this.id,
    required this.name,
    this.description,
    required this.exercises,
    required this.createdAt,
    this.notes,
  });

  factory WorkoutPlan.fromFirestore(Map<String, dynamic> data) {
    return WorkoutPlan(
      id: data['id'],
      name: data['name'] ?? '',
      description: data['description'],
      exercises: (data['exercises'] as List<dynamic>?)
              ?.map((e) => WorkoutExerciseDetail.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      notes: data['notes'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'exercises': exercises.map((e) => e.toMap()).toList(),
      'createdAt': Timestamp.fromDate(createdAt),
      'notes': notes,
    };
  }
}

class WorkoutExerciseDetail {
  final String exerciseId;
  final String exerciseName;
  final int sets;
  final int reps;
  final double? weight;
  final String? notes;
  final bool completed;

  WorkoutExerciseDetail({
    required this.exerciseId,
    required this.exerciseName,
    required this.sets,
    required this.reps,
    this.weight,
    this.notes,
    this.completed = false,
  });

  factory WorkoutExerciseDetail.fromMap(Map<String, dynamic> data) {
    return WorkoutExerciseDetail(
      exerciseId: data['exerciseId'] ?? '',
      exerciseName: data['exerciseName'] ?? '',
      sets: data['sets'] ?? 0,
      reps: data['reps'] ?? 0,
      weight: data['weight']?.toDouble(),
      notes: data['notes'],
      completed: data['completed'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'exerciseId': exerciseId,
      'exerciseName': exerciseName,
      'sets': sets,
      'reps': reps,
      'weight': weight,
      'notes': notes,
      'completed': completed,
    };
  }

  WorkoutExerciseDetail copyWith({
    String? exerciseId,
    String? exerciseName,
    int? sets,
    int? reps,
    double? weight,
    String? notes,
    bool? completed,
  }) {
    return WorkoutExerciseDetail(
      exerciseId: exerciseId ?? this.exerciseId,
      exerciseName: exerciseName ?? this.exerciseName,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      weight: weight ?? this.weight,
      notes: notes ?? this.notes,
      completed: completed ?? this.completed,
    );
  }
}
