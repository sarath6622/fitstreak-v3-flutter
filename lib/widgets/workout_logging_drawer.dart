import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class WorkoutLoggingDrawer extends StatefulWidget {
  final String exerciseName;
  final int exerciseIndex;
  final int totalSets;
  final String targetMuscle;
  final String equipment;
  final List<bool> completedSets;
  final List<double> weights;
  final List<int> reps;
  final Map<String, dynamic>? lastWorkoutData;
  final Function(int setIndex, double weight, int reps, bool completed) onSetUpdate;
  final VoidCallback onClose;
  final VoidCallback? onFinishExercise;

  const WorkoutLoggingDrawer({
    Key? key,
    required this.exerciseName,
    required this.exerciseIndex,
    required this.totalSets,
    required this.targetMuscle,
    required this.equipment,
    required this.completedSets,
    required this.weights,
    required this.reps,
    this.lastWorkoutData,
    required this.onSetUpdate,
    required this.onClose,
    this.onFinishExercise,
  }) : super(key: key);

  @override
  State<WorkoutLoggingDrawer> createState() => _WorkoutLoggingDrawerState();
}

class _WorkoutLoggingDrawerState extends State<WorkoutLoggingDrawer> {
  int? _activeSetIndex;
  bool _sameWeightMode = false;

  @override
  void initState() {
    super.initState();
    // Set first incomplete set as active
    _activeSetIndex = widget.completedSets.indexWhere((c) => !c);
    if (_activeSetIndex == -1) _activeSetIndex = 0;
  }

