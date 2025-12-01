import 'dart:convert';
import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'groq_service.dart';
import 'firestore_service.dart';
import '../models/tracking_models.dart';
import '../models/muscle_summary.dart';
import '../models/workout_exercise.dart';
import 'progression_service.dart';



class WorkoutExistsException implements Exception {
  final String message;
  WorkoutExistsException(this.message);
}

class WorkoutService {
  final GroqService _groqService = GroqService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final ProgressionService _progressionService = ProgressionService();

  // Scientific recovery times in hours
  static const Map<String, int> recoveryTimes = {
    'Legs': 72,
    'Glutes': 72,
    'Chest': 72,
    'Back': 72,
    'Shoulders': 48,
    'Triceps': 48,
    'Biceps': 48,
    'Abs': 24,
    'Calves': 24,
    'Forearms': 24,
  };

  // Muscle group normalization map
  static const Map<String, String> _muscleMap = {
    'Core': 'Abs',
    'Abdominals': 'Abs',
    'Chest': 'Chest',
    'Back': 'Back',
    'Quads': 'Legs',
    'Hamstrings': 'Legs',
    'Calves': 'Calves',
    'Shoulders': 'Shoulders',
    'Biceps': 'Biceps',
    'Triceps': 'Triceps',
    'Glutes': 'Glutes',
  };

  // Volume thresholds per muscle group
  static const Map<String, Map<String, int>> _volumeThresholds = {
    'Chest': {'medium': 1000, 'high': 2500},
    'Back': {'medium': 1000, 'high': 2500},
    'Legs': {'medium': 1500, 'high': 3500},
    'Shoulders': {'medium': 800, 'high': 2000},
    'Biceps': {'medium': 400, 'high': 1000},
    'Triceps': {'medium': 400, 'high': 1000},
    'Abs': {'medium': 300, 'high': 800},
    'Calves': {'medium': 400, 'high': 1000},
    'Glutes': {'medium': 1000, 'high': 2500},
  };

  // Minimum volume thresholds to trigger recovery status
  static const Map<String, int> _minRecoveryVolume = {
    'Chest': 300,
    'Back': 300,
    'Legs': 500,
    'Shoulders': 200,
    'Biceps': 100,
    'Triceps': 100,
    'Abs': 100,
    'Calves': 100,
    'Glutes': 300,
  };

  static const List<String> _majorMuscleGroups = [
    'Chest',
    'Back',
    'Legs',
    'Shoulders',
    'Biceps',
    'Triceps',
    'Abs',
    'Calves',
    'Glutes',
  ];

  // Cache for all exercises
  List<QueryDocumentSnapshot> _allExercises = [];

  /// Fetch and cache all exercises from Firestore (Global + User specific)
  Future<void> _fetchAndCacheExercises(String userId) async {
    if (_allExercises.isNotEmpty) return;
    try {
      final globalExercises = await _firestoreService.getAllExercises();
      final userExercises = await _firestoreService.getUserExercises(userId);
      
      _allExercises = [...globalExercises, ...userExercises];
      
      print('DEBUG: Fetched ${_allExercises.length} exercises (Global: ${globalExercises.length}, User: ${userExercises.length})');
    } catch (e) {
      log('Error fetching exercises: $e');
      // Fallback to empty list, will handle gracefully
    }
  }

