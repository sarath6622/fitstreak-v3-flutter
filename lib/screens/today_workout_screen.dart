import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import '../services/firestore_service.dart';
import '../services/workout_service.dart';
import '../services/calorie_service.dart';
import '../services/user_profile_service.dart';
import '../models/workout_exercise.dart';
import '../models/tracking_models.dart';
import '../models/exercise_progress.dart';
import '../widgets/workout_stats_header.dart';
import '../widgets/exercise_card.dart';
import '../widgets/skeleton_loader.dart';
import 'exercise_tracking_screen.dart';

part '_add_exercise_modal.dart';

class TodayWorkoutScreen extends StatefulWidget {
  const TodayWorkoutScreen({super.key});

  @override
  State<TodayWorkoutScreen> createState() => _TodayWorkoutScreenState();
}

class _TodayWorkoutScreenState extends State<TodayWorkoutScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final UserProfileService _profileService = UserProfileService();

  Map<String, dynamic>? _todayWorkout;
  Map<String, dynamic>? _lastWorkout;
  bool _isLoading = true;
  String? _error;
  DateTime? _workoutStartTime;
  Timer? _workoutTimer;
  int _elapsedSeconds = 0;
  double? _userWeightKg;
  double _totalCalories = 0;

  // New: Track progress by exercise ID
  Map<String, ExerciseProgress> _exerciseProgress = {};
  List<WorkoutExercise> _exercises = [];

  @override
  void initState() {
    super.initState();
    _loadTodayWorkout();
  }

  @override
  void dispose() {
    _workoutTimer?.cancel();
    super.dispose();
  }

  void _startWorkoutTimer() {
    if (_workoutStartTime == null) return;
    
    _workoutTimer?.cancel();
    _workoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted && _workoutStartTime != null) {
        setState(() {
          _elapsedSeconds = DateTime.now().difference(_workoutStartTime!).inSeconds;
        });
      }
    });
  }

  Future<void> _loadTodayWorkout() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final today = DateTime.now();
      final dateStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

      // 1. Try to load the PLAN first (Source of Truth for exercises)
      Map<String, dynamic>? workout;
      final plan = await _firestoreService.getWorkoutPlan(user.uid, dateStr);
      
      if (plan != null) {
        workout = plan;
        
        // 2. Check if there's also a LOGGED workout (for progress)
        final logged = await _firestoreService.getWorkoutByDate(user.uid, dateStr);
        if (logged != null) {
          log('Found both Plan and Logged workout. Merging progress.');
          // We use the Plan's exercises as the source of truth for the structure,
          // but we'll look up progress from the Logged workout.
        }
      } else {
        // 3. Fallback to Logged workout if no Plan exists
        workout = await _firestoreService.getWorkoutByDate(user.uid, dateStr);
      }

      // Get last workout for suggestions
      final yesterday = today.subtract(const Duration(days: 5));
      final lastDateStr = '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';
      final lastWorkout = await _firestoreService.getWorkoutByDate(user.uid, lastDateStr);

      if (workout != null) {
        final exercisesData = workout['exercises'] as List<dynamic>?;
        
        // If we have a logged workout, we need its exercises to map progress
        final loggedWorkout = await _firestoreService.getWorkoutByDate(user.uid, dateStr);
        final loggedExercises = loggedWorkout?['exercises'] as List<dynamic>?;

        if (exercisesData != null) {
          _exercises = exercisesData.map((e) {
            // Helper to safely convert to List<String>
            List<String> toStringList(dynamic value) {
              if (value == null) return [];
              if (value is List) return value.cast<String>();
              if (value is String) return [value];
              return [];
            }

            return WorkoutExercise(
              name: e['name'] as String,
              muscleGroup: e['muscleGroup'] as String,
              subGroup: e['subGroup'] as String? ?? '',
              equipment: toStringList(e['equipment']),
              movementType: e['movementType'] as String? ?? '',
              difficulty: e['difficulty'] as String? ?? '',
              secondaryMuscleGroups: toStringList(e['secondaryMuscleGroups']),
              sets: e['sets'] as int? ?? 3,
              reps: e['repsPerSet'] is List 
                  ? (e['repsPerSet'] as List).first.toString()
                  : (e['repsPerSet'] as String? ?? '8-12'),
            );
          }).toList() as List<WorkoutExercise>;

          // Check for EXTRA exercises in logged workout that aren't in the plan
          if (loggedExercises != null) {
            for (final loggedEx in loggedExercises) {
              final name = loggedEx['name'] as String;
              final exists = _exercises.any((e) => e.name == name);
              
              if (!exists) {
                // Helper to safely convert to List<String>
                List<String> toStringList(dynamic value) {
                  if (value == null) return [];
                  if (value is List) return value.cast<String>();
                  if (value is String) return [value];
                  return [];
                }

                // This is an added exercise! Append it.
                _exercises.add(WorkoutExercise(
                  name: name,
                  muscleGroup: loggedEx['muscleGroup'] as String? ?? '',
                  subGroup: loggedEx['subGroup'] as String? ?? '',
                  equipment: toStringList(loggedEx['equipment']),
                  movementType: loggedEx['movementType'] as String? ?? '',
                  difficulty: loggedEx['difficulty'] as String? ?? '',
                  secondaryMuscleGroups: toStringList(loggedEx['secondaryMuscleGroups']),
                  sets: loggedEx['sets'] as int? ?? 3,
                  reps: loggedEx['repsPerSet'] is List 
                      ? (loggedEx['repsPerSet'] as List).first.toString()
                      : (loggedEx['repsPerSet'] as String? ?? '8-12'),
                ));
              }
            }
          }

          // Initialize progress tracking
          for (int i = 0; i < _exercises.length; i++) {
            final exercise = _exercises[i];
            // Source of truth for structure is the Plan (exercisesData)
            // But for progress, we check the Logged workout (loggedExercises)
            
            final exerciseId = '${exercise.name}_$i'; // Use name + index as ID

            // Default: check the current workout object (which is Plan)
            var targetExerciseData = (i < exercisesData.length) 
                ? exercisesData[i] 
                : <String, dynamic>{};
            
            // Override: If we have logged data for this exercise, use it!
            if (loggedExercises != null) {
              // Try to find matching exercise in logged data
              // We match by name. Index might differ if plan changed, but usually it's stable.
              final loggedMatch = loggedExercises.firstWhere(
                (e) => e['name'] == exercise.name,
                orElse: () => null,
              );
              
              if (loggedMatch != null) {
                targetExerciseData = loggedMatch;
              }
            }

            // Check for saved progress
            final savedWeights = (targetExerciseData['weight'] as List<dynamic>?)
                ?.map((e) => (e as num).toDouble())
                .toList();
            final savedReps = targetExerciseData['repsPerSet'] is List 
                ? (targetExerciseData['repsPerSet'] as List<dynamic>).map((e) => (e as num).toInt()).toList()
                : null;

            List<SetData> completedSets = [];
            if (savedWeights != null && savedWeights.isNotEmpty) {
              for (int j = 0; j < savedWeights.length; j++) {
                // Check reps instead of weight to support bodyweight exercises (weight = 0)
                if (savedReps != null && j < savedReps.length && savedReps[j] > 0) {
                  completedSets.add(SetData(
                    setNumber: j + 1,
                    weight: savedWeights[j],
                    reps: savedReps[j],
                    timestamp: DateTime.now(),
                  ));
                }
              }
            }

            _exerciseProgress[exerciseId] = ExerciseProgress(
              exerciseId: exerciseId,
              targetSets: exercise.sets,
              completedSets: completedSets,
            );
          }
        }
        
        // Load calories from logged workout if available
        if (loggedWorkout != null) {
          final savedCalories = loggedWorkout['calories'];
          if (savedCalories is num) {
            _totalCalories = savedCalories.toDouble();
          }
        }
        // Restore start time if available
        if (loggedWorkout != null && loggedWorkout['startedAt'] != null) {
          _workoutStartTime = DateTime.parse(loggedWorkout['startedAt']);
          _startWorkoutTimer();
        }
      }

      setState(() {
        _todayWorkout = workout;
        _lastWorkout = lastWorkout;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  // Calculate total stats
  int get _totalCompletedSets {
    return _exerciseProgress.values.fold(0, (sum, progress) => sum + progress.completedCount);
  }

  int get _totalSets {
    return _exercises.fold(0, (sum, ex) => sum + ex.sets);
  }

  double get _totalVolume {
    return _exerciseProgress.values.fold(0.0, (sum, progress) => sum + progress.totalVolume);
  }

  bool get _canFinishWorkout {
    return _totalCompletedSets > 0;
  }

  void _navigateToExerciseTracking(int exerciseIndex) async {
    final exercise = _exercises[exerciseIndex];
    final exerciseId = '${exercise.name}_$exerciseIndex';
    final progress = _exerciseProgress[exerciseId]!;

    // Get last workout history for this exercise
    WorkoutHistory? history;
    if (_lastWorkout != null) {
      final lastExercises = _lastWorkout!['exercises'] as List<dynamic>?;
      if (lastExercises != null && exerciseIndex < lastExercises.length) {
        final lastExercise = lastExercises[exerciseIndex];
        final lastWeights = (lastExercise['weight'] as List<dynamic>?)
            ?.map((e) => (e as num).toDouble())
            .toList();
        final lastReps = lastExercise['repsPerSet'] is List
            ? (lastExercise['repsPerSet'] as List<dynamic>).map((e) => (e as num).toInt()).toList()
            : null;

        if (lastWeights != null && lastWeights.isNotEmpty) {
          List<SetData> sets = [];
          for (int i = 0; i < lastWeights.length; i++) {
            sets.add(SetData(
              setNumber: i + 1,
              weight: lastWeights[i],
              reps: lastReps != null && i < lastReps.length ? lastReps[i] : 0,
              timestamp: DateTime.now(),
            ));
          }

          history = WorkoutHistory(
            date: DateTime.now().subtract(const Duration(days: 5)),
            sets: sets,
            totalVolume: sets.fold(0, (sum, set) => sum + (set.weight * set.reps)),
            hasPR: false,
          );
        }
      }
    }

    await showModalBottomSheet<List<SetData>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + (MediaQuery.of(context).size.height * 0.1)),
        child: ExerciseTrackingScreen(
          exercise: exercise,
          lastWorkout: history,
          initialCompletedSets: progress.completedSets.map((_) => true).toList(),
          initialWeights: progress.completedSets.map((s) => s.weight).toList(),
          initialReps: progress.completedSets.map((s) => s.reps).toList(),
          onUpdate: (result) async {
            setState(() {
              _exerciseProgress[exerciseId] = ExerciseProgress(
                exerciseId: exerciseId,
                targetSets: exercise.sets,
                completedSets: result,
              );
              
              // Start timer if this is the first log
              if (_workoutStartTime == null) {
                _workoutStartTime = DateTime.now();
                _startWorkoutTimer();
              }
            });
            
            // Calculate calories in real-time
            await _calculateAndUpdateCalories();
            
            // Auto-save after logging
            _saveProgress();
          },
        ),
      ),
    );
  }

  Future<double?> _getUserWeight() async {
    if (_userWeightKg != null) return _userWeightKg;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;

    try {
      final profile = await _profileService.getUserProfile(user.uid);
      if (profile?.weight != null && profile!.weight! > 0) {
        _userWeightKg = profile.weight;
        return _userWeightKg;
      }

      // Weight not available, prompt user
      if (mounted) {
        final weight = await _showWeightInputDialog();
        if (weight != null) {
          // Save to profile
          await _profileService.updateUserProfile(
            profile!.copyWith(weight: weight),
          );
          _userWeightKg = weight;
          return weight;
        }
      }
    } catch (e) {
      print('Error getting user weight: $e');
    }
    return null;
  }

  Future<double?> _showWeightInputDialog() async {
    final controller = TextEditingController();
    return showDialog<double>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Enter Your Weight'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'To calculate calories burned, we need your weight.',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Weight (kg)',
                border: OutlineInputBorder(),
                suffixText: 'kg',
              ),
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Skip'),
          ),
          ElevatedButton(
            onPressed: () {
              final weight = double.tryParse(controller.text);
              if (weight != null && weight > 0) {
                Navigator.pop(context, weight);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _calculateAndUpdateCalories() async {
    final userWeight = await _getUserWeight();
    if (userWeight == null) return;

    final updatedExercises = <Map<String, dynamic>>[];

    for (int i = 0; i < _exercises.length; i++) {
      final exercise = _exercises[i];
      final exerciseId = '${exercise.name}_$i';
      final progress = _exerciseProgress[exerciseId]!;

      final weights = List<double>.filled(exercise.sets, 0.0);
      final reps = List<int>.filled(exercise.sets, 0);

      for (int j = 0; j < progress.completedSets.length && j < exercise.sets; j++) {
        weights[j] = progress.completedSets[j].weight;
        reps[j] = progress.completedSets[j].reps;
      }

      updatedExercises.add({
        'name': exercise.name,
        'muscleGroup': exercise.muscleGroup,
        'sets': exercise.sets,
        'repsPerSet': reps,
        'weight': weights,
      });
    }

    final calories = CalorieService.calculateWorkoutCalories(
      exercises: updatedExercises,
      userWeightKg: userWeight,
    );

    setState(() {
      _totalCalories = calories;
    });
  }

  Future<void> _saveProgress() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final today = DateTime.now();
      final dateStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

      final updatedExercises = <Map<String, dynamic>>[];

      for (int i = 0; i < _exercises.length; i++) {
        final exercise = _exercises[i];
        final exerciseId = '${exercise.name}_$i';
        final progress = _exerciseProgress[exerciseId]!;

        final weights = List<double>.filled(exercise.sets, 0.0);
        final reps = List<int>.filled(exercise.sets, 0);

        for (int j = 0; j < progress.completedSets.length && j < exercise.sets; j++) {
          weights[j] = progress.completedSets[j].weight;
          reps[j] = progress.completedSets[j].reps;
        }

        updatedExercises.add({
          'name': exercise.name,
          'muscleGroup': exercise.muscleGroup,
          'sets': exercise.sets,
          'repsPerSet': reps,
          'weight': weights,
          'completed': progress.isCompleted,
        });
      }

      // Calculate calories
      final userWeight = await _getUserWeight();
      double calories = 0;
      if (userWeight != null) {
        calories = CalorieService.calculateWorkoutCalories(
          exercises: updatedExercises,
          userWeightKg: userWeight,
        );
        setState(() {
          _totalCalories = calories;
        });
      }

      await _firestoreService.saveWorkout(
        user.uid,
        dateStr,
        {
          'date': dateStr,
          'duration': _elapsedSeconds > 0 ? _elapsedSeconds : (_todayWorkout?['duration'] ?? 60),
          'startedAt': _workoutStartTime?.toIso8601String(),
          'exercises': updatedExercises,
          'calories': calories,
          'updatedAt': DateTime.now().toIso8601String(),
        },
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Text('Progress saved! 💪', style: TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
            backgroundColor: const Color(0xFF00C853),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _finishWorkout() async {
    if (!_canFinishWorkout) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Finish Workout?'),
        content: Text(
          'You completed $_totalCompletedSets/$_totalSets sets\n'
          'Total volume: ${_totalVolume.toStringAsFixed(0)}kg\n'
          '${_totalCalories > 0 ? "Calories burned: ${_totalCalories.toStringAsFixed(0)} kcal\n" : ""}\n'
          'Save and finish this workout?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF7C3AED),
            ),
            child: const Text('Finish'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      _workoutTimer?.cancel(); // Stop timer
      await _saveProgress();
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  String? _getLastWorkoutData(int exerciseIndex) {
    if (_lastWorkout == null) return null;
    
    final lastExercises = _lastWorkout!['exercises'] as List<dynamic>?;
    if (lastExercises == null || exerciseIndex >= lastExercises.length) return null;

    final lastExercise = lastExercises[exerciseIndex];
    final lastWeights = (lastExercise['weight'] as List<dynamic>?)?.map((e) => (e as num).toDouble()).toList();
    final lastReps = lastExercise['repsPerSet'] is List
        ? (lastExercise['repsPerSet'] as List<dynamic>).map((e) => (e as num).toInt()).toList()
        : null;

    if (lastWeights != null && lastWeights.isNotEmpty) {
      return '${lastWeights.first}kg × ${lastReps?.first ?? 0} reps';
    }

    return null;
  }

  void _showAddExerciseModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AddExerciseModal(
        onExerciseSelected: _addExerciseToWorkout,
      ),
    );
  }

  void _addExerciseToWorkout(QueryDocumentSnapshot exerciseDoc) async {
    final data = exerciseDoc.data() as Map<String, dynamic>;
    
    // Helper to safely convert to List<String>
    List<String> toStringList(dynamic value) {
      if (value == null) return [];
      if (value is List) return value.cast<String>();
      if (value is String) return [value];
      return [];
    }
    
    setState(() {
      // Create new exercise
      final newExercise = WorkoutExercise(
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

      _exercises.add(newExercise);

      // Initialize progress
      final index = _exercises.length - 1;
      final exerciseId = '${newExercise.name}_$index';
      
      _exerciseProgress[exerciseId] = ExerciseProgress(
        exerciseId: exerciseId,
        targetSets: 3,
        completedSets: [],
      );
    });

    // Save immediately
    await _saveProgress();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Added ${data['name']} to workout'),
          backgroundColor: const Color(0xFF7C3AED),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFF0A0A0A),
        body: ListView.builder(
          padding: const EdgeInsets.only(top: 100),
          itemCount: 5,
          itemBuilder: (context, index) => const SkeletonExerciseCard(),
        ),
      );
    }

    if (_error != null || _todayWorkout == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(_error ?? 'No workout found for today'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadTodayWorkout,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final workoutName = _todayWorkout!['name'] as String? ?? 'Workout';
    final muscleGroups = _exercises.map((e) => e.muscleGroup).toSet().join(', ');

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          workoutName,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          muscleGroups,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Add Exercise Button
                  Container(
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: _showAddExerciseModal,
                        borderRadius: BorderRadius.circular(16),
                        child: const Padding(
                          padding: EdgeInsets.all(12),
                          child: Icon(
                            Icons.add_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Finish Workout Button
                  Container(
                    decoration: BoxDecoration(
                      gradient: _canFinishWorkout
                          ? const LinearGradient(
                              colors: [Color(0xFF7C3AED), Color(0xFF9333EA)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                      color: _canFinishWorkout ? null : const Color(0xFF4B5563),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: _canFinishWorkout
                          ? [
                              BoxShadow(
                                color: const Color(0xFF7C3AED).withOpacity(0.4),
                                blurRadius: 12,
                                spreadRadius: 2,
                              ),
                            ]
                          : null,
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: _canFinishWorkout ? _finishWorkout : null,
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Icon(
                            Icons.check_circle_rounded,
                            color: _canFinishWorkout ? Colors.white : Colors.white38,
                            size: 28,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Stats Header
            WorkoutStatsHeader(
              elapsedSeconds: _elapsedSeconds,
              completedSets: _totalCompletedSets,
              totalSets: _totalSets,
              totalVolume: _totalVolume,
              calories: _totalCalories,
            ),

            // Exercise List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(top: 8, bottom: 20),
                itemCount: _exercises.length,
                itemBuilder: (context, index) {
                  final exercise = _exercises[index];
                  final exerciseId = '${exercise.name}_$index';
                  final progress = _exerciseProgress[exerciseId]!;

                  return ExerciseCard(
                    exercise: exercise,
                    progress: progress,
                    onTap: () => _navigateToExerciseTracking(index),
                    lastWorkoutData: _getLastWorkoutData(index),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
