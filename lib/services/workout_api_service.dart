import 'dart:convert';
import 'package:http/http.dart' as http;

/// Service to interact with Next.js backend APIs for workout generation
class WorkoutApiService {
  // TODO: Update this to your Next.js deployment URL in production
  static const String baseUrl = 'http://localhost:3000';

  /// Analyze user's muscle training history
  /// Returns list of muscle groups with last trained date and intensity
  Future<List<MuscleSummary>> analyzeMuscles(String userId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/analyze-muscles'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'userId': userId}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final summary = data['summary'];

        // Handle both string and object responses
        final summaryList = summary is String
            ? json.decode(summary) as List<dynamic>
            : summary as List<dynamic>;

        return summaryList
            .map((item) => MuscleSummary.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to analyze muscles: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error analyzing muscles: $e');
    }
  }

  /// Generate workout plan using Groq AI
  /// Returns list of exercises with sets, reps, and details
  Future<List<WorkoutExercise>> generateWorkout({
    required String userId,
    required List<String> muscleGroups,
    String duration = '60 min',
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/recommend'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'userId': userId,
          'muscleGroups': muscleGroups,
          'duration': duration,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final recommendation = data['recommendation'];

        // Handle both string and object responses
        final exerciseList = recommendation is String
            ? json.decode(recommendation) as List<dynamic>
            : recommendation as List<dynamic>;

        return exerciseList
            .map((item) => WorkoutExercise.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to generate workout: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error generating workout: $e');
    }
  }

  /// Save generated workout plan to Firestore
  Future<void> saveWorkout({
    required String userId,
    required List<String> muscleGroups,
    required List<WorkoutExercise> workoutPlan,
    bool overwrite = false,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/save-workout'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'userId': userId,
          'muscleGroups': muscleGroups,
          'workoutPlan': workoutPlan.map((e) => e.toJson()).toList(),
          'overwrite': overwrite,
        }),
      );

      if (response.statusCode == 200) {
        return;
      } else if (response.statusCode == 409) {
        // Workout already exists - need user confirmation to overwrite
        throw WorkoutExistsException('A workout plan already exists for today');
      } else {
        throw Exception('Failed to save workout: ${response.statusCode}');
      }
    } catch (e) {
      if (e is WorkoutExistsException) rethrow;
      throw Exception('Error saving workout: $e');
    }
  }
}

/// Exception thrown when a workout already exists and overwrite is false
class WorkoutExistsException implements Exception {
  final String message;
  WorkoutExistsException(this.message);

  @override
  String toString() => message;
}

/// Muscle group summary with last trained info
class MuscleSummary {
  final String muscleGroup;
  final String lastTrained;
  final int daysAgo;
  final String? intensity;

  MuscleSummary({
    required this.muscleGroup,
    required this.lastTrained,
    required this.daysAgo,
    this.intensity,
  });

  factory MuscleSummary.fromJson(Map<String, dynamic> json) {
    return MuscleSummary(
      muscleGroup: json['muscleGroup'] ?? '',
      lastTrained: json['lastTrained'] ?? '',
      daysAgo: json['daysAgo'] ?? 0,
      intensity: json['intensity'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'muscleGroup': muscleGroup,
      'lastTrained': lastTrained,
      'daysAgo': daysAgo,
      'intensity': intensity,
    };
  }
}

/// Workout exercise with all metadata
class WorkoutExercise {
  final String name;
  final String muscleGroup;
  final String? subGroup;
  final List<String> equipment;
  final String? movementType;
  final String? difficulty;
  final List<String> secondaryMuscleGroups;
  final int sets;
  final String reps;
  final String? notes;
  final String? exerciseId;

  WorkoutExercise({
    required this.name,
    required this.muscleGroup,
    this.subGroup,
    this.equipment = const [],
    this.movementType,
    this.difficulty,
    this.secondaryMuscleGroups = const [],
    required this.sets,
    required this.reps,
    this.notes,
    this.exerciseId,
  });

  factory WorkoutExercise.fromJson(Map<String, dynamic> json) {
    return WorkoutExercise(
      name: json['name'] ?? '',
      muscleGroup: json['muscleGroup'] ?? '',
      subGroup: json['subGroup'],
      equipment: (json['equipment'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      movementType: json['movementType'],
      difficulty: json['difficulty'],
      secondaryMuscleGroups: (json['secondaryMuscleGroups'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      sets: json['sets'] ?? 0,
      reps: json['reps']?.toString() ?? '0',
      notes: json['notes'],
      exerciseId: json['exerciseId'],
    );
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
      'reps': reps,
      'notes': notes,
      'exerciseId': exerciseId,
    };
  }
}
