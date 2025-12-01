import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import '../services/workout_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WorkoutTimelineScreen extends StatefulWidget {
  const WorkoutTimelineScreen({super.key});

  @override
  State<WorkoutTimelineScreen> createState() => _WorkoutTimelineScreenState();
}

class _WorkoutTimelineScreenState extends State<WorkoutTimelineScreen>
    with SingleTickerProviderStateMixin {
  final WorkoutService _workoutService = WorkoutService();
  final Set<String> _selectedMuscles = {};
  int _selectedDuration = 60; // Default 60 minutes
  bool _isGenerating = false;
  String? _highlightedMuscle;

  // Muscle groups with their recovery data
  final List<Map<String, dynamic>> _muscleGroups = [
    {
      'name': 'Shoulders',
      'recovery': 0.78,
      'daysAgo': 7,
      'color': AppTheme.vibrantBlue
    },
    {
      'name': 'Back',
      'recovery': 0.52,
      'daysAgo': 8,
      'color': AppTheme.energeticCoral
    },
    {
      'name': 'Chest',
      'recovery': 0.48,
      'daysAgo': 8,
      'color': AppTheme.deepPurple
    },
    {'name': 'Legs', 'recovery': 0.32, 'daysAgo': 10, 'color': Colors.red},
    {
      'name': 'Glutes',
      'recovery': 0.72,
      'daysAgo': 7,
      'color': AppTheme.warmAmber
    },
    {
      'name': 'Biceps',
      'recovery': 0.85,
      'daysAgo': 5,
      'color': AppTheme.softMint
    },
    {
      'name': 'Triceps',
      'recovery': 0.92,
      'daysAgo': 5,
      'color': Colors.teal
    },
  ];

  late AnimationController _ringAnimationController;

  @override
  void initState() {
    super.initState();
    _ringAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..forward();

    // Auto-select ready muscles (>70% recovery)
    _autoSelectReadyMuscles();
  }

  @override
  void dispose() {
    _ringAnimationController.dispose();
    super.dispose();
  }

  void _autoSelectReadyMuscles() {
    setState(() {
      _selectedMuscles.clear();
      for (var muscle in _muscleGroups) {
        if (muscle['recovery'] >= 0.70) {
          _selectedMuscles.add(muscle['name']);
        }
      }
    });
  }

  Color _getStatusColor(double recovery) {
    if (recovery >= 0.70) return AppTheme.softMint;
    if (recovery >= 0.30) return AppTheme.warmAmber;
    return AppTheme.energeticCoral;
  }

  IconData _getStatusIcon(double recovery) {
    if (recovery >= 0.70) return Icons.check_circle;
    if (recovery >= 0.30) return Icons.warning_amber_rounded;
    return Icons.priority_high;
  }

  List<String> _getSmartRecommendations() {
    return _muscleGroups
        .where((m) => m['recovery'] >= 0.70)
        .map<String>((m) => m['name'] as String)
        .toList();
  }

  Future<void> _generateWorkout() async {
    if (_selectedMuscles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one muscle group'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isGenerating = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('Not authenticated');

      final exercises = await _workoutService.generateWorkout(
        userId: user.uid,
        muscleGroups: _selectedMuscles.toList(),
        duration: '$_selectedDuration min',
      );

      if (!mounted) return;

      // Show preview dialog
      showDialog(
        context: context,
        builder: (context) => _WorkoutPreviewDialog(
          exercises: exercises,
          muscleGroups: _selectedMuscles.toList(),
          duration: _selectedDuration,
          onSave: () async {
            await _workoutService.saveWorkout(
              userId: user.uid,
              muscleGroups: _selectedMuscles.toList(),
              workoutPlan: exercises,
            );
            if (mounted) {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Workout saved successfully!'),
                  backgroundColor: Colors.green,
                ),
              );
            }
          },
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isGenerating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final recommendations = _getSmartRecommendations();

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0A0E21) : Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: ShaderMask(
          shaderCallback: (bounds) =>
              AppTheme.primaryGradient.createShader(bounds),
          child: const Text(
            'Recovery Dashboard',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _ringAnimationController.reset();
                _ringAnimationController.forward();
              });
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 140),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Recovery Ring Overview
                _buildRecoveryRing(isDark),

                const SizedBox(height: 32),

                // Smart Recommendations Strip
                if (recommendations.isNotEmpty)
                  _buildRecommendationsStrip(recommendations, isDark),

                const SizedBox(height: 24),

                // Muscle Group List Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Muscle Groups',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      TextButton(
                        onPressed: _autoSelectReadyMuscles,
                        child: const Text('Auto-Select Ready'),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Muscle Group List with Inline Recovery Bars
                ..._muscleGroups.asMap().entries.map((entry) {
                  final index = entry.key;
                  final muscle = entry.value;
                  return _buildMuscleRow(
                    muscle: muscle,
                    isDark: isDark,
                    index: index,
                  );
                }),

                const SizedBox(height: 20),
              ],
            ),
          ),

          // Sticky Bottom Action Bar
          _buildBottomActionBar(isDark),
        ],
      ),
    );
  }

  Widget _buildRecoveryRing(bool isDark) {
    final overallRecovery = _muscleGroups.fold<double>(
          0.0,
          (sum, m) => sum + (m['recovery'] as double),
        ) /
        _muscleGroups.length;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  Colors.white.withValues(alpha: 0.05),
                  Colors.white.withValues(alpha: 0.02),
                ]
              : [
                  Colors.white,
                  Colors.grey.shade50,
                ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.1)
              : Colors.grey.withValues(alpha: 0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // Overall Recovery Ring
          SizedBox(
            width: 200,
            height: 200,
            child: AnimatedBuilder(
              animation: _ringAnimationController,
              builder: (context, child) {
                return CustomPaint(
                  painter: RecoveryRingPainter(
                    muscleGroups: _muscleGroups,
                    highlightedMuscle: _highlightedMuscle,
                    animationValue: _ringAnimationController.value,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${(overallRecovery * 100).toInt()}%',
                          style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: _getStatusColor(overallRecovery),
                          ),
                        ),
                        Text(
                          'Overall Recovery',
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark
                                ? Colors.white70
                                : Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ).animate().scale(
                duration: 600.ms,
                curve: Curves.elasticOut,
              ),

          const SizedBox(height: 24),

          // Legend
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: _muscleGroups.map((muscle) {
              return InkWell(
                onTap: () {
                  setState(() {
                    _highlightedMuscle = _highlightedMuscle == muscle['name']
                        ? null
                        : muscle['name'];
                  });
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _highlightedMuscle == muscle['name']
                        ? muscle['color'].withValues(alpha: 0.2)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: muscle['color'].withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: muscle['color'],
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        muscle['name'],
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.white70 : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationsStrip(
      List<String> recommendations, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              const Icon(
                Icons.lightbulb,
                color: AppTheme.warmAmber,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Train Today',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 40,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: recommendations.length,
            itemBuilder: (context, index) {
              final muscle = recommendations[index];
              final isSelected = _selectedMuscles.contains(muscle);
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(muscle),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedMuscles.add(muscle);
                      } else {
                        _selectedMuscles.remove(muscle);
                      }
                    });
                  },
                  selectedColor: AppTheme.softMint.withValues(alpha: 0.3),
                  checkmarkColor: AppTheme.softMint,
                  backgroundColor: isDark
                      ? Colors.white.withValues(alpha: 0.05)
                      : Colors.grey.shade200,
                  labelStyle: TextStyle(
                    color: isSelected
                        ? AppTheme.softMint
                        : (isDark ? Colors.white70 : Colors.black87),
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ).animate().fadeIn(delay: (index * 50).ms);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMuscleRow({
    required Map<String, dynamic> muscle,
    required bool isDark,
    required int index,
  }) {
    final String name = muscle['name'];
    final double recovery = muscle['recovery'];
    final int daysAgo = muscle['daysAgo'];
    final Color statusColor = _getStatusColor(recovery);
    final bool isSelected = _selectedMuscles.contains(name);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: InkWell(
        onTap: () {
          setState(() {
            if (isSelected) {
              _selectedMuscles.remove(name);
            } else {
              _selectedMuscles.add(name);
            }
          });
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isSelected
                  ? [
                      statusColor.withValues(alpha: 0.15),
                      statusColor.withValues(alpha: 0.05),
                    ]
                  : isDark
                      ? [
                          Colors.white.withValues(alpha: 0.05),
                          Colors.white.withValues(alpha: 0.02),
                        ]
                      : [
                          Colors.white,
                          Colors.grey.shade50,
                        ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? statusColor.withValues(alpha: 0.5)
                  : (isDark
                      ? Colors.white.withValues(alpha: 0.1)
                      : Colors.grey.withValues(alpha: 0.2)),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              // Status Indicator
              Icon(
                _getStatusIcon(recovery),
                color: statusColor,
                size: 20,
              ),
              const SizedBox(width: 12),

              // Muscle Name
              SizedBox(
                width: 80,
                child: Text(
                  name,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ),

              // Recovery Progress Bar
              Expanded(
                child: Stack(
                  children: [
                    Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.1)
                            : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    FractionallySizedBox(
                      widthFactor: recovery,
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              statusColor,
                              statusColor.withValues(alpha: 0.7),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    )
                        .animate()
                        .scaleX(
                          duration: 800.ms,
                          delay: (index * 50).ms,
                          curve: Curves.easeOutCubic,
                          alignment: Alignment.centerLeft,
                        )
                        .fadeIn(delay: (index * 50).ms),
                  ],
                ),
              ),

              const SizedBox(width: 12),

              // Recovery Percentage
              SizedBox(
                width: 45,
                child: Text(
                  '${(recovery * 100).toInt()}%',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),

              const SizedBox(width: 12),

              // Days Ago
              SizedBox(
                width: 50,
                child: Text(
                  '${daysAgo}d ago',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.white60 : Colors.black54,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),

              const SizedBox(width: 12),

              // Checkbox
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: isSelected ? statusColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isSelected
                        ? statusColor
                        : (isDark
                            ? Colors.white.withValues(alpha: 0.3)
                            : Colors.grey),
                    width: 2,
                  ),
                ),
                child: isSelected
                    ? const Icon(
                        Icons.check,
                        size: 16,
                        color: Colors.white,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ).animate().fadeIn(delay: (index * 50).ms).slideX(
            begin: 0.2,
            end: 0,
            duration: 400.ms,
            delay: (index * 50).ms,
            curve: Curves.easeOutCubic,
          ),
    );
  }

  Widget _buildBottomActionBar(bool isDark) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [
                    const Color(0xFF0A0E21).withValues(alpha: 0.0),
                    const Color(0xFF0A0E21),
                    const Color(0xFF0A0E21),
                  ]
                : [
                    Colors.grey.shade50.withValues(alpha: 0.0),
                    Colors.grey.shade50,
                    Colors.grey.shade50,
                  ],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Duration Picker
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.1)
                    : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [30, 45, 60, 90].map((duration) {
                  final isSelected = _selectedDuration == duration;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() => _selectedDuration = duration);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          gradient: isSelected
                              ? AppTheme.primaryGradient
                              : null,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '$duration min',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isSelected
                                ? Colors.white
                                : (isDark ? Colors.white70 : Colors.black87),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 12),

            // Generate Workout Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isGenerating ? null : _generateWorkout,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Ink(
                  decoration: BoxDecoration(
                    gradient: _isGenerating
                        ? LinearGradient(
                            colors: [
                              Colors.grey.shade400,
                              Colors.grey.shade500,
                            ],
                          )
                        : AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Container(
                    alignment: Alignment.center,
                    child: _isGenerating
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.fitness_center,
                                  color: Colors.white),
                              const SizedBox(width: 12),
                              Text(
                                _selectedMuscles.isEmpty
                                    ? 'Select Muscles First'
                                    : 'Generate Workout (${_selectedMuscles.length} groups)',
                                style: const TextStyle(
                                  fontSize: 16,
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
          ],
        ),
      ),
    );
  }
}

// Custom Painter for Recovery Ring
class RecoveryRingPainter extends CustomPainter {
  final List<Map<String, dynamic>> muscleGroups;
  final String? highlightedMuscle;
  final double animationValue;

  RecoveryRingPainter({
    required this.muscleGroups,
    this.highlightedMuscle,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 20;
    const strokeWidth = 16.0;

    // Background ring
    final bgPaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bgPaint);

    // Calculate total for proportional segments
    final totalRecovery = muscleGroups.fold<double>(
      0.0,
      (sum, m) => sum + (m['recovery'] as double),
    );

    double startAngle = -math.pi / 2; // Start at top

    for (var muscle in muscleGroups) {
      final recovery = muscle['recovery'] as double;
      final sweepAngle = (recovery / totalRecovery) * 2 * math.pi;
      final color = muscle['color'] as Color;

      final isHighlighted = highlightedMuscle == null ||
          highlightedMuscle == muscle['name'];

      final paint = Paint()
        ..color = isHighlighted ? color : color.withValues(alpha: 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isHighlighted ? strokeWidth + 4 : strokeWidth
        ..strokeCap = StrokeCap.round;

      final rect = Rect.fromCircle(center: center, radius: radius);

      canvas.drawArc(
        rect,
        startAngle,
        sweepAngle * animationValue,
        false,
        paint,
      );

      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(RecoveryRingPainter oldDelegate) {
    return oldDelegate.highlightedMuscle != highlightedMuscle ||
        oldDelegate.animationValue != animationValue;
  }
}

// Workout Preview Dialog
class _WorkoutPreviewDialog extends StatelessWidget {
  final List<dynamic> exercises;
  final List<String> muscleGroups;
  final int duration;
  final VoidCallback onSave;

  const _WorkoutPreviewDialog({
    required this.exercises,
    required this.muscleGroups,
    required this.duration,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1A1F3A) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.1),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.fitness_center, color: Colors.white),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Workout Preview',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '${exercises.length} exercises • $duration min',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),

            // Exercise List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: exercises.length,
                itemBuilder: (context, index) {
                  final exercise = exercises[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.05)
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${index + 1}. ${exercise.name}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _buildBadge(
                              '${exercise.sets} sets',
                              AppTheme.vibrantBlue,
                            ),
                            const SizedBox(width: 8),
                            _buildBadge(
                              '${exercise.reps} reps',
                              AppTheme.softMint,
                            ),
                            const SizedBox(width: 8),
                            _buildBadge(
                              exercise.muscleGroup,
                              AppTheme.deepPurple,
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Actions
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: BorderSide(
                          color: isDark ? Colors.white30 : Colors.grey,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          color: isDark ? Colors.white70 : Colors.black87,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onSave,
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Ink(
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          alignment: Alignment.center,
                          child: const Text(
                            'Save Workout',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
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
  }

  Widget _buildBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
