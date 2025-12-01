import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';

class StreakCard extends StatelessWidget {
  final int currentStreak;
  final int bestStreak;
  final List<Map<String, dynamic>> calendarData;

  const StreakCard({
    super.key,
    required this.currentStreak,
    required this.bestStreak,
    required this.calendarData,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  Colors.white.withValues(alpha: 0.1),
                  Colors.white.withValues(alpha: 0.05),
                ]
              : [
                  AppTheme.energeticCoral.withValues(alpha: 0.1),
                  AppTheme.warmAmber.withValues(alpha: 0.05),
                ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.2) : AppTheme.energeticCoral.withValues(alpha: 0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.energeticCoral.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: AppTheme.pinkGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  '🔥',
                  style: TextStyle(fontSize: 24),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Workout Streak',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary,
                      ),
                    ),
                    Text(
                      _getMotivationalMessage(currentStreak),
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? AppTheme.textTertiary : AppTheme.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Streak Stats
          Row(
            children: [
              Expanded(
                child: _buildStreakStat(
                  'Current',
                  currentStreak,
                  AppTheme.energeticCoral,
                  isDark,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStreakStat(
                  'Best',
                  bestStreak,
                  AppTheme.warmAmber,
                  isDark,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Calendar Heatmap
          _buildCalendarHeatmap(isDark),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.2, end: 0);
  }

  Widget _buildStreakStat(String label, int value, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Text(
            '$value',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: color,
              height: 1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$label Days',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarHeatmap(bool isDark) {
    // Show last 30 days in a grid
    final displayData = calendarData.length > 30 
        ? calendarData.sublist(calendarData.length - 30) 
        : calendarData;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Last 30 Days',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary,
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 10,
            crossAxisSpacing: 4,
            mainAxisSpacing: 4,
          ),
          itemCount: displayData.length,
          itemBuilder: (context, index) {
            final day = displayData[index];
            final hasWorkout = day['hasWorkout'] as bool;
            
            return Container(
              decoration: BoxDecoration(
                color: hasWorkout
                    ? AppTheme.energeticCoral
                    : (isDark
                        ? Colors.white.withValues(alpha: 0.05)
                        : Colors.black.withValues(alpha: 0.05)),
                borderRadius: BorderRadius.circular(4),
              ),
            ).animate(delay: (index * 10).ms).fadeIn().scale(begin: const Offset(0.5, 0.5));
          },
        ),
      ],
    );
  }

  String _getMotivationalMessage(int streak) {
    if (streak == 0) return 'Start your streak today!';
    if (streak == 1) return 'Great start! Keep it going!';
    if (streak < 7) return 'Building momentum! 💪';
    if (streak < 30) return 'You\'re on fire! 🔥';
    if (streak < 100) return 'Incredible dedication! 🌟';
    return 'Legendary streak! 👑';
  }
}
