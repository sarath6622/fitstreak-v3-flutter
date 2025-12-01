import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../services/workout_service.dart';
import '../models/muscle_summary.dart';
import '../models/workout_exercise.dart';
import '../services/firestore_service.dart';
import '../providers/theme_provider.dart';
import '../providers/workout_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/skeleton_loader.dart';
import 'today_workout_screen.dart';

enum RecoveryStatus {
  ready,
  recovering,
  unknown,
}

class WorkoutsScreen extends StatefulWidget {
  const WorkoutsScreen({super.key});

  @override
  State<WorkoutsScreen> createState() => _WorkoutsScreenState();
}

class _WorkoutsScreenState extends State<WorkoutsScreen> with TickerProviderStateMixin {
  final WorkoutService _workoutService = WorkoutService();
  final FirestoreService _firestoreService = FirestoreService();

  final List<String> _selectedMuscleGroups = [];
  String _selectedDuration = '60 min';
  List<WorkoutExercise> _generatedWorkout = [];
  String _selectedFilter = 'All'; // All, Upper, Lower, Push, Pull

  bool _isGenerating = false;
  String? _error;

  final List<String> _durations = ['30 min', '45 min', '60 min', '90 min', '120 min'];
  final List<String> _filters = ['All', 'Upper', 'Lower', 'Push', 'Pull'];

  // Animation controllers for gamification
  late AnimationController _pulseController;
  late AnimationController _shimmerController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _shimmerAnimation;

