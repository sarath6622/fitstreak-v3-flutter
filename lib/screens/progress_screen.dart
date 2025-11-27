import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/theme_provider.dart';
import '../providers/workout_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/skeleton_loader.dart';
import '../widgets/streak_card.dart';
import '../widgets/metrics_grid.dart';
import '../widgets/charts/volume_progression_chart.dart';
import '../widgets/charts/muscle_distribution_chart.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  @override
  void initState() {
    super.initState();
    // Data is already loaded by WorkoutProvider
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final workoutProvider = Provider.of<WorkoutProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final isLoading = workoutProvider.isLoading;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBgStart : AppTheme.lightBackground,
      body: SafeArea(
        child: isLoading
            ? _buildProgressSkeleton(isDark)
            : RefreshIndicator(
                onRefresh: () async {
                  await workoutProvider.loadDashboardData();
                  await workoutProvider.analyzeMuscles();
                },
                color: AppTheme.deepPurple,
                backgroundColor: AppTheme.surfaceDark,
                child: CustomScrollView(
                  physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                  slivers: [
                    // Header
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Your Progress',
                              style: AppTheme.headlineXL.copyWith(
                                color: isDark ? AppTheme.textPrimary : AppTheme.lightText,
                              ),
                            ).animate().fadeIn(duration: 500.ms).slideX(begin: -0.2, end: 0),
                            const SizedBox(height: 8),
                            Text(
                              'Track your fitness journey',
                              style: AppTheme.bodyMedium.copyWith(
                                color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary,
                              ),
                            ).animate().fadeIn(duration: 500.ms, delay: 100.ms).slideX(begin: -0.2, end: 0),
                          ],
                        ),
                      ),
                    ),

                    // Streak Card
                    SliverToBoxAdapter(
                      child: StreakCard(
                        currentStreak: workoutProvider.calculateDetailedStreak()['current']!,
                        bestStreak: workoutProvider.calculateDetailedStreak()['best']!,
                        calendarData: workoutProvider.getStreakCalendar(30),
                      ),
                    ),

                    // Metrics Grid
                    SliverToBoxAdapter(
                      child: Column(
                        children: [
                          const SizedBox(height: 12),
                          MetricsGrid(
                            totalWorkouts: workoutProvider.totalWorkouts,
                            totalVolume: workoutProvider.totalVolume,
                            avgDuration: workoutProvider.getAverageDuration(),
                            activeDays: workoutProvider.getActiveDaysThisMonth(),
                          ),
                        ],
                      ),
                    ),

                    // Charts Section
                    SliverToBoxAdapter(
                      child: Column(
                        children: [
                          const SizedBox(height: 24),
                          
                          // Volume Progression Chart
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: VolumeProgressionChart(
                              data: workoutProvider.getVolumeProgression(6),
                            ),
                          ).animate().fadeIn(duration: 500.ms, delay: 500.ms).slideY(begin: 0.2, end: 0),
                          
                          const SizedBox(height: 20),
                          
                          // Muscle Distribution Chart
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: MuscleDistributionChart(
                              distribution: workoutProvider.getMuscleDistribution(),
                            ),
                          ).animate().fadeIn(duration: 500.ms, delay: 600.ms).slideY(begin: 0.2, end: 0),
                        ],
                      ),
                    ),

                    // Personal Records Section
                    SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 32),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    gradient: AppTheme.pinkGradient,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(Icons.emoji_events_rounded, color: Colors.white, size: 20),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Personal Records',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: isDark ? AppTheme.textPrimary : AppTheme.lightText,
                                  ),
                                ),
                              ],
                            ),
                          ).animate().fadeIn(duration: 500.ms, delay: 700.ms).slideX(begin: -0.2, end: 0),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),

                    // PRs List
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final prs = workoutProvider.prs.entries.toList();
                            if (index >= prs.length) return null;
                            
                            final pr = prs[index];
                            return _buildPRCard(pr.key, pr.value, isDark)
                                .animate(delay: (700 + index * 50).ms)
                                .fadeIn(duration: 500.ms)
                                .slideX(begin: -0.2, end: 0);
                          },
                          childCount: workoutProvider.prs.length,
                        ),
                      ),
                    ),

                    // Bottom Spacing
                    const SliverToBoxAdapter(
                      child: SizedBox(height: 40),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildPRCard(String exercise, double weight, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  Colors.white.withOpacity(0.1),
                  Colors.white.withOpacity(0.05),
                ]
              : [
                  Colors.white,
                  Colors.grey.shade50,
                ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.2) : Colors.black.withOpacity(0.1),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: AppTheme.pinkGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.fitness_center_rounded, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exercise,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppTheme.textPrimary : AppTheme.lightText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Personal Best',
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? AppTheme.textTertiary : AppTheme.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${weight.toStringAsFixed(1)}',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.accentPink,
                  height: 1,
                ),
              ),
              Text(
                'kg',
                style: TextStyle(
                  fontSize: 12,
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

  Widget _buildProgressSkeleton(bool isDark) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SkeletonBox(height: 200, borderRadius: BorderRadius.all(Radius.circular(24))),
        const SizedBox(height: 20),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.3,
          children: List.generate(
            4,
            (index) => const SkeletonBox(borderRadius: BorderRadius.all(Radius.circular(20))),
          ),
        ),
        const SizedBox(height: 24),
        const SkeletonBox(height: 250, borderRadius: BorderRadius.all(Radius.circular(24))),
        const SizedBox(height: 20),
        const SkeletonBox(height: 200, borderRadius: BorderRadius.all(Radius.circular(24))),
      ],
    );
  }
}
