import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class SmartExerciseDrawer extends StatefulWidget {
  final dynamic exercise;
  final int exerciseIndex;
  final List<bool> completedSets;
  final List<double> weights;
  final List<int> reps;
  final Map<String, dynamic>? lastWorkout;
  final Function(List<bool>, List<double>, List<int>) onUpdate;

  const SmartExerciseDrawer({
    super.key,
    required this.exercise,
    required this.exerciseIndex,
    required this.completedSets,
    required this.weights,
    required this.reps,
    required this.lastWorkout,
    required this.onUpdate,
  });

  @override
  State<SmartExerciseDrawer> createState() => _SmartExerciseDrawerState();
}

class _SmartExerciseDrawerState extends State<SmartExerciseDrawer> with SingleTickerProviderStateMixin {
  // State
  late List<bool> _completedSets;
  late List<double> _weights;
  late List<int> _reps;
  int _activeSetIndex = 0;
  
  // Input Controllers
  late TextEditingController _weightController;
  late TextEditingController _repsController;
  final FocusNode _weightFocus = FocusNode();
  final FocusNode _repsFocus = FocusNode();

  // Timer
  Timer? _restTimer;
  int _restSeconds = 0;
  bool _isResting = false;
  static const int _defaultRestTime = 90; // 90 seconds default

  // Animations
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _completedSets = List.from(widget.completedSets);
    _weights = List.from(widget.weights);
    _reps = List.from(widget.reps);
    
    // Find first incomplete set to focus
    _activeSetIndex = _completedSets.indexWhere((completed) => !completed);
    if (_activeSetIndex == -1) _activeSetIndex = _completedSets.length - 1;

    _initializeControllers();

