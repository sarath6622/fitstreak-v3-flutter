import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class RestTimerWidget extends StatefulWidget {
  final int duration;
  final VoidCallback onComplete;
  final VoidCallback onSkip;

  final String? title;

  const RestTimerWidget({
    super.key,
    required this.duration,
    required this.onComplete,
    required this.onSkip,
    this.title,
  });

  @override
  State<RestTimerWidget> createState() => _RestTimerWidgetState();
}

class _RestTimerWidgetState extends State<RestTimerWidget> with SingleTickerProviderStateMixin {
  late Timer _timer;
  late int _remainingSeconds;
  late DateTime _endTime;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.duration;
    _endTime = DateTime.now().add(Duration(seconds: widget.duration));
    
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: widget.duration),
    )..forward();

    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      
      final now = DateTime.now();
      final remaining = _endTime.difference(now).inSeconds;
      
      setState(() {
        if (remaining > 0) {
          _remainingSeconds = remaining;
        } else {
          _remainingSeconds = 0;
          _timer.cancel();
          widget.onComplete();
        }
      });
    });
  }

  void _adjustTime(int seconds) {
    setState(() {
      // Adjust the end time
      _endTime = _endTime.add(Duration(seconds: seconds));
      
      // Recalculate remaining immediately to prevent UI jump
      final now = DateTime.now();
      _remainingSeconds = _endTime.difference(now).inSeconds.clamp(0, 600);
      
      // Also clamp the end time if we hit the 0 or 600 bounds
      if (_remainingSeconds <= 0) {
         _endTime = now;
      } else if (_remainingSeconds >= 600) {
         _endTime = now.add(const Duration(seconds: 600));
      }
    });
    HapticFeedback.selectionClick();
  }

  @override
  void dispose() {
    _timer.cancel();
    _controller.dispose();
    super.dispose();
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    // Hardcoded dark theme colors to match the specific design request
    const backgroundColor = Color(0xFF1C1C1E);
    const surfaceColor = Color(0xFF2C2C2E);
    const primaryColor = Color(0xFF9F5BFF); // Vibrant purple
    const whiteColor = Colors.white;
    const greyColor = Color(0xFF3A3A3C);

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 40),
      decoration: const BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.title?.toUpperCase() ?? 'REST TIMER',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 2.0,
              color: primaryColor,
            ),
          ),
          const SizedBox(height: 40),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 220,
                height: 220,
                child: CircularProgressIndicator(
                  value: 1, // Full circle for background
                  strokeWidth: 16,
                  color: surfaceColor,
                ),
              ),
              SizedBox(
                width: 220,
                height: 220,
                child: CircularProgressIndicator(
                  value: 1 - (_remainingSeconds / widget.duration),
                  strokeWidth: 16,
                  color: primaryColor,
                  strokeCap: StrokeCap.round,
                ),
              ),
              Text(
                _formatTime(_remainingSeconds),
                style: const TextStyle(
                  fontSize: 56,
                  fontWeight: FontWeight.w800,
                  color: whiteColor,
                  fontFeatures: [FontFeature.tabularFigures()],
                  letterSpacing: -1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 48),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildOutlineButton('-15s', () => _adjustTime(-15)),
              const SizedBox(width: 20),
              Expanded(
                child: TextButton(
                  onPressed: widget.onSkip,
                  style: TextButton.styleFrom(
                    backgroundColor: greyColor,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text(
                    'Skip',
                    style: TextStyle(
                      color: whiteColor,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 20),
              _buildOutlineButton('+30s', () => _adjustTime(30)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOutlineButton(String label, VoidCallback onTap) {
    return SizedBox(
      width: 80,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: BorderSide(color: Colors.white.withValues(alpha: 0.15), width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.symmetric(vertical: 18),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