  int get completedCount => widget.completedSets.where((c) => c).length;
  int get progressPercent => (completedCount / widget.totalSets * 100).round();

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppTheme.darkBgStart,
                AppTheme.darkBgEnd,
              ],
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(
              color: Colors.white.withOpacity(0.1),
              width: 1,
            ),
          ),
          child: Column(
            children: [
              // Drag Handle
              _buildDragHandle(),

              // Header with close button
              _buildHeader(),

              // Progress Indicator
              _buildProgressIndicator(),

              // Historical Data Card
              if (widget.lastWorkoutData != null) _buildHistoricalDataCard(),

              // AI Recommendation Card
              if (widget.lastWorkoutData != null) _buildRecommendationCard(),

              // Quick Actions
              _buildQuickActions(),

              // Scrollable Sets
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                  itemCount: widget.totalSets,
                  itemBuilder: (context, index) => _buildSetCard(index),
                ),
              ),

              // Bottom Actions
              _buildBottomActions(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDragHandle() {
    return Container(
      margin: const EdgeInsets.only(top: 12, bottom: 8),
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.3),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.exerciseName,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        widget.targetMuscle.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Icon(
                      Icons.fitness_center,
                      size: 16,
                      color: AppTheme.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      widget.equipment,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: widget.onClose,
            icon: const Icon(Icons.close, color: Colors.white, size: 28),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withOpacity(0.1),
              padding: const EdgeInsets.all(12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.vibrantBlue.withOpacity(0.15),
            AppTheme.deepPurple.withOpacity(0.15),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.vibrantBlue.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$progressPercent%',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$completedCount/${widget.totalSets} sets completed',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                // Linear progress bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: completedCount / widget.totalSets,
                    backgroundColor: Colors.white.withOpacity(0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      progressPercent < 30
                          ? Colors.grey.shade400
                          : progressPercent < 70
                              ? AppTheme.warmAmber
                              : AppTheme.softMint,
                    ),
                    minHeight: 6,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  completedCount == widget.totalSets
                      ? 'All sets done! 🔥'
                      : 'Keep pushing!',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoricalDataCard() {
    final lastWeights = (widget.lastWorkoutData!['weight'] as List<dynamic>?)?.map((e) => (e as num).toDouble()).toList();
    final lastReps = (widget.lastWorkoutData!['repsPerSet'] as List<dynamic>?)?.map((e) => (e as num).toInt()).toList();
    final lastDate = widget.lastWorkoutData!['completedDate'] as String? ?? 'Nov 3, 2025';

    if (lastWeights == null || lastWeights.isEmpty) return const SizedBox();

    final avgWeight = lastWeights.reduce((a, b) => a + b) / lastWeights.length;
    final avgReps = lastReps != null && lastReps.isNotEmpty
        ? (lastReps.reduce((a, b) => a + b) / lastReps.length).round()
        : 0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.12),
            Colors.white.withOpacity(0.06),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.history_rounded,
                size: 20,
                color: AppTheme.vibrantBlue,
              ),
              const SizedBox(width: 8),
              Text(
                'LAST WORKOUT',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.vibrantBlue,
                  letterSpacing: 1,
                ),
              ),
              const Spacer(),
              Text(
                lastDate,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textTertiary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Summary of last workout
          Text(
            '${lastWeights.length} × ${avgWeight.toStringAsFixed(1)}kg × $avgReps reps',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          // Detailed sets view
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(
              lastWeights.length > 4 ? 4 : lastWeights.length,
              (i) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.15),
                    width: 1,
                  ),
                ),
                child: Text(
                  'Set ${i + 1}: ${lastWeights[i].toStringAsFixed(1)}kg × ${lastReps?[i] ?? 0}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Use Last Workout Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                HapticFeedback.mediumImpact();
                if (lastWeights != null && lastReps != null) {
                  setState(() {
                    for (int i = 0; i < widget.totalSets; i++) {
                      if (i < lastWeights.length) {
                        widget.onSetUpdate(i, lastWeights[i], lastReps[i], false);
                      }
                    }
                  });
                }
              },
              icon: const Icon(Icons.replay_rounded, size: 20),
              label: const Text(
                'Use Last Workout',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                shadowColor: Colors.transparent,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: AppTheme.vibrantBlue.withOpacity(0.5),
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationCard() {
    final lastWeights = (widget.lastWorkoutData!['weight'] as List<dynamic>?)?.map((e) => (e as num).toDouble()).toList();
    final lastReps = (widget.lastWorkoutData!['repsPerSet'] as List<dynamic>?)?.map((e) => (e as num).toInt()).toList();

    if (lastWeights == null || lastWeights.isEmpty) return const SizedBox();

    final avgWeight = lastWeights.reduce((a, b) => a + b) / lastWeights.length;
    final avgReps = lastReps!.reduce((a, b) => a + b) / lastReps.length;
    final suggestedWeight = (avgWeight * 1.025).roundToDouble();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.warmAmber.withOpacity(0.2),
            AppTheme.warmAmber.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.warmAmber.withOpacity(0.4),
          width: 1.5,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            // Apply recommendation to all sets
            HapticFeedback.mediumImpact();
            setState(() {
              for (int i = 0; i < widget.totalSets; i++) {
                widget.onSetUpdate(i, suggestedWeight, avgReps.round(), false);
              }
            });
          },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.auto_awesome,
                      size: 18,
                      color: AppTheme.warmAmber,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'PROGRESSIVE OVERLOAD',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.warmAmber,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Try: ${widget.totalSets}×${suggestedWeight.toStringAsFixed(1)}kg×${avgReps.round()} reps',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tap to apply this recommendation to all sets',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            setState(() {
              _sameWeightMode = !_sameWeightMode;
            });
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              gradient: _sameWeightMode
                  ? AppTheme.primaryGradient
                  : LinearGradient(
                      colors: [
                        Colors.white.withOpacity(0.1),
                        Colors.white.withOpacity(0.05),
                      ],
                    ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _sameWeightMode
                    ? AppTheme.vibrantBlue.withOpacity(0.5)
                    : Colors.white.withOpacity(0.15),
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _sameWeightMode ? Icons.link : Icons.link_off,
                  size: 20,
                  color: Colors.white,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _sameWeightMode ? 'Same Weight: ON' : 'Same Weight: OFF',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _sameWeightMode
                            ? 'Weight will auto-copy to next sets'
                            : 'Tap to enable auto-copy weight',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (_sameWeightMode)
                  Icon(
                    Icons.check_circle,
                    size: 24,
                    color: AppTheme.softMint,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            gradient: isActive
                ? AppTheme.primaryGradient
                : LinearGradient(
                    colors: [
                      Colors.white.withOpacity(0.1),
                      Colors.white.withOpacity(0.05),
                    ],
                  ),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isActive
                  ? AppTheme.vibrantBlue.withOpacity(0.5)
                  : Colors.white.withOpacity(0.15),
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: Colors.white),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSetCard(int setIndex) {
    final isCompleted = widget.completedSets[setIndex];
    final isActive = _activeSetIndex == setIndex;
    final weight = widget.weights[setIndex];
    final reps = widget.reps[setIndex];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: isCompleted
            ? LinearGradient(
                colors: [
                  AppTheme.softMint.withOpacity(0.2),
                  AppTheme.softMint.withOpacity(0.1),
                ],
              )
            : isActive
                ? LinearGradient(
                    colors: [
                      AppTheme.vibrantBlue.withOpacity(0.15),
                      AppTheme.deepPurple.withOpacity(0.15),
                    ],
                  )
                : LinearGradient(
                    colors: [
                      Colors.white.withOpacity(0.08),
                      Colors.white.withOpacity(0.04),
                    ],
                  ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCompleted
              ? AppTheme.softMint.withOpacity(0.5)
              : isActive
                  ? AppTheme.vibrantBlue.withOpacity(0.5)
                  : Colors.white.withOpacity(0.15),
          width: isCompleted || isActive ? 2 : 1,
        ),
      ),
      child: Column(
        children: [
          // Set Number and Completion
          Row(
            children: [
              // Set Badge
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  gradient: isCompleted
                      ? AppTheme.greenGradient
                      : isActive
                          ? AppTheme.primaryGradient
                          : LinearGradient(
                              colors: [
                                Colors.white.withOpacity(0.12),
                                Colors.white.withOpacity(0.08),
                              ],
                            ),
                  shape: BoxShape.circle,
                  boxShadow: isCompleted || isActive
                      ? [
                          BoxShadow(
                            color: (isCompleted ? AppTheme.softMint : AppTheme.vibrantBlue)
                                .withOpacity(0.3),
                            blurRadius: 12,
                            spreadRadius: 2,
                          ),
                        ]
                      : [],
                ),
                child: Center(
                  child: isCompleted
                      ? const Icon(Icons.check, color: Colors.white, size: 28)
                      : Text(
                          '${setIndex + 1}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 16),
              // Set Label
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SET ${setIndex + 1}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: isActive ? AppTheme.vibrantBlue : AppTheme.textSecondary,
                        letterSpacing: 1,
                      ),
                    ),
                    if (isCompleted)
                      Text(
                        'Completed',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.softMint,
                        ),
                      )
                    else if (isActive)
                      Text(
                        'Active',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.vibrantBlue,
                        ),
                      ),
                  ],
                ),
              ),
              // Complete Button
              if (!isCompleted && weight > 0 && reps > 0)
                IconButton(
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    widget.onSetUpdate(setIndex, weight, reps, true);
                    setState(() {
                      // Move to next set
                      if (setIndex < widget.totalSets - 1) {
                        _activeSetIndex = setIndex + 1;
                      }
                    });
                  },
                  icon: const Icon(Icons.check_circle_outline),
                  color: AppTheme.softMint,
                  iconSize: 32,
                ),
            ],
          ),

          const SizedBox(height: 20),

          // Weight and Reps Inputs
          Row(
            children: [
              // Weight
              Expanded(
                child: _buildLargeInputField(
                  label: 'WEIGHT (KG)',
                  value: weight > 0 ? weight.toStringAsFixed(1) : '--',
                  onTap: () => _showNumberInput(
                    context,
                    'Enter Weight (kg)',
                    weight,
                    (value) {
                      widget.onSetUpdate(setIndex, value, reps, false);
                      if (_sameWeightMode && setIndex < widget.totalSets - 1) {
                        // Copy weight to next sets
                        for (int i = setIndex + 1; i < widget.totalSets; i++) {
                          widget.onSetUpdate(i, value, widget.reps[i], false);
                        }
                      }
                      setState(() => _activeSetIndex = setIndex);
                    },
                  ),
                  isCompleted: isCompleted,
                ),
              ),
              const SizedBox(width: 16),
              // Reps
              Expanded(
                child: _buildLargeInputField(
                  label: 'REPS',
                  value: reps > 0 ? '$reps' : '--',
                  onTap: () => _showNumberInput(
                    context,
                    'Enter Reps',
                    reps.toDouble(),
                    (value) {
                      widget.onSetUpdate(setIndex, weight, value.toInt(), false);
                      setState(() => _activeSetIndex = setIndex);
                    },
                    isInteger: true,
                  ),
                  isCompleted: isCompleted,
                ),
              ),
            ],
          ),

          // Copy from previous set
          if (setIndex > 0 && !isCompleted && widget.weights[setIndex - 1] > 0)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: TextButton.icon(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  widget.onSetUpdate(
                    setIndex,
                    widget.weights[setIndex - 1],
                    widget.reps[setIndex - 1],
                    false,
                  );
                  setState(() {});
                },
                icon: const Icon(Icons.content_copy, size: 16),
                label: Text(
                  'Same as Set ${setIndex}',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.vibrantBlue,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLargeInputField({
    required String label,
    required String value,
    required VoidCallback onTap,
    required bool isCompleted,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: AppTheme.textSecondary,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isCompleted ? null : onTap,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              height: 70,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.12),
                    Colors.white.withOpacity(0.08),
                  ],
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                  width: 1.5,
                ),
              ),
              child: Center(
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    color: isCompleted
                        ? AppTheme.textSecondary
                        : Colors.white,
                    height: 1,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomActions() {
    final allSetsCompleted = completedCount == widget.totalSets;
    final hasProgress = completedCount > 0;

    // Dynamic button text and style based on progress
    String buttonText;
    Gradient buttonGradient;
    Color shadowColor;

    if (completedCount == 0) {
      buttonText = 'Skip Exercise';
      buttonGradient = LinearGradient(
        colors: [
          Colors.white.withOpacity(0.15),
          Colors.white.withOpacity(0.1),
        ],
      );
      shadowColor = Colors.transparent;
    } else if (allSetsCompleted) {
      buttonText = 'Finish Exercise ✓';
      buttonGradient = AppTheme.greenGradient;
      shadowColor = AppTheme.softMint;
    } else {
      buttonText = 'Save Progress';
      buttonGradient = AppTheme.primaryGradient;
      shadowColor = AppTheme.vibrantBlue;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            AppTheme.darkBgStart,
            AppTheme.darkBgStart.withOpacity(0.0),
          ],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Add Set Button (only show if at least one set is completed)
            if (hasProgress && !allSetsCompleted)
              OutlinedButton.icon(
                onPressed: () {
                  // Add set functionality would go here
                  HapticFeedback.lightImpact();
                },
                icon: const Icon(Icons.add, size: 20),
                label: const Text(
                  'Add Another Set',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withOpacity(0.3), width: 1.5),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            if (hasProgress && !allSetsCompleted) const SizedBox(height: 12),

            // Primary CTA with dynamic text
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  if (allSetsCompleted && widget.onFinishExercise != null) {
                    widget.onFinishExercise!();
                  } else {
                    widget.onClose();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: completedCount == 0
                        ? BorderSide(color: Colors.white.withOpacity(0.3), width: 1.5)
                        : BorderSide.none,
                  ),
                ),
                child: Ink(
                  decoration: BoxDecoration(
                    gradient: buttonGradient,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: shadowColor != Colors.transparent
                        ? [
                            BoxShadow(
                              color: shadowColor.withOpacity(0.4),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : [],
                  ),
                  child: Center(
                    child: Text(
                      buttonText,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 0.3,
                      ),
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

  void _showNumberInput(
    BuildContext context,
    String title,
    double currentValue,
    Function(double) onSubmit, {
    bool isInteger = false,
  }) {
    final textController = TextEditingController(
      text: currentValue > 0
          ? (isInteger ? currentValue.toInt().toString() : currentValue.toStringAsFixed(1))
          : '',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.darkBgStart,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        content: TextField(
          controller: textController,
          keyboardType: TextInputType.numberWithOptions(decimal: !isInteger),
          autofocus: true,
          style: const TextStyle(
            fontSize: 48,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
          textAlign: TextAlign.center,
          decoration: InputDecoration(
            hintText: '0',
            hintStyle: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.w900,
              color: Colors.white.withOpacity(0.3),
            ),
            filled: true,
            fillColor: Colors.white.withOpacity(0.08),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.2), width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppTheme.vibrantBlue, width: 2),
            ),
          ),
          onSubmitted: (value) {
            final parsedValue = double.tryParse(value) ?? 0;
            HapticFeedback.lightImpact();
            onSubmit(parsedValue);
            Navigator.pop(context);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              final parsedValue = double.tryParse(textController.text) ?? 0;
              HapticFeedback.mediumImpact();
              onSubmit(parsedValue);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              padding: EdgeInsets.zero,
            ),
            child: Ink(
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                child: const Text(
                  'Done',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