  /// Get exercises filtered by muscle group
  Future<List<WorkoutExercise>> getExercisesByMuscleGroup(String userId, String muscleGroup) async {
    await _fetchAndCacheExercises(userId);
    
    final normalizedTarget = _muscleMap[muscleGroup] ?? muscleGroup;
    
    return _allExercises.where((doc) {
      final data = doc.data() as Map<String, dynamic>;
      final mg = data['muscleGroup'] as String?;
      if (mg == null) return false;
      
      final normalizedMg = _muscleMap[mg] ?? mg;
      return normalizedMg == normalizedTarget;
    }).map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      
      // Helper to safely convert to List<String>
      List<String> toStringList(dynamic value) {
        if (value == null) return [];
        if (value is List) return value.cast<String>();
        if (value is String) return [value];
        return [];
      }

      return WorkoutExercise(
        name: data['name'] as String,
        muscleGroup: data['muscleGroup'] as String,
        subGroup: data['subGroup'] as String? ?? '',
        equipment: toStringList(data['equipment']),
        movementType: data['movementType'] as String? ?? '',
        difficulty: data['difficulty'] as String? ?? '',
        secondaryMuscleGroups: toStringList(data['secondaryMuscleGroups']),
        sets: 3, // Default
        reps: '8-12', // Default
      );
    }).toList();
  }


  /// Analyze muscle recovery status
  Future<List<MuscleSummary>> analyzeMuscles(String userId) async {
    try {
      // Get last 30 workouts
      final workoutsRef = _firestore
          .collection('users')
          .doc(userId)
          .collection('workouts')
          .orderBy(FieldPath.documentId, descending: true)
          .limit(30);

      final snapshot = await workoutsRef.get();

      final today = DateTime.now();
      final todayMidnight = DateTime(today.year, today.month, today.day);

      // Initialize muscle group data
      final Map<String, Map<String, dynamic>> muscleData = {};
      for (final muscle in _majorMuscleGroups) {
        muscleData[muscle] = {
          'lastTrained': 'Never',
          'daysAgo': double.infinity,
          'totalVolume': 0.0,
        };
      }

      // Process workout history
      for (final doc in snapshot.docs) {
        final date = doc.id; // Format: YYYY-MM-DD
        final data = doc.data();
        final exercises = data['exercises'] as List<dynamic>?;

        if (exercises == null) continue;

        final workoutDate = DateTime.parse(date);
        final workoutMidnight = DateTime(workoutDate.year, workoutDate.month, workoutDate.day);
        final daysAgo = todayMidnight.difference(workoutMidnight).inDays;

        // Aggregate volume per muscle for this workout
        final Map<String, double> workoutVolumes = {};

        for (final exercise in exercises) {
          final muscleGroup = exercise['muscleGroup'] as String?;
          if (muscleGroup == null) continue;

          final normalizedGroup = _muscleMap[muscleGroup] ?? muscleGroup;
          if (!_majorMuscleGroups.contains(normalizedGroup)) continue;

          final repsPerSet = (exercise['repsPerSet'] as List<dynamic>?)?.map((e) => (e as num).toInt()).toList() ?? [];
          final weight = (exercise['weight'] as List<dynamic>?)?.map((e) => (e as num)).toList() ?? [];

          // Calculate volume
          double exerciseVolume = 0;
          for (int i = 0; i < repsPerSet.length; i++) {
            final reps = repsPerSet[i];
            final w = i < weight.length ? weight[i].toDouble() : 0.0;
            exerciseVolume += reps * w;
          }

          workoutVolumes[normalizedGroup] = (workoutVolumes[normalizedGroup] ?? 0) + exerciseVolume;
        }

        // Update muscle data based on aggregated volume
        workoutVolumes.forEach((muscle, volume) {
          final existing = muscleData[muscle]!;

          // Always accumulate total volume (for intensity calculation)
          existing['totalVolume'] = (existing['totalVolume'] as double) + volume;

          // Only mark as "trained" (for recovery) if volume exceeds threshold
          final threshold = _minRecoveryVolume[muscle] ?? 150;
          if (volume >= threshold) {
            if (daysAgo < existing['daysAgo']) {
              existing['lastTrained'] = date;
              existing['daysAgo'] = daysAgo;
            }
          }
        });
      }

      // Generate summary with intensity
      final List<MuscleSummary> summary = [];
      for (final muscle in _majorMuscleGroups) {
        final data = muscleData[muscle]!;
        final thresholds = _volumeThresholds[muscle] ?? {'medium': 500, 'high': 1500};
        final totalVolume = data['totalVolume'] as double;

        String intensity = 'low';
        if (totalVolume >= thresholds['high']!) {
          intensity = 'high';
        } else if (totalVolume >= thresholds['medium']!) {
          intensity = 'medium';
        }

        final daysAgo = data['daysAgo'] == double.infinity ? 7 : (data['daysAgo'] as num).toInt();

        summary.add(MuscleSummary(
          muscleGroup: muscle,
          lastTrained: data['lastTrained'] as String,
          daysAgo: daysAgo,
          intensity: intensity,
          totalVolume: totalVolume,
        ));
      }

      return summary;
    } catch (e) {
      throw Exception('Error analyzing muscles: $e');
    }
  }

  /// Generate workout using Groq AI
  Future<List<WorkoutExercise>> generateWorkout({
    required String userId,
    required List<String> muscleGroups,
    String duration = '60 min',
  }) async {
    try {
      // Ensure exercises are loaded
      await _fetchAndCacheExercises(userId);

      // Get last 7 workouts for context
      final workoutsRef = _firestore
          .collection('users')
          .doc(userId)
          .collection('workouts')
          .orderBy(FieldPath.documentId, descending: true)
          .limit(7);

      final snapshot = await workoutsRef.get();

      // Build workout summary
      final List<String> workoutSummary = [];
      int index = 1;
      for (final doc in snapshot.docs) {
        final date = doc.id;
        final data = doc.data();
        final exercises = data['exercises'] as List<dynamic>?;

        if (exercises != null && exercises.isNotEmpty) {
          final firstEx = exercises[0];
          final muscleGroup = firstEx['muscleGroup'] ?? 'Unknown';
          final sets = firstEx['sets'] ?? 0;
          final weight = firstEx['weight'] as List<dynamic>?;
          final weightStr = weight?.join(',') ?? '0';

          workoutSummary.add(
            '$index) $date – $muscleGroup – $sets sets – ${weightStr}kg',
          );
          index++;
        }
      }

      // Filter exercises for selected muscles
      final List<String> exerciseList = [];
      
      // Normalize selected muscle groups for comparison
      final selectedNormalized = muscleGroups.map((m) => m.toLowerCase()).toSet();

      for (final doc in _allExercises) {
        final data = doc.data() as Map<String, dynamic>;
        final name = data['name'] as String?;
        final muscleGroup = data['muscleGroup'] as String?;

        if (name != null && muscleGroup != null) {
          // Check if this exercise belongs to one of the selected muscle groups
          if (selectedNormalized.contains(muscleGroup.toLowerCase())) {
            exerciseList.add(name);
          }
        }
      }

      // If no exercises found in DB for these muscles, fallback or warn
      if (exerciseList.isEmpty) {
        print('DEBUG: Warning: No exercises found in DB for ${muscleGroups.join(', ')}');
      } else {
        print('DEBUG: Found ${exerciseList.length} exercises for ${muscleGroups.join(', ')}: $exerciseList');
      }

      // Calculate Progression Targets for Main Lifts
      final List<ProgressionTarget> progressionTargets = [];
      
      for (final muscle in muscleGroups) {
        final mainLift = _progressionService.getMainLiftForMuscle(muscle);
        if (mainLift != null) {
          // Check if this main lift is available in the exercise list
          // (Simple check to ensure we don't suggest something the user doesn't have access to)
          final hasExercise = exerciseList.any((e) => e.toLowerCase() == mainLift.toLowerCase());
          
          if (hasExercise) {
            final history = await getExerciseHistory(userId, mainLift);
            final target = _progressionService.calculateProgression(mainLift, history);
            if (target != null) {
              progressionTargets.add(target);
            }
          }
        }
      }

      String progressionContext = '';
      if (progressionTargets.isNotEmpty) {
        progressionContext = '''
## MANDATORY PROGRESSION TARGETS:
The following exercises MUST be included in the workout with the EXACT specified weight and reps. These are scientifically calculated for progressive overload.
${progressionTargets.map((t) => '- ${t.exerciseName}: ${t.targetSets} sets of ${t.targetReps} reps @ ${t.targetWeight}kg. (Reason: ${t.reasoning})').join('\n')}

IMPORTANT: You must prioritize these exercises first in the workout order.
''';
        print('DEBUG: Calculated ${progressionTargets.length} progression targets');
      }

      // Build prompt
      final prompt = '''
You are a virtual fitness coach.
Here are the user's last 7 workouts:

${workoutSummary.join('\n')}

Task:
Suggest a personalized workout plan for TODAY focused ONLY on the muscle group(s): "${muscleGroups.join(', ')}".
The workout must last for AT LEAST $duration minutes in total and the suggestions of the workouts should only be from this list:
${exerciseList.join(', ')}

$progressionContext

---

## Rules:
- **WARMUP IS CRITICAL**: You MUST start the workout with 1-2 specific dynamic warmup exercises for the selected muscle groups (e.g., 'Shoulder Rotations' for Shoulders, 'Bodyweight Squats' for Legs, 'Cat-Cow' for Back). Set "isWarmup": true for these.
- Do not repeat the same muscle group as the most recent workout if it is NOT one of the selected muscle groups.
- Suggest realistic sets & reps based on user's logged history (progressive overload, realistic progression).
- Always enrich exercises with metadata.
- Make sure the workout duration is AT LEAST $duration minutes.
- Assume each set takes ~90 seconds (including rest) unless otherwise noted.
- Adjust number of exercises, sets, and reps to hit the duration:
  - ≤45 min → fewer exercises, focus on compounds, moderate sets.
  - ~60 min → 5–7 exercises, balanced compound + isolation.
  - ~90–120 min → more exercises, higher volume, accessory/isolation included.
- If the plan is too short, increase sets/exercises.
- If the plan is too long, reduce sets/exercises.
- For heavy compound lifts (Squat, Bench, Deadlift, Overhead Press), add a note: "Perform 1-2 light warmup sets before working sets."

Output Format:
Return ONLY valid JSON, an array of exercises.
Each exercise must have the following fields:
{
  "name": string,
  "muscleGroup": string,
  "subGroup": string,
  "equipment": string[],
  "movementType": string,
  "difficulty": string,
  "secondaryMuscleGroups": string[],
  "sets": number,
  "reps": string,
  "notes": string (optional),
  "isWarmup": boolean (true for the specific warmup exercises at the start)
}

No text outside JSON.
''';

      // Call Groq API
      final response = await _groqService.generateWorkoutRecommendation(prompt: prompt);

      // Debug: Log the AI response
      print('DEBUG: AI Response (first 500 chars): ${response.substring(0, response.length > 500 ? 500 : response.length)}');

      // Parse JSON response
      final jsonResponse = json.decode(response) as List<dynamic>;
      
      // Debug: Log first exercise structure
      if (jsonResponse.isNotEmpty) {
        print('DEBUG: First exercise data: ${jsonResponse[0]}');
      }
      
      final List<WorkoutExercise> exercises = jsonResponse
          .map((item) => WorkoutExercise.fromJson(item as Map<String, dynamic>))
          .toList();

      return exercises;
    } catch (e) {
      print('DEBUG: Error in generateWorkout: $e');
      throw Exception('Error generating workout: $e');
    }
  }

  /// Get workout history
  Future<List<Map<String, dynamic>>> getWorkoutHistory(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('workouts')
          .orderBy(FieldPath.documentId, descending: true)
          .limit(20)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        final exercises = data['exercises'] as List<dynamic>? ?? [];
        
        // Calculate volume
        double volume = 0;
        for (final ex in exercises) {
          final repsPerSet = (ex['repsPerSet'] as List<dynamic>?)?.map((e) => (e as num).toInt()).toList() ?? [];
          final weight = (ex['weight'] as List<dynamic>?)?.map((e) => (e as num)).toList() ?? [];
          
          for (int i = 0; i < repsPerSet.length; i++) {
            final w = i < weight.length ? weight[i].toDouble() : 0.0;
            volume += repsPerSet[i] * w;
          }
        }

        return {
          'date': doc.id,
          'muscleGroups': data['muscleGroups'] ?? [],
          'volume': volume,
          'exercises': exercises.length,
        };
      }).toList();
    } catch (e) {
      throw Exception('Error fetching history: $e');
    }
  }

  /// Get weekly stats for charts
  Future<Map<String, dynamic>> getWeeklyStats(String userId) async {
    try {
      final now = DateTime.now();
      final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
      
      // Get last 4 weeks of data for trends
      final startOfPeriod = startOfWeek.subtract(const Duration(days: 21));
      
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('workouts')
          .where(FieldPath.documentId, isGreaterThanOrEqualTo: startOfPeriod.toIso8601String().split('T')[0])
          .get();

      // Process data
      final Map<int, int> weeklyFrequency = {}; // Week offset -> count
      final Map<int, double> weeklyVolume = {}; // Week offset -> volume
      
      for (final doc in snapshot.docs) {
        final date = DateTime.parse(doc.id);
        final diff = date.difference(startOfWeek).inDays;
        final weekOffset = (diff / 7).floor(); // 0 = current week, -1 = last week, etc.
        
        if (weekOffset > 0) continue; // Future dates?
        
        weeklyFrequency[weekOffset] = (weeklyFrequency[weekOffset] ?? 0) + 1;
        
        // Calculate volume
        final data = doc.data();
        final exercises = data['exercises'] as List<dynamic>? ?? [];
        double volume = 0;
        for (final ex in exercises) {
          final repsPerSet = (ex['repsPerSet'] as List<dynamic>?)?.map((e) => (e as num).toInt()).toList() ?? [];
          final weight = (ex['weight'] as List<dynamic>?)?.map((e) => (e as num)).toList() ?? [];
          for (int i = 0; i < repsPerSet.length; i++) {
            final w = i < weight.length ? weight[i].toDouble() : 0.0;
            volume += repsPerSet[i] * w;
          }
        }
        weeklyVolume[weekOffset] = (weeklyVolume[weekOffset] ?? 0) + volume;
      }

      return {
        'frequency': weeklyFrequency,
        'volume': weeklyVolume,
      };
    } catch (e) {
      throw Exception('Error fetching stats: $e');
    }
  }

  final FirestoreService _firestoreService = FirestoreService();

  /// Get history for a specific exercise over the last 6 months
  Future<List<WorkoutHistory>> getExerciseHistory(String userId, String exerciseName) async {
    try {
      final now = DateTime.now();
      final sixMonthsAgo = now.subtract(const Duration(days: 180));
      final dateStr = sixMonthsAgo.toIso8601String().split('T')[0];

      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('workouts')
          .where(FieldPath.documentId, isGreaterThanOrEqualTo: dateStr)
          .orderBy(FieldPath.documentId, descending: true)
          .get();

      final List<WorkoutHistory> history = [];

      for (final doc in snapshot.docs) {
        final data = doc.data();
        final exercises = data['exercises'] as List<dynamic>?;
        if (exercises == null) continue;

        // Find the specific exercise
        final exerciseData = exercises.firstWhere(
          (e) => (e['name'] as String).toLowerCase() == exerciseName.toLowerCase(),
          orElse: () => null,
        );

        if (exerciseData != null) {
          final date = DateTime.parse(doc.id);
          final sets = <SetData>[];
          
          final repsList = (exerciseData['repsPerSet'] as List<dynamic>?)?.map((e) => (e as num).toInt()).toList() ?? [];
          final weightList = (exerciseData['weight'] as List<dynamic>?)?.map((e) => (e as num).toDouble()).toList() ?? [];
          
          double totalVolume = 0;

          for (int i = 0; i < repsList.length; i++) {
            final reps = repsList[i];
            final weight = i < weightList.length ? weightList[i] : 0.0;
            
            if (reps > 0) {
              sets.add(SetData(
                setNumber: i + 1,
                weight: weight,
                reps: reps,
                timestamp: date,
                isPR: false, // We'd need to calculate this relative to history, skipping for now
              ));
              
              totalVolume += reps * weight;
            }
          }

          if (sets.isNotEmpty) {
            history.add(WorkoutHistory(
              date: date,
              sets: sets,
              totalVolume: totalVolume,
              hasPR: false,
            ));
          }
        }
      }

      return history;
    } catch (e) {
      log('Error fetching exercise history: $e');
      return [];
    }
  }

  /// Save workout plan to Firestore
  Future<void> saveWorkout({
    required String userId,
    required List<String> muscleGroups,
    required List<WorkoutExercise> workoutPlan,
    bool overwrite = false,
  }) async {
    try {
      final today = DateTime.now();
      final dateStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

      // Check if a LOGGED workout already exists
      final existingWorkout = await _firestoreService.getWorkoutByDate(userId, dateStr);

      if (existingWorkout != null && !overwrite) {
        throw WorkoutExistsException('Workout already exists for today');
      }

      // Convert exercises to Firestore format
      final exercises = workoutPlan.map((ex) => ex.toJson()).toList();

      // Save as a PLAN
      await _firestoreService.saveWorkoutPlan(
        userId,
        dateStr,
        {
          'date': dateStr,
          'muscleGroups': muscleGroups,
          'exercises': exercises,
          'createdAt': FieldValue.serverTimestamp(),
          'isPlan': true, // Flag to distinguish
        },
      );
    } catch (e) {
      if (e is WorkoutExistsException) rethrow;
      throw Exception('Error saving workout plan: $e');
    }
  }
}