  // Track milestone notifications
  final Map<String, Set<int>> _shownMilestones = {};

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _checkAndNavigateToTodayWorkout();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<WorkoutProvider>(context, listen: false).analyzeMuscles();
    });
  }

  void _initializeAnimations() {
    // Pulse animation for card glow
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.3, end: 0.7).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Shimmer animation for progress bar
    _shimmerController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat();

    _shimmerAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _shimmerController, curve: Curves.linear),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  Future<void> _checkAndNavigateToTodayWorkout() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final today = DateTime.now();
      final todayStr = '${today.year.toString().padLeft(4, '0')}-'
          '${today.month.toString().padLeft(2, '0')}-'
          '${today.day.toString().padLeft(2, '0')}';

      final workoutDoc = await _firestoreService
          .workoutsCollection(user.uid)
          .doc(todayStr)
          .get();

      if (workoutDoc.exists && mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const TodayWorkoutScreen()),
        );
      }
    } catch (e) {
      print('Error checking today\'s workout: $e');
    }
  }



  Future<void> _generateWorkout() async {
    if (_selectedMuscleGroups.isEmpty) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() {
      _isGenerating = true;
      _error = null;
    });

    try {
      final workout = await _workoutService.generateWorkout(
        userId: user.uid,
        muscleGroups: _selectedMuscleGroups,
        duration: _selectedDuration,
      );

      setState(() {
        _generatedWorkout = workout;
        _isGenerating = false;
      });

      _showWorkoutPreview();
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isGenerating = false;
      });
    }
  }

  void _showWorkoutPreview() {
    // Create a local copy to allow reordering
    List<WorkoutExercise> currentWorkout = List.from(_generatedWorkout);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          
          return Container(
            height: MediaQuery.of(context).size.height * 0.75, // Reduced height
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: Column(
              children: [
                // Compact Header Section
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey[200]!,
                      ),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Handle bar
                      Center(
                        child: Container(
                          width: 36,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: isDark ? Colors.white.withValues(alpha: 0.2) : Colors.grey[300],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      // Title & Close
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Your Workout',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${_selectedMuscleGroups.join(" & ")} • $_selectedDuration',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey[100],
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close, size: 18),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Exercise List
                Expanded(
                  child: ReorderableListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    itemCount: currentWorkout.length,
                    onReorder: (oldIndex, newIndex) {
                      setState(() {
                        if (oldIndex < newIndex) {
                          newIndex -= 1;
                        }
                        final item = currentWorkout.removeAt(oldIndex);
                        currentWorkout.insert(newIndex, item);
                        _generatedWorkout = List.from(currentWorkout);
                      });
                    },
                    itemBuilder: (context, index) {
                      final exercise = currentWorkout[index];
                      return Container(
                        key: ValueKey(exercise.name),
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardTheme.color,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey[200]!,
                          ),
                          boxShadow: [
                            if (!isDark)
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.03),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                          ],
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          dense: true,
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppTheme.primaryPurple.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.fitness_center,
                                color: AppTheme.primaryPurple,
                                size: 20,
                              ),
                            ),
                          ),
                          title: Text(
                            exercise.name,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Row(
                              children: [
                                _buildCompactTag('${exercise.sets} sets', isDark),
                                const SizedBox(width: 8),
                                _buildCompactTag(
                                  exercise.reps.replaceAll('as many as possible', 'AMRAP'),
                                  isDark,
                                  isHighlight: true,
                                ),
                              ],
                            ),
                          ),
                          trailing: Icon(
                            Icons.drag_handle_rounded,
                            color: isDark ? Colors.white12 : Colors.black12,
                            size: 20,
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Compact Bottom Actions
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 34),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    border: Border(
                      top: BorderSide(
                        color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey[200]!,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      // Secondary Actions (Icon Buttons)
                      Container(
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.refresh_rounded, size: 20),
                          onPressed: () {
                            Navigator.pop(context);
                            _generateWorkout();
                          },
                          tooltip: 'Regenerate',
                          color: isDark ? Colors.white70 : Colors.black54,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.bookmark_outline_rounded, size: 20),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Workout saved to favorites!')),
                            );
                          },
                          tooltip: 'Save',
                          color: isDark ? Colors.white70 : Colors.black54,
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Primary Action
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            onPressed: () => _saveWorkout(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF00C853),
                              foregroundColor: Colors.white,
                              elevation: 4,
                              shadowColor: const Color(0xFF00C853).withValues(alpha: 0.4),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Start Workout',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Icon(Icons.arrow_forward_rounded, size: 20),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCompactTag(String text, bool isDark, {bool isHighlight = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isHighlight 
            ? AppTheme.primaryPurple.withValues(alpha: 0.1)
            : (isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey[100]),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: isHighlight 
              ? AppTheme.primaryPurple
              : (isDark ? Colors.white70 : Colors.black54),
        ),
      ),
    );
  }

  Future<void> _saveWorkout({bool overwrite = false}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      await _workoutService.saveWorkout(
        userId: user.uid,
        muscleGroups: _selectedMuscleGroups,
        workoutPlan: _generatedWorkout,
        overwrite: overwrite,
      );

      // Refresh dashboard data to update "Start" button state
      if (mounted) {
        context.read<WorkoutProvider>().loadDashboardData();
      }

      if (mounted) {
        // Close the modal sheet first
        Navigator.of(context).pop();
        
        // Add a small delay to allow the modal animation to complete
        await Future.delayed(const Duration(milliseconds: 300));
        
        // Navigate to workout screen if still mounted
        if (mounted) {
          await Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const TodayWorkoutScreen()),
          );
        }
      }
    } on WorkoutExistsException {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Workout Exists'),
            content: const Text('A workout already exists for today. Overwrite?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _saveWorkout(overwrite: true);
                },
                child: const Text('Overwrite'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  RecoveryStatus _getRecoveryStatus(MuscleSummary summary) {
    // Only mark as recovering if the muscle was actually trained (has volume)
    if (summary.totalVolume == 0) return RecoveryStatus.ready;
    if (summary.daysAgo > 2) return RecoveryStatus.ready;
    return RecoveryStatus.recovering;
  }

  List<MuscleSummary> _getFilteredMuscles(List<MuscleSummary> muscleSummaries) {
    if (_selectedFilter == 'All') return muscleSummaries;

    final Map<String, List<String>> groups = {
      'Upper': ['Chest', 'Back', 'Shoulders', 'Biceps', 'Triceps', 'Abs'],
      'Lower': ['Legs', 'Glutes', 'Calves'],
      'Push': ['Chest', 'Shoulders', 'Triceps', 'Legs', 'Calves'], // Simplified push
      'Pull': ['Back', 'Biceps', 'Glutes', 'Abs'], // Simplified pull
    };

    final targetMuscles = groups[_selectedFilter] ?? [];
    return muscleSummaries.where((m) => targetMuscles.contains(m.muscleGroup)).toList();
  }

  void _toggleMuscleSelection(String muscle) {
    setState(() {
      if (_selectedMuscleGroups.contains(muscle)) {
        _selectedMuscleGroups.remove(muscle);
      } else {
        _selectedMuscleGroups.add(muscle);
      }
    });
  }



  void _showRecoveryTips(String muscleGroup) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '⚡ Speed Up $muscleGroup Recovery',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _buildRecoveryTip(
                Icons.directions_walk,
                'Light Activity',
                'Go for a 20-min walk to increase blood flow',
                isDark,
              ),
              _buildRecoveryTip(
                Icons.local_drink,
                'Hydration',
                'Drink 8 glasses of water today',
                isDark,
              ),
              _buildRecoveryTip(
                Icons.self_improvement,
                'Stretching',
                'Try gentle stretches for 10 minutes',
                isDark,
              ),
              _buildRecoveryTip(
                Icons.bed,
                'Sleep',
                'Aim for 8 hours of quality sleep tonight',
                isDark,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Got it!'),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRecoveryTip(IconData icon, String title, String description, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF10B981).withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: const Color(0xFF10B981), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final workoutProvider = Provider.of<WorkoutProvider>(context);
    final isDark = themeProvider.isDarkMode;
    
    // Use provider data
    final muscleSummaries = workoutProvider.muscleSummaries;
    final isLoadingAnalysis = workoutProvider.isLoadingAnalysis;
    
    final filteredMuscles = _getFilteredMuscles(muscleSummaries);

    // Sort: Ready first, then Recovering
    filteredMuscles.sort((a, b) {
      final statusA = _getRecoveryStatus(a);
      final statusB = _getRecoveryStatus(b);
      return statusA.index.compareTo(statusB.index);
    });

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBgStart : AppTheme.lightBackground,
      floatingActionButton: _selectedMuscleGroups.isNotEmpty
          ? FloatingActionButton(
              onPressed: _isGenerating ? null : _generateWorkout,
              backgroundColor: AppTheme.primaryPurple,
              foregroundColor: Colors.white,
              elevation: 8,
              shape: const CircleBorder(),
              child: _isGenerating
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : const Icon(Icons.arrow_forward_rounded, size: 28),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(isDark),
            _buildFilters(isDark),
            Expanded(
              child: isLoadingAnalysis
                  ? _buildMuscleGridSkeleton()
                  : _buildMuscleGrid(filteredMuscles, isDark),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'AI Workout Planner',
            style: AppTheme.headlineLarge.copyWith(
              color: isDark ? AppTheme.textPrimary : AppTheme.lightText,
              fontSize: 26,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            _selectedMuscleGroups.isEmpty
                ? 'Select muscles to train today'
                : '${_selectedMuscleGroups.length} muscle groups selected',
            style: AppTheme.bodyMedium.copyWith(
              color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters(bool isDark) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        children: [
          // Duration Chip
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: ActionChip(
              avatar: Icon(
                Icons.timer_outlined,
                size: 16,
                color: isDark ? AppTheme.primaryPurple : Colors.white,
              ),
              label: Text(_selectedDuration),
              onPressed: () => _showDurationSelector(isDark),
              backgroundColor: isDark ? AppTheme.surfaceDark : AppTheme.primaryPurple,
              labelStyle: TextStyle(
                color: isDark ? AppTheme.primaryPurple : Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: isDark ? AppTheme.primaryPurple.withValues(alpha: 0.5) : Colors.transparent,
                ),
              ),
            ),
          ),
          ..._filters.map((filter) {
          final isSelected = _selectedFilter == filter;
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: FilterChip(
              label: Text(filter),
              selected: isSelected,
              onSelected: (selected) {
                setState(() => _selectedFilter = filter);
              },
              backgroundColor: isDark ? AppTheme.surfaceDark : Colors.white,
              selectedColor: AppTheme.primaryPurple.withValues(alpha: 0.2),
              labelStyle: TextStyle(
                color: isSelected
                    ? AppTheme.primaryPurple
                    : (isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 13,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: isSelected
                      ? AppTheme.primaryPurple
                      : (isDark ? Colors.white10 : Colors.black12),
                ),
              ),
              showCheckmark: false,
            ),
          );
        }),
        ],
      ),
    );
  }

  Widget _buildMuscleGrid(List<MuscleSummary> muscles, bool isDark) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 100), // Bottom padding for fixed bar
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.1,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: muscles.length,
      itemBuilder: (context, index) {
        final muscle = muscles[index];
        final isSelected = _selectedMuscleGroups.contains(muscle.muscleGroup);
        return _buildMuscleCard(
          muscle, 
          isSelected, 
          isDark,
          isPriority: index == 0,
        );
      },
    );
  }

  String _getMuscleImage(String muscleGroup) {
    switch (muscleGroup) {
      case 'Chest':
        return 'assets/images/chest.png';
      case 'Abs':
        return 'assets/images/abs.png';
      case 'Back':
        return 'assets/images/back.png';
      case 'Legs':
      case 'Glutes':
      case 'Calves':
        return 'assets/images/legs.png';
      case 'Shoulders':
      case 'Biceps':
        return 'assets/images/arms.png';
      case 'Triceps':
        return 'assets/images/triceps.png';
      default:
        return 'assets/images/chest.png';
    }
  }

  Widget _buildMuscleCard(
    MuscleSummary muscle,
    bool isSelected,
    bool isDark, {
    bool isPriority = false,
  }) {
    // Get scientific recovery time for this muscle
    final recoveryHoursTotal = WorkoutService.recoveryTimes[muscle.muscleGroup] ?? 48;
    final recoveryDaysTotal = (recoveryHoursTotal / 24).round();
    
    // Calculate status based on specific recovery time
    final hoursAgo = muscle.daysAgo * 24;
    final isReady = hoursAgo >= recoveryHoursTotal;
    
    // Status colors
    final statusColor = isReady ? const Color(0xFF10B981) : const Color(0xFFF59E0B);
    final statusText = isReady ? 'Ready' : 'Recovering';

    // Priority colors
    const priorityColor = Color(0xFFFF3D00); // Vibrant Orange-Red for priority

    String daysText;
    if (muscle.daysAgo == 0) {
      daysText = 'Trained today';
    } else if (muscle.daysAgo == 1) {
      daysText = '1d ago';
    } else {
      daysText = '${muscle.daysAgo}d ago';
    }

    // Calculate progress
    final hoursRemaining = recoveryHoursTotal - hoursAgo;
    final recoveryProgress = hoursAgo / recoveryHoursTotal;
    final clampedProgress = recoveryProgress.clamp(0.0, 1.0);
    final recoveryPercentage = (clampedProgress * 100).round();

    // Format time remaining
    String formatTimeRemaining(int hours) {
      if (hours <= 0) return 'Ready now';
      final days = hours ~/ 24;
      final remainingHours = hours % 24;
      if (days > 0) {
        return '${days}d ${remainingHours}h';
      }
      return '${hours}h';
    }

    return GestureDetector(
      onTap: () => _toggleMuscleSelection(muscle.muscleGroup),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        transform: Matrix4.identity()..scale(isSelected ? 1.02 : 1.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          // Clean border - subtle when unselected, bold when selected
          border: Border.all(
            color: isSelected
                ? AppTheme.primaryPurple
                : (isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.05)),
            width: isSelected ? 2 : 1,
          ),
          // Elevation effect for selected cards
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: AppTheme.primaryPurple.withValues(alpha: 0.25),
                blurRadius: 12,
                spreadRadius: 0,
                offset: const Offset(0, 4),
              ),
            if (!isSelected && !isDark)
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background Image - always visible
              Image.asset(
                _getMuscleImage(muscle.muscleGroup),
                fit: BoxFit.cover,
              ),

              // Gradient Overlay - consistent for readability
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.1),
                      Colors.black.withValues(alpha: 0.5),
                      Colors.black.withValues(alpha: 0.95),
                    ],
                    stops: const [0.0, 0.4, 1.0],
                  ),
                ),
              ),

              // Grey recovery overlay (desaturated)
              if (!isReady)
                Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: 1.0, // Cover full width
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.3), // Darken the recovering card slightly
                    ),
                  ),
                ),

              // Subtle selection tint
              if (isSelected)
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppTheme.primaryPurple.withValues(alpha: 0.1),
                        AppTheme.primaryPurple.withValues(alpha: 0.05),
                      ],
                    ),
                  ),
                ),
              
              // Content Layer
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Top Row: Status Icon or Checkmark
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Energy Bolt for recovering
                        if (!isReady)
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.4),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.bolt_rounded,
                              color: statusColor,
                              size: 14,
                            ),
                          )
                        else if (isPriority)
                           Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: priorityColor.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                              border: Border.all(color: priorityColor.withValues(alpha: 0.5), width: 1),
                            ),
                            child: const Icon(
                              Icons.local_fire_department_rounded,
                              color: priorityColor,
                              size: 14,
                            ),
                          )
                        else
                          const SizedBox(width: 24), // Spacer

                        // Selection Checkmark
                        if (isSelected)
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryPurple,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.3),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 14,
                            ),
                          ),
                      ],
                    ),
                    
                    // Bottom Content
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Muscle Name
                        Text(
                          muscle.muscleGroup,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: -0.5,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 2),

                        if (!isReady) ...[
                          // Recovery Progress Bar
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                  child: FractionallySizedBox(
                                    alignment: Alignment.centerLeft,
                                    widthFactor: clampedProgress,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: statusColor,
                                        borderRadius: BorderRadius.circular(2),
                                        boxShadow: [
                                          BoxShadow(
                                            color: statusColor.withValues(alpha: 0.4),
                                            blurRadius: 4,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '$recoveryPercentage%',
                                style: TextStyle(
                                  color: statusColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          
                          // Status Text
                          Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: statusColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Recovering • $daysText',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.7),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          
                          // Ready in text
                          Row(
                            children: [
                              Icon(
                                Icons.schedule_rounded,
                                size: 12,
                                color: statusColor,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Ready in: ${formatTimeRemaining(hoursRemaining)}',
                                style: TextStyle(
                                  color: statusColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          
                          const SizedBox(height: 4),
                          
                          // Speed Up Button
                          GestureDetector(
                            onTap: () {
                              HapticFeedback.lightImpact();
                              _showRecoveryTips(muscle.muscleGroup);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF10B981).withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: const Color(0xFF10B981).withValues(alpha: 0.3),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.favorite_rounded,
                                    size: 9,
                                    color: Color(0xFF10B981),
                                  ),
                                  const SizedBox(width: 3),
                                  const Flexible(
                                    child: Text(
                                      'Speed Up Recovery',
                                      style: TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF10B981),
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    size: 10,
                                    color: Color(0xFF10B981),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ] else ...[
                          // Ready State
                          Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: statusColor,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: statusColor.withValues(alpha: 0.5),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Ready • $daysText',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          
                          if (isPriority || !isSelected) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: isPriority 
                                    ? priorityColor.withValues(alpha: 0.15)
                                    : AppTheme.primaryPurple.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isPriority 
                                      ? priorityColor.withValues(alpha: 0.3)
                                      : AppTheme.primaryPurple.withValues(alpha: 0.3),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isPriority ? Icons.local_fire_department_rounded : Icons.auto_awesome,
                                    size: 10,
                                    color: isPriority ? priorityColor : AppTheme.primaryPurple,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    isPriority ? 'Top Priority' : 'AI Suggested',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: isPriority ? priorityColor : AppTheme.primaryPurple,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDurationSelector(bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Duration',
              style: AppTheme.headlineLarge.copyWith(
                fontSize: 20,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _durations.map((duration) {
                final isSelected = _selectedDuration == duration;
                return ChoiceChip(
                  label: Text(duration),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedDuration = duration);
                      Navigator.pop(context);
                    }
                  },
                  backgroundColor: isDark ? AppTheme.surfaceDark : Colors.grey[100],
                  selectedColor: AppTheme.primaryPurple,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: isSelected ? Colors.transparent : (isDark ? Colors.white10 : Colors.black12),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }



  Widget _buildMuscleGridSkeleton() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.85,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: 6,
      itemBuilder: (context, index) => const SkeletonMuscleCard(),
    );
  }
}
