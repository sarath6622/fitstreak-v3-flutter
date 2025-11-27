import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/tracking_models.dart';
import '../services/workout_service.dart'; // For WorkoutExercise model
import '../models/workout_exercise.dart';
import '../services/firebase_auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/rest_timer_widget.dart';
import '../screens/exercise_progress_screen.dart';

class ExerciseTrackingScreen extends StatefulWidget {
  final WorkoutExercise exercise;
  final WorkoutHistory? lastWorkout;
  final Function(List<SetData>)? onUpdate;
  final List<bool>? initialCompletedSets;
  final List<double>? initialWeights;
  final List<int>? initialReps;

  const ExerciseTrackingScreen({
    super.key,
    required this.exercise,
    this.lastWorkout,
    this.onUpdate,
    this.initialCompletedSets,
    this.initialWeights,
    this.initialReps,
  });

  @override
  State<ExerciseTrackingScreen> createState() => _ExerciseTrackingScreenState();
}

class _ExerciseTrackingScreenState extends State<ExerciseTrackingScreen> {
  // Controllers
  final _weightController = TextEditingController();
  final _repsController = TextEditingController();
  final _notesController = TextEditingController();

  // State
  int _currentSet = 1;
  List<SetData> _completedSets = [];
  AISuggestion? _aiSuggestion;
  bool _showNotes = false;
  bool _weightFocused = false;
  bool _repsFocused = false;
  int _restDuration = 90;
  Timer? _workoutTimer;
  int _elapsedSeconds = 0;

  // Helper to detect bodyweight exercises
  bool get isBodyweightExercise {
    final exerciseName = widget.exercise.name.toLowerCase();
    final equipment = widget.exercise.equipment.map((e) => e.toLowerCase()).toList();
    
    // Check equipment
    if (equipment.contains('bodyweight') || equipment.contains('body weight')) {
      return true;
    }
    
    // Check common bodyweight exercise names
    final bodyweightKeywords = [
      'push-up', 'push up', 'pushup',
      'pull-up', 'pull up', 'pullup',
      'chin-up', 'chin up', 'chinup',
      'dip', 'dips',
      'plank',
      'sit-up', 'sit up', 'situp',
      'crunch',
      'burpee',
      'jumping jack',
      'mountain climber',
    ];
    
    return bodyweightKeywords.any((keyword) => exerciseName.contains(keyword));
  }

  @override
  void initState() {
    super.initState();
    _initializeState();
    _generateAISuggestion();
    _startWorkoutTimer();
    // _prefillFirstSet(); // Moved to _initializeState logic
  }

  void _initializeState() {
    if (widget.initialCompletedSets != null) {
      for (int i = 0; i < widget.initialCompletedSets!.length; i++) {
        if (widget.initialCompletedSets![i]) {
          _completedSets.add(SetData(
            setNumber: i + 1,
            weight: widget.initialWeights?[i] ?? 0.0,
            reps: widget.initialReps?[i] ?? 0,
            timestamp: DateTime.now(),
          ));
        }
      }
      _currentSet = _completedSets.length + 1;
    }
    
    // Prefill current set
    if (_currentSet <= widget.exercise.sets) {
       // Skip weight prefilling for bodyweight exercises
       if (!isBodyweightExercise) {
         if (_aiSuggestion != null) {
           _weightController.text = _aiSuggestion!.weight.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
         } else if (widget.lastWorkout != null && widget.lastWorkout!.sets.length >= _currentSet) {
           // Try to match set number
           final lastSet = widget.lastWorkout!.sets[_currentSet - 1];
           _weightController.text = lastSet.weight.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
         } else if (_completedSets.isNotEmpty) {
           // Copy previous set
           _weightController.text = _completedSets.last.weight.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
         }
       }
    }
  }

