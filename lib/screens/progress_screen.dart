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
import '../widgets/pr_section.dart';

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
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          children: [
                            const SizedBox(height: 24),
                            PRSection(prs: workoutProvider.prs)
                                .animate()
                                .fadeIn(duration: 500.ms, delay: 700.ms)
                                .slideY(begin: 0.2, end: 0),
                          ],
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