    // Pulse animation for active set
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.02).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  void _initializeControllers() {
    _weightController = TextEditingController(
      text: _weights[_activeSetIndex] > 0 ? _weights[_activeSetIndex].toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '') : '',
    );
    _repsController = TextEditingController(
      text: _reps[_activeSetIndex] > 0 ? _reps[_activeSetIndex].toString() : '',
    );
  }

  @override
  void dispose() {
    _weightController.dispose();
    _repsController.dispose();
    _weightFocus.dispose();
    _repsFocus.dispose();
    _restTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  // --- Logic ---

  void _updateActiveSetData() {
    final weight = double.tryParse(_weightController.text) ?? 0.0;
    final reps = int.tryParse(_repsController.text) ?? 0;

    setState(() {
      _weights[_activeSetIndex] = weight;
      _reps[_activeSetIndex] = reps;
    });
    
    // Propagate changes up
    widget.onUpdate(_completedSets, _weights, _reps);
  }

  void _completeSet() {
    // Validate inputs
    if (_weightController.text.isEmpty || _repsController.text.isEmpty) {
      HapticFeedback.heavyImpact();
      // Shake animation could go here
      return;
    }

    HapticFeedback.mediumImpact();
    _updateActiveSetData();

    setState(() {
      _completedSets[_activeSetIndex] = true;
      
      // Start Rest Timer
      _startRestTimer();

      // Move to next set if available
      if (_activeSetIndex < _completedSets.length - 1) {
        _activeSetIndex++;
        
        // Pre-fill next set with current set's data (smart copy)
        if (_weights[_activeSetIndex] == 0) {
          _weights[_activeSetIndex] = _weights[_activeSetIndex - 1];
          _reps[_activeSetIndex] = _reps[_activeSetIndex - 1];
        }
        
        _initializeControllers();
      }
    });
    
    widget.onUpdate(_completedSets, _weights, _reps);
  }

  void _startRestTimer() {
    _restTimer?.cancel();
    setState(() {
      _isResting = true;
      _restSeconds = _defaultRestTime;
    });

    _restTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        if (_restSeconds > 0) {
          _restSeconds--;
        } else {
          _isResting = false;
          timer.cancel();
          HapticFeedback.vibrate();
        }
      });
    });
  }

  void _skipRest() {
    _restTimer?.cancel();
    setState(() {
      _isResting = false;
    });
  }

  void _adjustWeight(double amount) {
    HapticFeedback.lightImpact();
    double current = double.tryParse(_weightController.text) ?? 0.0;
    current += amount;
    if (current < 0) current = 0;
    
    _weightController.text = current.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
    _updateActiveSetData();
  }

  void _copyLastSet() {
    if (_activeSetIndex > 0) {
      HapticFeedback.lightImpact();
      final prevWeight = _weights[_activeSetIndex - 1];
      final prevReps = _reps[_activeSetIndex - 1];
      
      _weightController.text = prevWeight.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
      _repsController.text = prevReps.toString();
      _updateActiveSetData();
    }
  }

  // --- UI Components ---

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final exerciseName = widget.exercise['name'] as String;
    final target = widget.exercise['reps'] ?? '8-12';

    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF121212) : const Color(0xFFF5F5F7),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        children: [
          _buildHeader(isDark, exerciseName, target),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              itemCount: _completedSets.length,
              itemBuilder: (context, index) {
                if (index == _activeSetIndex && !_completedSets[index]) {
                  return _buildActiveSetCard(index, isDark);
                } else {
                  return _buildInactiveSetCard(index, isDark);
                }
              },
            ),
          ),
          if (_isResting) _buildRestTimerOverlay(isDark),
          _buildBottomBar(isDark),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isDark, String name, String target) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: isDark ? Colors.white24 : Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: isDark ? Colors.white : Colors.black87,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryPurple.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Target: $target reps',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.primaryPurple,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (widget.lastWorkout != null)
                          Text(
                            'Last: 50kg × 10', // Placeholder for actual logic
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? Colors.white38 : Colors.black38,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white10 : Colors.grey[100],
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, size: 20),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActiveSetCard(int index, bool isDark) {
    return ScaleTransition(
      scale: _pulseAnimation,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark 
                ? [const Color(0xFF2C2C2E), const Color(0xFF1E1E1E)]
                : [Colors.white, const Color(0xFFF8F9FA)],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: AppTheme.primaryPurple.withValues(alpha: 0.5),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryPurple.withValues(alpha: 0.2),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryPurple,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'SET ${index + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                Text(
                  'Previous: 50kg × 10', // Placeholder
                  style: TextStyle(
                    color: isDark ? Colors.white38 : Colors.black38,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _buildInputBox(
                    context,
                    label: 'WEIGHT (KG)',
                    controller: _weightController,
                    focusNode: _weightFocus,
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildInputBox(
                    context,
                    label: 'REPS',
                    controller: _repsController,
                    focusNode: _repsFocus,
                    isDark: isDark,
                    isReps: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Quick Actions
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildQuickActionButton('+1.25', () => _adjustWeight(1.25), isDark),
                  const SizedBox(width: 8),
                  _buildQuickActionButton('+2.5', () => _adjustWeight(2.5), isDark),
                  const SizedBox(width: 8),
                  _buildQuickActionButton('+5', () => _adjustWeight(5), isDark),
                  const SizedBox(width: 8),
                  if (index > 0)
                    _buildQuickActionButton('Copy Last', _copyLastSet, isDark, isSpecial: true),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _completeSet,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryPurple,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'LOG SET',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputBox(
    BuildContext context, {
    required String label,
    required TextEditingController controller,
    required FocusNode focusNode,
    required bool isDark,
    bool isReps = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white38 : Colors.black38,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => focusNode.requestFocus(),
          child: Container(
            height: 72,
            decoration: BoxDecoration(
              color: isDark ? Colors.black26 : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: focusNode.hasFocus 
                    ? AppTheme.primaryPurple 
                    : (isDark ? Colors.white10 : Colors.grey[300]!),
                width: focusNode.hasFocus ? 2 : 1,
              ),
            ),
            child: Center(
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : Colors.black87,
                  height: 1.1,
                ),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  isDense: true,
                ),
                onChanged: (_) => _updateActiveSetData(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionButton(String label, VoidCallback onTap, bool isDark, {bool isSpecial = false}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: isSpecial 
                ? AppTheme.primaryPurple.withValues(alpha: 0.1) 
                : (isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey[200]),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSpecial 
                  ? AppTheme.primaryPurple.withValues(alpha: 0.3) 
                  : Colors.transparent,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isSpecial 
                  ? AppTheme.primaryPurple 
                  : (isDark ? Colors.white70 : Colors.black54),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInactiveSetCard(int index, bool isDark) {
    final isCompleted = _completedSets[index];
    final isNext = index > _activeSetIndex;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: isDark 
            ? (isCompleted ? const Color(0xFF1E1E1E) : Colors.transparent)
            : (isCompleted ? Colors.white : Colors.transparent),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey[300]!,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: isCompleted 
                  ? const Color(0xFF00C853) 
                  : (isDark ? Colors.white10 : Colors.grey[200]),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: isCompleted
                  ? const Icon(Icons.check, size: 18, color: Colors.white)
                  : Text(
                      '${index + 1}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white38 : Colors.black38,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 16),
          if (isCompleted) ...[
            Text(
              '${_weights[index]} kg',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            Text(
              ' × ',
              style: TextStyle(
                fontSize: 16,
                color: isDark ? Colors.white38 : Colors.black38,
              ),
            ),
            Text(
              '${_reps[index]} reps',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ] else ...[
            Text(
              'Set ${index + 1}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.white38 : Colors.black38,
              ),
            ),
            const Spacer(),
            if (!isNext)
              const Icon(Icons.lock_outline, size: 16, color: Colors.grey),
          ],
        ],
      ),
    );
  }

  Widget _buildRestTimerOverlay(bool isDark) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF2C2C2E),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryPurple),
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Resting...',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white70,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '00:${_restSeconds.toString().padLeft(2, '0')}',
                style: const TextStyle(
                  fontSize: 20,
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const Spacer(),
          TextButton(
            onPressed: _skipRest,
            style: TextButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: 0.1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'SKIP',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(bool isDark) {
    final allCompleted = _completedSets.every((c) => c);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey[200]!,
          ),
        ),
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: allCompleted ? () => Navigator.pop(context) : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00C853),
              disabledBackgroundColor: isDark ? Colors.white10 : Colors.grey[300],
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  allCompleted ? 'Crushed It! \u2713' : '${_completedSets.where((c) => c).length}/${_completedSets.length} Sets Completed',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
