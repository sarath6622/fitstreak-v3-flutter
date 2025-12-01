import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';

class MetricsGrid extends StatelessWidget {
  final int totalWorkouts;
  final double totalVolume;
  final Duration avgDuration;
  final int activeDays;

  const MetricsGrid({
    super.key,
    required this.totalWorkouts,
    required this.totalVolume,
    required this.avgDuration,
    required this.activeDays,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.3,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: [
        _buildMetricCard(
          icon: Icons.fitness_center_rounded,
          value: '$totalWorkouts',
          label: 'Total Workouts',
          gradient: AppTheme.pinkGradient,
          isDark: isDark,
        ).animate().fadeIn(duration: 500.ms, delay: 100.ms).slideX(begin: -0.2, end: 0),
        
        _buildMetricCard(
          icon: Icons.local_fire_department_rounded,
          value: '${totalVolume.toStringAsFixed(1)}kg',
          label: 'Total Volume',
          gradient: AppTheme.blueGradient,
          isDark: isDark,
        ).animate().fadeIn(duration: 500.ms, delay: 200.ms).slideX(begin: -0.2, end: 0),
        
        _buildMetricCard(
          icon: Icons.timer_outlined,
          value: '${avgDuration.inMinutes}min',
          label: 'Avg Duration',
          gradient: AppTheme.purpleGradient,
          isDark: isDark,
        ).animate().fadeIn(duration: 500.ms, delay: 300.ms).slideX(begin: -0.2, end: 0),
        
        _buildMetricCard(
          icon: Icons.calendar_today_rounded,
          value: '$activeDays',
          label: 'Active Days',
          gradient: const LinearGradient(
            colors: [AppTheme.softMint, AppTheme.vibrantBlue],
          ),
          isDark: isDark,
        ).animate().fadeIn(duration: 500.ms, delay: 400.ms).slideX(begin: -0.2, end: 0),
      ],
    );
  }

  Widget _buildMetricCard({
    required IconData icon,
    required String value,
    required String label,
    required LinearGradient gradient,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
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
                  Colors.white,
                  Colors.grey.shade50,
                ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.2) : Colors.black.withValues(alpha: 0.1),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppTheme.textPrimary : AppTheme.lightText,
                  height: 1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