  void _generateAISuggestion() {
    if (widget.lastWorkout != null && widget.lastWorkout!.sets.isNotEmpty) {
      final lastSet = widget.lastWorkout!.sets.first;
      
      // Progressive overload logic
      if (lastSet.reps >= 10) {
        _aiSuggestion = AISuggestion(
          weight: lastSet.weight + 2.5,
          reps: '8-10',
          reasoning: 'You hit ${lastSet.reps} reps at ${lastSet.weight}kg last time. +2.5kg maintains progressive overload.',
        );
      } else if (lastSet.reps <= 6) {
        _aiSuggestion = AISuggestion(
          weight: lastSet.weight - 2.5,
          reps: '8-10',
          reasoning: 'You only managed ${lastSet.reps} reps last time. -2.5kg will help you hit the target rep range.',
        );
      } else {
        _aiSuggestion = AISuggestion(
          weight: lastSet.weight,
          reps: '${lastSet.reps + 1}-${lastSet.reps + 2}',
          reasoning: 'You\'re in the sweet spot. Try adding 1-2 reps this time.',
        );
      }
    } else {
       // Beginner suggestion
       _aiSuggestion = AISuggestion(
          weight: 20.0, // Default start
          reps: '10-12',
          reasoning: 'Start light to master the form.',
        );
    }
  }

  void _prefillFirstSet() {
    if (_aiSuggestion != null) {
      _weightController.text = _aiSuggestion!.weight.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
    } else if (widget.lastWorkout != null && widget.lastWorkout!.sets.isNotEmpty) {
      _weightController.text = widget.lastWorkout!.sets.first.weight.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
    }
  }

