import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';
import 'dart:ui';
import '../services/firestore_service.dart';
import '../models/tracking_models.dart';
import '../models/exercise_progress.dart';
import '../widgets/particles_painter.dart';
import '../config/warmup_config.dart';
import 'dart:math' as math;

class RevolutionaryWorkoutScreen extends StatefulWidget {
  const RevolutionaryWorkoutScreen({super.key});

  const Revolution

aryWorkoutScreen({super.key});

  @override
  State<RevolutionaryWorkoutScreen> createState() => _RevolutionaryWorkoutScreenState();
}

class _RevolutionaryWorkoutScreenState extends State<RevolutionaryWorkoutScreen>
    with TickerProviderStateMixin {
  final FirestoreService _firestoreService = FirestoreService();

  // Core data
  Map<String, dynamic>? _todayWorkout;
  Map<String, dynamic>? _lastWorkout;
  bool _isLoading = true;
  String? _error;
  DateTime? _workoutStartTime;
  Timer? _workoutTimer;
  int _elapsedSeconds = 0;
  final Map<String, ExerciseProgress> _exerciseProgress = {};
  List<WorkoutExercise> _exercises = [];
  bool _requireMandatoryWarmup = true; // Default to enabled

  // Animation controllers
  late AnimationController _particleController;
  late AnimationController _pulseController;
  late AnimationController _heroCardController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _heroScaleAnimation;

  // State
  int? _currentExerciseIndex;
  bool _showAchievement = false;
  String _achievementText = '';
  String _achievementEmoji = '';

  @override
  void initState() {
    super.initState();
    _workoutStartTime = DateTime.now();
    _startWorkoutTimer();
    _initializeAnimations();
    _loadTodayWorkout();
  }

  void _initializeAnimations() {
    // Particle animation
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    )..repeat();

    // Pulse animation for hero card
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.02).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Hero card scale animation
    _heroCardController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _heroScaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _heroCardController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _workoutTimer?.cancel();
    _particleController.dispose();
    _pulseController.dispose();
    _heroCardController.dispose();
    super.dispose();
  }

  void _startWorkoutTimer() {
    _workoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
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

      final plan = await _firestoreService.getWorkoutPlan(user.uid, dateStr);
      Map<String, dynamic>? workout;

      if (plan != null) {
        workout = plan;
      } else {
        workout = await _firestoreService.getWorkoutByDate(user.uid, dateStr);
      }

      final yesterday = today.subtract(const Duration(days: 5));
      final lastDateStr = '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';
      final lastWorkout = await _firestoreService.getWorkoutByDate(user.uid, lastDateStr);

      if (workout != null) {
        final exercisesData = workout['exercises'] as List<dynamic>?;
        if (exercisesData != null) {
          // Helper to safely convert to List<String>
          List<String> toStringList(dynamic value) {
            if (value == null) return [];
            if (value is List) return value.cast<String>();
            if (value is String) return [value];
            return [];
          }

          // Check user preference for mandatory warmup
          final userDoc = await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get();
          _requireMandatoryWarmup = userDoc.data()?[WarmupConfig.settingsKey] as bool? ?? true;

          final exercises = <WorkoutExercise>[];
          
          // Inject warmup exercises if enabled
          if (_requireMandatoryWarmup) {
            final warmupData = WarmupConfig.getWarmupExercisesData();
            for (var warmupExercise in warmupData) {
              final exercise = WorkoutExercise(
                id: warmupExercise['id'] as String,
                name: warmupExercise['name'] as String,
                muscleGroup: warmupExercise['muscleGroup'] as String,
                sets: warmupExercise['sets'] as int,
                repsRange: warmupExercise['repsRange'] as String,
                equipment: toStringList(warmupExercise['equipment']),
                primaryMuscleGroup: warmupExercise['primaryMuscleGroup'] as String?,
                secondaryMuscleGroups: toStringList(warmupExercise['secondaryMuscleGroups']),
                instructions: warmupExercise['instructions'] as String?,
              );
              exercises.add(exercise);
              
              // Initialize progress for warmup exercises
              _exerciseProgress[exercise.id] = ExerciseProgress(
                exerciseId: exercise.id,
                targetSets: exercise.sets,
                completedSets: [],
              );
            }
          }
          
          // Add regular exercises
          for (int i = 0; i < exercisesData.length; i++) {
            final exerciseData = exercisesData[i];
            final exercise = WorkoutExercise(
              id: exerciseData['id'] as String? ?? 'exercise_$i',
              name: exerciseData['name'] as String? ?? '',
              muscleGroup: exerciseData['muscleGroup'] as String? ?? '',
              sets: exerciseData['sets'] as int? ?? 0,
              repsRange: exerciseData['repsRange'] as String? ?? '',
              equipment: toStringList(exerciseData['equipment']),
              primaryMuscleGroup: exerciseData['primaryMuscleGroup'] as String?,
              secondaryMuscleGroups: toStringList(exerciseData['secondaryMuscleGroups']),
              instructions: exerciseData['instructions'] as String?,
            );

            exercises.add(exercise);

            final savedWeights = (exerciseData['weight'] as List<dynamic>?)
                ?.map((e) => (e as num).toDouble())
                .toList();
            final savedReps = (exerciseData['repsPerSet'] as List<dynamic>?)?.map((e) => (e as num).toInt()).toList();

            List<SetData> completedSets = [];
            if (savedWeights != null && savedWeights.isNotEmpty) {
              for (int j = 0; j < savedWeights.length; j++) {
                if (savedWeights[j] > 0) {
                  completedSets.add(SetData(
                    setNumber: j + 1,
                    weight: savedWeights[j],
                    reps: savedReps != null && j < savedReps.length ? savedReps[j] : 0,
                    isCompleted: true,
                  ));
                }
              }
            }

            _exerciseProgress[exercise.id] = ExerciseProgress(
              exerciseId: exercise.id,
              targetSets: exercise.sets,
              completedSets: completedSets,
            );
          }

          setState(() {
            _exercises = exercises;
            _todayWorkout = workout;
            _lastWorkout = lastWorkout;
            _isLoading = false;
            _currentExerciseIndex = _findFirstIncompleteExercise();
          });
        }
      } else {
        setState(() {
          _error = 'No workout found for today';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  int? _findFirstIncompleteExercise() {
    for (int i = 0; i < _exercises.length; i++) {
      final progress = _exerciseProgress[_exercises[i].id];
      if (progress != null && !progress.isCompleted) {
        return i;
      }
    }
    return null;
  }

  int _getTotalSets() {
    return _exercises.fold(0, (sum, ex) => sum + ex.sets);
  }

  int _getCompletedSets() {
    return _exerciseProgress.values.fold(0, (sum, progress) => sum + progress.completedSets.length);
  }

  double _getTotalVolume() {
    double volume = 0;
    for (var progress in _exerciseProgress.values) {
      for (var set in progress.completedSets) {
        volume += set.weight * set.reps;
      }
    }
    return volume;
  }

  bool _canFinishWorkout() {
    return _getCompletedSets() > 0;
  }

  // Check if all warmup exercises are completed
  bool _areWarmupsComplete() {
    if (!_requireMandatoryWarmup) return true;
    
    for (var exercise in _exercises) {
      if (exercise.isWarmup || exercise.id.startsWith('warmup_')) {
        final progress = _exerciseProgress[exercise.id];
        if (progress == null || !progress.isCompleted) {
          return false;
        }
      }
    }
    return true;
  }

  // Check if an exercise is locked (warmups not complete)
  bool _isExerciseLocked(int index) {
    if (!_requireMandatoryWarmup) return false;
    final exercise = _exercises[index];
    // Warmup exercises are never locked
    if (exercise.isWarmup || exercise.id.startsWith('warmup_')) return false;
    // Regular exercises are locked if warmups aren't complete
    return !_areWarmupsComplete();
  }

  // Get warmup completion count
  int _getWarmupCompletionCount() {
    if (!_requireMandatoryWarmup) return 0;
    int count = 0;
    for (var exercise in _exercises) {
      if (exercise.isWarmup || exercise.id.startsWith('warmup_')) {
        final progress = _exerciseProgress[exercise.id];
        if (progress != null && progress.isCompleted) {
          count++;
        }
      }
    }
    return count;
  }

  // Get total warmup exercises count
  int _getTotalWarmupCount() {
    if (!_requireMandatoryWarmup) return 0;
    return _exercises.where((e) => e.isWarmup || e.id.startsWith('warmup_')).length;
  }

  void _showAchievementPopup(String text, String emoji) {
    setState(() {
      _achievementText = text;
      _achievementEmoji = emoji;
      _showAchievement = true;
    });

    HapticFeedback.mediumImpact();

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _showAchievement = false;
        });
      }
    });
  }

  void _onExerciseTap(int index) {
    // Check if exercise is locked
    if (_isExerciseLocked(index)) {
      HapticFeedback.mediumImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('⚡ Complete warmup exercises first!'),
          backgroundColor: const Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }
    
    HapticFeedback.lightImpact();
    setState(() {
      _currentExerciseIndex = index;
    });
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  String? _getLastWorkoutData(int exerciseIndex) {
    if (_lastWorkout == null) return null;

    final lastExercises = _lastWorkout!['exercises'] as List<dynamic>?;
    if (lastExercises == null || exerciseIndex >= lastExercises.length) return null;

    final lastExercise = lastExercises[exerciseIndex];
    final lastWeights = (lastExercise['weight'] as List<dynamic>?)?.map((e) => (e as num).toDouble()).toList();
    final lastReps = (lastExercise['repsPerSet'] as List<dynamic>?)?.map((e) => (e as num).toInt()).toList();

    if (lastWeights != null && lastWeights.isNotEmpty) {
      return '${lastWeights.first}kg × ${lastReps?.first ?? 0} reps';
    }

    return null;
  }

  Future<void> _saveProgress() async {
    HapticFeedback.mediumImpact();
    // Implementation for saving progress
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Progress saved!'),
        backgroundColor: Color(0xFF10B981),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _finishWorkout() async {
    HapticFeedback.heavyImpact();
    _showAchievementPopup('Workout Completed!', '🎉');

    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF0F172A),
        body: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation(Color(0xFF7C3AED)),
          ),
        ),
      );
    }

    if (_error != null || _todayWorkout == null) {
      return Scaffold(
        backgroundColor: const Color(0xFF0F172A),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Color(0xFFEF4444)),
              const SizedBox(height: 16),
              Text(
                _error ?? 'No workout found for today',
                style: const TextStyle(color: Colors.white),
              ),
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

    final muscleGroups = _exercises.map((e) => e.muscleGroup).toSet().join(', ');
    final totalSets = _getTotalSets();
    final completedSets = _getCompletedSets();
    final totalVolume = _getTotalVolume();

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Stack(
        children: [
          // Main content
          SafeArea(
            child: Column(
              children: [
                // Header
                _buildHeader(muscleGroups),

                // Scrollable content
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      // Hero Stats Dashboard
                      _buildHeroStatsDashboard(completedSets, totalSets, totalVolume),

                      const SizedBox(height: 24),

                      // Exercise Cards
                      ..._buildExerciseCards(),

                      const SizedBox(height: 120), // Space for bottom actions
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Bottom Actions
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildBottomActions(),
          ),

          // Achievement Popup
          if (_showAchievement)
            _buildAchievementPopup(),
        ],
      ),
    );
  }

  Widget _buildHeader(String muscleGroups) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () {
                HapticFeedback.lightImpact();
                Navigator.pop(context);
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Workout',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF94A3B8),
                  ),
                ),
                Text(
                  muscleGroups.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroStatsDashboard(int completedSets, int totalSets, double totalVolume) {
    return AnimatedBuilder(
      animation: _particleController,
      builder: (context, child) {
        return Container(
          margin: const EdgeInsets.all(20),
          height: 180,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF7C3AED),
                Color(0xFF3B82F6),
                Color(0xFF06B6D4),
              ],
              stops: [0.0, 0.5, 1.0],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF7C3AED).withValues(alpha: 0.4),
                blurRadius: 20,
                spreadRadius: 2,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Animated particles background
              Positioned.fill(
                child: CustomPaint(
                  painter: ParticlesPainter(animation: _particleController),
                ),
              ),

              // Content
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Workout title with emoji
                    Row(
                      children: [
                        const Text(
                          '💪 ',
                          style: TextStyle(fontSize: 24),
                        ),
                        const Expanded(
                          child: Text(
                            'ACTIVE WORKOUT',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                        // Quick action menu
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.more_horiz,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ],
                    ),

                    const Spacer(),

                    // Stats in dynamic layout
                    Row(
                      children: [
                        // Time - Large and prominent
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    _formatTime(_elapsedSeconds),
                                    style: const TextStyle(
                                      fontSize: 40,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                      height: 1,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.2),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Row(
                                        children: [
                                          Icon(
                                            Icons.play_arrow,
                                            color: Colors.white,
                                            size: 12,
                                          ),
                                          SizedBox(width: 2),
                                          Text(
                                            'ACTIVE',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'ELAPSED TIME',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white.withValues(alpha: 0.7),
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Vertical divider
                        Container(
                          width: 1,
                          height: 50,
                          color: Colors.white.withValues(alpha: 0.3),
                        ),

                        const SizedBox(width: 20),

                        // Sets and Volume in compact grid
                        Expanded(
                          child: Column(
                            children: [
                              _buildCompactStat(
                                Icons.local_fire_department,
                                '$completedSets/$totalSets',
                                'SETS',
                              ),
                              const SizedBox(height: 12),
                              _buildCompactStat(
                                Icons.fitness_center,
                                '${totalVolume.toStringAsFixed(0)}kg',
                                'VOLUME',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCompactStat(IconData icon, String value, String label) {
    return Row(
      children: [
        Icon(icon, color: Colors.white, size: 16),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w600,
                color: Colors.white.withValues(alpha: 0.7),
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ],
    );
  }

  List<Widget> _buildExerciseCards() {
    List<Widget> cards = [];
    bool warmupHeaderAdded = false;
    bool mainWorkoutHeaderAdded = false;

    for (int i = 0; i < _exercises.length; i++) {
      final exercise = _exercises[i];
      final progress = _exerciseProgress[exercise.id];
      final isActive = i == _currentExerciseIndex;
      final isCompleted = progress?.isCompleted ?? false;
      final completedSetsCount = progress?.completedSets.length ?? 0;
      final lastWorkoutData = _getLastWorkoutData(i);
      final isWarmup = exercise.isWarmup || exercise.id.startsWith('warmup_');
      final isLocked = _isExerciseLocked(i);

      // Add warmup section header
      if (isWarmup && !warmupHeaderAdded && _requireMandatoryWarmup) {
        cards.add(_buildSectionHeader(
          '⚡ DAILY WARMUP',
          '${_getWarmupCompletionCount()}/${_getTotalWarmupCount()} Complete',
          _areWarmupsComplete(),
        ));
        warmupHeaderAdded = true;
      }

      // Add main workout section header
      if (!isWarmup && !mainWorkoutHeaderAdded) {
        cards.add(_buildSectionHeader(
          '💪 MAIN WORKOUT',
          _areWarmupsComplete() ? 'Unlocked' : 'Complete warmup to unlock',
          _areWarmupsComplete(),
        ));
        mainWorkoutHeaderAdded = true;
      }

      if (isCompleted) {
        cards.add(_buildCompletedExerciseCard(exercise, completedSetsCount, progress!));
      } else if (isActive) {
        cards.add(_buildActiveExerciseCard(exercise, progress!, lastWorkoutData));
      } else {
        cards.add(_buildUpcomingExerciseCard(exercise, progress!, isLocked));
      }
    }

    return cards;
  }

  Widget _buildSectionHeader(String title, String subtitle, bool isUnlocked) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 24, 20, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      isUnlocked ? Icons.check_circle : Icons.lock,
                      size: 14,
                      color: isUnlocked ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isUnlocked ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveExerciseCard(WorkoutExercise exercise, ExerciseProgress progress, String? lastData) {
    final completedSetsCount = progress.completedSets.length;
    final totalSets = exercise.sets;
    final progressValue = completedSetsCount / totalSets;

    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFEF4444),
                  Color(0xFFF97316),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFEF4444).withValues(alpha: 0.4),
                  blurRadius: 16,
                  spreadRadius: 2,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Animated pulsing background
                Positioned.fill(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 1500),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: RadialGradient(
                        center: Alignment.topRight,
                        radius: 1.5,
                        colors: [
                          Colors.white.withValues(alpha: 0.2),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header row
                      Row(
                        children: [
                          // Large animated icon
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 1000),
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.5),
                                      width: 2,
                                    ),
                                  ),
                                ),
                                const Icon(
                                  Icons.fitness_center,
                                  color: Colors.white,
                                  size: 28,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 16),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // "NOW LIFTING" badge
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.flash_on,
                                        size: 14,
                                        color: Color(0xFFEF4444),
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'NOW LIFTING',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w900,
                                          color: Color(0xFFEF4444),
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 8),

                                  // Exercise name
                                  Text(
                                    exercise.name.toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                      height: 1,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Video Button
                            if (exercise.effectiveGifUrl != null)
                              IconButton(
                                icon: const Icon(Icons.video_library, color: Colors.white),
                                onPressed: () => _showExerciseDemo(exercise),
                                tooltip: 'Watch demo',
                              ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Exercise details
                        Row(
                          children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${exercise.muscleGroup} • ${exercise.sets} × ${exercise.repsRange}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const Spacer(),
                          if (lastData != null)
                            Text(
                              'Last: $lastData',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Colors.white.withValues(alpha: 0.8),
                              ),
                            ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // CTA Button
                      Container(
                        width: double.infinity,
                        height: 52,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              HapticFeedback.mediumImpact();
                              // Navigate to exercise tracking
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: const Center(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'START SET',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFFEF4444),
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Icon(
                                    Icons.arrow_forward,
                                    color: Color(0xFFEF4444),
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildUpcomingExerciseCard(WorkoutExercise exercise, ExerciseProgress progress, bool isLocked) {
    final completedSetsCount = progress.completedSets.length;
    final totalSets = exercise.sets;

    return Opacity(
      opacity: isLocked ? 0.5 : 1.0,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isLocked ? const Color(0xFFEF4444).withValues(alpha: 0.3) : const Color(0xFF334155),
            width: isLocked ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isLocked ? const Color(0xFFEF4444).withValues(alpha: 0.2) : const Color(0xFF334155),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isLocked ? Icons.lock : Icons.fitness_center,
                color: isLocked ? const Color(0xFFEF4444) : const Color(0xFF64748B),
                size: 20,
              ),
            ),

            const SizedBox(width: 14),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exercise.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${exercise.muscleGroup} • ${exercise.sets} × ${exercise.repsRange}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),

          // Progress dots
          Row(
            children: List.generate(totalSets, (index) => Container(
              margin: const EdgeInsets.only(right: 4),
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: Color(0xFF334155),
                shape: BoxShape.circle,
              ),
            )),
          ),

          const SizedBox(width: 8),

          Text(
            '$completedSetsCount/$totalSets',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF64748B),
            ),
          ),

          const SizedBox(width: 8),

          const Icon(
            Icons.chevron_right,
            color: Color(0xFF64748B),
            size: 20,
          ),
        ],
      ),
    );
  }

  Widget _buildCompletedExerciseCard(WorkoutExercise exercise, int completedSetsCount, ExerciseProgress progress) {
    final totalSets = exercise.sets;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF10B981).withValues(alpha: 0.1),
            const Color(0xFF059669).withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF10B981).withValues(alpha: 0.3),
          width: 2,
        ),
      ),
      child: Row(
        children: [
          // Success checkmark with animation
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF10B981),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF10B981).withValues(alpha: 0.4),
                  blurRadius: 12,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Icon(
              Icons.check,
              color: Colors.white,
              size: 24,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      exercise.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'DONE',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF10B981),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${exercise.muscleGroup} • ${_formatCompletedSets(progress.completedSets)}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),

          // Progress: all filled
          Row(
            children: List.generate(totalSets, (index) => Container(
              margin: const EdgeInsets.only(right: 4),
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: const Color(0xFF10B981),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF10B981).withValues(alpha: 0.5),
                    blurRadius: 4,
                  ),
                ],
              ),
            )),
          ),

          const SizedBox(width: 8),

          Text(
            '$completedSetsCount/$totalSets',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF10B981),
            ),
          ),
        ],
      ),
    );
  }

  String _formatCompletedSets(List<SetData> sets) {
    if (sets.isEmpty) return '';
    final reps = sets.map((s) => s.reps).join(', ');
    final weight = sets.first.weight;
    return '${weight}kg × $reps';
  }

  Widget _buildBottomActions() {
    final canFinish = _canFinishWorkout();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            const Color(0xFF0F172A).withValues(alpha: 0.8),
            const Color(0xFF0F172A),
          ],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Save Progress - Always enabled
            Container(
              width: double.infinity,
              height: 52,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFF334155),
                  width: 1,
                ),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: _saveProgress,
                  borderRadius: BorderRadius.circular(16),
                  child: const Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.bookmark_border,
                          color: Colors.white,
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Save Progress',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Finish Workout - Conditional styling
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: double.infinity,
              height: 56,
              decoration: BoxDecoration(
                gradient: canFinish
                  ? const LinearGradient(
                      colors: [Color(0xFF10B981), Color(0xFF059669)],
                    )
                  : null,
                color: canFinish ? null : const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(16),
                boxShadow: canFinish ? [
                  BoxShadow(
                    color: const Color(0xFF10B981).withValues(alpha: 0.4),
                    blurRadius: 16,
                    spreadRadius: 2,
                  ),
                ] : null,
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: canFinish ? _finishWorkout : null,
                  borderRadius: BorderRadius.circular(16),
                  child: Center(
                    child: canFinish
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.celebration,
                              color: Colors.white,
                              size: 24,
                            ),
                            SizedBox(width: 12),
                            Text(
                              'Finish Workout 💪',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        )
                      : const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.lock_outline,
                              color: Color(0xFF475569),
                              size: 20,
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Complete at least one set',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF475569),
                              ),
                            ),
                          ],
                        ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAchievementPopup() {
    return Positioned(
      top: 100,
      left: 20,
      right: 20,
      child: TweenAnimationBuilder(
        duration: const Duration(milliseconds: 500),
        tween: Tween<double>(begin: 0.0, end: 1.0),
        curve: Curves.elasticOut,
        builder: (context, double value, child) {
          return Transform.scale(
            scale: value,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF10B981), Color(0xFF059669)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF10B981).withValues(alpha: 0.5),
                    blurRadius: 20,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: Row(
                children: [
                  Text(
                    _achievementEmoji,
                    style: const TextStyle(fontSize: 40),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Achievement Unlocked!',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _achievementText,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