  void _startWorkoutTimer() {
    _workoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) setState(() => _elapsedSeconds++);
    });
  }

  double get totalVolume {
    return _completedSets.fold(0, (sum, set) => sum + (set.weight * set.reps));
  }

  bool _isValidInput() {
    // For bodyweight exercises, only validate reps
    if (isBodyweightExercise) {
      final reps = int.tryParse(_repsController.text);
      return reps != null && reps > 0 && reps <= 50;
    }
    
    // For weighted exercises, validate both weight and reps
    final weight = double.tryParse(_weightController.text);
    final reps = int.tryParse(_repsController.text);
    return weight != null && weight > 0 && reps != null && reps > 0 && reps <= 50;
  }

  @override
  void dispose() {
    _weightController.dispose();
    _repsController.dispose();
    _notesController.dispose();
    _workoutTimer?.cancel();
    super.dispose();
  }

  // --- Actions ---

  void _adjustWeight(double delta) {
    final current = double.tryParse(_weightController.text) ?? 0;
    final newValue = (current + delta).clamp(0, 500);
    _weightController.text = newValue.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
    setState(() {});
    HapticFeedback.lightImpact();
  }

  void _copyLastSet() {
    if (widget.lastWorkout != null && widget.lastWorkout!.sets.isNotEmpty) {
      final lastSet = widget.lastWorkout!.sets.first;
      _weightController.text = lastSet.weight.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
      _repsController.text = lastSet.reps.toString();
      setState(() {});
      HapticFeedback.mediumImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Copied: ${lastSet.weight}kg × ${lastSet.reps} reps')),
      );
    }
  }

  void _applyAISuggestion() {
    if (_aiSuggestion != null) {
      _weightController.text = _aiSuggestion!.weight.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
      setState(() {
        _aiSuggestion = null; // Dismiss after using
      });
      HapticFeedback.mediumImpact();
    }
  }

  Future<void> _logSet() async {
    if (!_isValidInput()) return;

    final weight = isBodyweightExercise ? 0.0 : double.parse(_weightController.text);
    final reps = int.parse(_repsController.text);

    final setData = SetData(
      setNumber: _currentSet,
      weight: weight,
      reps: reps,
      notes: _notesController.text.isEmpty ? null : _notesController.text,
      timestamp: DateTime.now(),
    );

    // Haptic feedback
    HapticFeedback.heavyImpact();

    // Show success animation
    await _showSetCompletedAnimation();

    // Start rest timer
    _startRestTimer(_restDuration);

    // Update state
    setState(() {
      _completedSets.add(setData);
      _currentSet++;
      // Keep weight, clear reps for next set usually
      // _weightController.clear(); 
      _repsController.clear();
      _notesController.clear();
    });

    // Notify parent
    widget.onUpdate?.call(_completedSets);
  }

  void _startRestTimer(int duration) {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (context) => RestTimerWidget(
        duration: duration,
        onComplete: () {
          Navigator.pop(context);
          HapticFeedback.heavyImpact();
        },
        onSkip: () => Navigator.pop(context),
      ),
    );
  }

  Future<void> _showSetCompletedAnimation() async {
    // Simple overlay or toast, but prompt asked for specific animation.
    // Implementing a quick overlay
    await showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.transparent,
      builder: (context) => Center(
        child: TweenAnimationBuilder(
          tween: Tween<double>(begin: 0, end: 1),
          duration: const Duration(milliseconds: 600),
          builder: (context, value, child) {
            return Transform.scale(
              scale: value,
              child: Opacity(
                opacity: (1 - value).clamp(0.0, 1.0), // Fade out
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: const BoxDecoration(
                    color: Color(0xFF00C853),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, color: Colors.white, size: 60),
                ),
              ),
            );
          },
          onEnd: () => Navigator.pop(context),
        ),
      ),
    );
  }

  Future<void> _showEditSetDialog(int index) async {
    final set = _completedSets[index];
    final weightController = TextEditingController(text: set.weight.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), ''));
    final repsController = TextEditingController(text: set.reps.toString());
    final notesController = TextEditingController(text: set.notes ?? '');

    await showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Edit Set ${set.setNumber}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white54),
                    onPressed: () => Navigator.pop(context),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              
              if (!isBodyweightExercise) ...[
                _buildModernInput('Weight (kg)', weightController, isWeight: true),
                const SizedBox(height: 16),
              ],
              
              _buildModernInput('Reps', repsController),
              const SizedBox(height: 16),
              
              // Notes Input
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Notes', style: TextStyle(fontSize: 12, color: Colors.white54)),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withOpacity(0.05)),
                    ),
                    child: TextField(
                      controller: notesController,
                      style: const TextStyle(color: Colors.white),
                      maxLines: 2,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.all(16),
                        hintText: 'Add a note...',
                        hintStyle: TextStyle(color: Colors.white38),
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        // Optional: Add delete functionality here
                        Navigator.pop(context);
                      },
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        final newWeight = double.tryParse(weightController.text) ?? set.weight;
                        final newReps = int.tryParse(repsController.text) ?? set.reps;
                        
                        setState(() {
                          _completedSets[index] = SetData(
                            setNumber: set.setNumber,
                            weight: newWeight,
                            reps: newReps,
                            notes: notesController.text.isEmpty ? null : notesController.text,
                            timestamp: set.timestamp,
                          );
                        });
                        
                        widget.onUpdate?.call(_completedSets);
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryPurple,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: const Text('Save Changes', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModernInput(String label, TextEditingController controller, {bool isWeight = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.white54)),
        const SizedBox(height: 8),
        Container(
          height: 56,
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: Center(
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.numberWithOptions(decimal: isWeight),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ),
      ],
    );
  }



  // --- UI Builders ---

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? Colors.black : const Color(0xFFF5F5F7),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          children: [
          // Handle bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withOpacity(0.2) : Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.exercise.name,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                      Text(
                        '${widget.exercise.muscleGroup} • ${widget.exercise.sets} sets',
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? Colors.white70 : Colors.black54,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ],
                  ),
                ),
                  // Graph Icon
                  IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF7C3AED).withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.show_chart, size: 20, color: Color(0xFF7C3AED)),
                    ),
                    onPressed: () {
                      final userId = Provider.of<FirebaseAuthService>(context, listen: false).currentUser?.uid;
                      if (userId == null) return;

                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (context) => DraggableScrollableSheet(
                          initialChildSize: 0.95,
                          minChildSize: 0.5,
                          maxChildSize: 0.95,
                          builder: (context, scrollController) {
                            return FutureBuilder<List<WorkoutHistory>>(
                              future: WorkoutService().getExerciseHistory(userId, widget.exercise.name),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState == ConnectionState.waiting) {
                                  return Container(
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).scaffoldBackgroundColor,
                                      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                                    ),
                                    child: const Center(
                                      child: CircularProgressIndicator(color: Color(0xFF7C3AED)),
                                    ),
                                  );
                                }
                                
                                if (snapshot.hasError) {
                                  return Container(
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).scaffoldBackgroundColor,
                                      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                                    ),
                                    child: Center(
                                      child: Text(
                                        'Error loading history',
                                        style: TextStyle(color: Colors.white.withOpacity(0.5)),
                                      ),
                                    ),
                                  );
                                }

                                return ExerciseProgressScreen(
                                  exerciseName: widget.exercise.name,
                                  history: snapshot.data ?? [],
                                  scrollController: scrollController,
                                );
                              },
                            );
                          },
                        ),
                      );
                    },
                  ),
                IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey[200],
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, size: 20),
                  ),
                  onPressed: () => Navigator.pop(context, _completedSets),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 100),
              children: [
                // Completed Sets
                ..._completedSets.asMap().entries.map((entry) => _buildCompletedSetCard(entry.value, isDark, index: entry.key)),

                // Active Set (if not finished)
                if (_currentSet <= widget.exercise.sets)
                  _buildActiveSetCard(isDark),

                // Upcoming Sets
                for (int i = _currentSet + 1; i <= widget.exercise.sets; i++)
                  _buildLockedSetCard(i, isDark),
              ],
            ),
          ),
          _buildProgressFooter(isDark),
        ],
      ),
    ),
  );
}

  Widget _buildActiveSetCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        border: Border.all(color: AppTheme.primaryPurple, width: 2),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryPurple.withOpacity(0.3),
            blurRadius: 12,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.play_arrow, color: AppTheme.primaryPurple, size: 24),
                  const SizedBox(width: 8),
                  Text('SET $_currentSet OF ${widget.exercise.sets}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.video_library, color: Colors.white70),
                onPressed: () {}, // Placeholder
                tooltip: 'Watch form video',
              ),
            ],
          ),
          
          // Last Workout & AI Recommendation Inline
          if (widget.lastWorkout != null || _aiSuggestion != null)
            const SizedBox(height: 16),
          if (widget.lastWorkout != null || _aiSuggestion != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF334155),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Last Workout Data
                  if (widget.lastWorkout != null && widget.lastWorkout!.sets.isNotEmpty)
                    Row(
                      children: [
                        const Icon(Icons.history, color: Colors.white54, size: 16),
                        const SizedBox(width: 6),
                        const Text(
                          'Last: ',
                          style: TextStyle(color: Colors.white54, fontSize: 12),
                        ),
                        Text(
                          '${widget.lastWorkout!.sets.first.weight}kg × ${widget.lastWorkout!.sets.first.reps} reps',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  
                  // AI Recommendation
                  if (_aiSuggestion != null)
                    if (widget.lastWorkout != null && widget.lastWorkout!.sets.isNotEmpty)
                      const SizedBox(height: 8),
                  if (_aiSuggestion != null)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.lightbulb, color: Color(0xFF3B82F6), size: 16),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Try ${_aiSuggestion!.weight}kg × ${_aiSuggestion!.reps} reps',
                                style: const TextStyle(
                                  color: Color(0xFF3B82F6),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _aiSuggestion!.reasoning,
                                style: const TextStyle(
                                  color: Colors.white54,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: _applyAISuggestion,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text(
                            'Use',
                            style: TextStyle(color: Color(0xFF3B82F6), fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          
          
          const SizedBox(height: 12),
          // Input fields - conditional based on exercise type
          if (isBodyweightExercise)
            // Bodyweight: Only reps input (full width)
            _buildInputDisplay('Reps', _repsController)
          else
            // Weighted: Both weight and reps
            Row(
              children: [
                Expanded(child: _buildInputDisplay('Weight (kg)', _weightController, isWeight: true)),
                const SizedBox(width: 16),
                Expanded(child: _buildInputDisplay('Reps', _repsController)),
              ],
            ),
          const SizedBox(height: 12),
          // Quick adjust buttons - only for weighted exercises
          if (!isBodyweightExercise)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Quick adjust:', style: TextStyle(fontSize: 11, color: Colors.white54)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _buildQuickButton('+1.25', () => _adjustWeight(1.25)),
                    _buildQuickButton('+2.5', () => _adjustWeight(2.5)),
                    _buildQuickButton('+5', () => _adjustWeight(5)),
                    _buildQuickButton('-2.5', () => _adjustWeight(-2.5)),
                    _buildQuickButton('Copy Last', _copyLastSet, isPrimary: true),
                  ],
                ),
              ],
            ),
          if (!isBodyweightExercise) const SizedBox(height: 12),
          Row(
            children: [
              const Text('Rest after set:', style: TextStyle(fontSize: 11, color: Colors.white54)),
              const SizedBox(width: 8),
              DropdownButton<int>(
                value: _restDuration,
                dropdownColor: const Color(0xFF334155),
                style: const TextStyle(color: Colors.white, fontSize: 12),
                items: [60, 90, 120, 180, 240].map((seconds) => 
                  DropdownMenuItem(value: seconds, child: Text('${seconds}s'))
                ).toList(),
                onChanged: (value) => setState(() => _restDuration = value!),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _isValidInput() ? _logSet : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: _isValidInput() ? AppTheme.primaryPurple : const Color(0xFF4B5563),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle, size: 24),
                  SizedBox(width: 8),
                  Text('LOG SET & REST', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputDisplay(String label, TextEditingController controller, {bool isWeight = false}) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.white54)),
        const SizedBox(height: 6),
        Container(
          height: 60,
          decoration: BoxDecoration(
            color: const Color(0xFF334155),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.numberWithOptions(decimal: isWeight),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText: '0',
                hintStyle: TextStyle(color: Colors.white38),
              ),
              onChanged: (_) => setState(() {}), // Trigger rebuild to validate input
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickButton(String label, VoidCallback onPressed, {bool isPrimary = false}) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: isPrimary ? AppTheme.primaryPurple : const Color(0xFF334155),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(label, style: const TextStyle(fontSize: 11, color: Colors.white)),
    );
  }

  Widget _buildLockedSetCard(int setNum, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF334155).withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF4B5563), width: 1),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock, color: Color(0xFF6B7280), size: 24),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('SET $setNum OF ${widget.exercise.sets}', style: const TextStyle(color: Color(0xFF9CA3AF), fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              const Text('Suggested: 50kg × 8-10 reps', style: TextStyle(color: Color(0xFF6B7280), fontSize: 12)),
              Text('Unlocks after completing Set ${setNum - 1}', style: const TextStyle(color: Color(0xFF6B7280), fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCompletedSetCard(SetData set, bool isDark, {int? index}) {
    return GestureDetector(
      onTap: index != null ? () => _showEditSetDialog(index) : null,
      child: Container(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF10B981).withOpacity(0.1),
          border: Border.all(color: const Color(0xFF10B981), width: 1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.check_circle, color: Color(0xFF10B981), size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('SET ${set.setNumber} COMPLETE', style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black)),
                  Text('${set.weight}kg × ${set.reps} reps', style: TextStyle(color: isDark ? Colors.white70 : Colors.black54)),
                  if (set.notes != null)
                    Text('Note: ${set.notes}', style: TextStyle(fontSize: 12, color: isDark ? Colors.white54 : Colors.black38)),
                ],
              ),
            ),
            if (index != null)
              const Icon(Icons.edit, size: 16, color: Color(0xFF10B981)),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressFooter(bool isDark) {
    final mins = _elapsedSeconds ~/ 60;
    final secs = _elapsedSeconds % 60;
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? Colors.black : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(widget.exercise.sets, (index) {
                  final completed = index < _completedSets.length;
                  return Container(
                    width: 12,
                    height: 12,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: completed ? const Color(0xFF10B981) : const Color(0xFF4B5563),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Row(children: [
                  const Icon(Icons.timer, color: Colors.white54, size: 16),
                  const SizedBox(width: 4),
                  Text('${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}', style: const TextStyle(color: Colors.white)),
                ]),
                Row(children: [
                  const Icon(Icons.fitness_center, color: Colors.white54, size: 16),
                  const SizedBox(width: 4),
                  Text('${totalVolume.toStringAsFixed(1)} kg', style: const TextStyle(color: Colors.white)),
                ]),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
