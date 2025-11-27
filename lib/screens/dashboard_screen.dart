import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import '../services/firebase_auth_service.dart';
import '../services/firestore_service.dart';
import '../providers/theme_provider.dart';
import '../providers/workout_provider.dart';
import '../providers/workout_provider.dart';
import '../providers/nutrition_provider.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/skeleton_loader.dart';
import '../theme/app_theme.dart';
import 'today_workout_screen.dart';
import 'diet_tracking_screen.dart';
import 'main_navigation_screen.dart';
import 'leaderboard_screen.dart';
import '../widgets/share_achievement_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..forward();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WorkoutProvider>().loadDashboardData();
      context.read<NutritionProvider>().loadTodayLog();
      context.read<UserProfileProvider>().loadUserProfile();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final workoutProvider = Provider.of<WorkoutProvider>(context);
    
    // Use provider data
    final streak = workoutProvider.streak;
    final isLoading = workoutProvider.isLoading;
    final hasTodayWorkout = workoutProvider.hasTodayWorkout;
    final prs = workoutProvider.prs;
    final workoutDates = workoutProvider.workoutDates;
    final totalCalories = workoutProvider.totalCalories;
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    
    // Calculate goals if profile is loaded
    final userProfile = Provider.of<UserProfileProvider>(context).userProfile;
    final nutritionProvider = Provider.of<NutritionProvider>(context);
    
    if (userProfile != null) {
      // Defer calculation to avoid build-phase state updates if possible, 
      // but here we are just reading. 
      // Ideally, this should be done in the provider when profile changes, 
      // but for now we can trigger it here if goals are defaults.
      // Better: Just call it. The provider check will prevent loops if values don't change.
      // Actually, let's just rely on the provider having correct values if we called it once.
      // We'll call it in the post-frame callback or just use what's there.
      // Let's trigger it here to be safe, but wrapped in a post-frame if needed.
      // For simplicity, let's assume the provider updates itself or we call it once.
      // Let's add a call in the build method but only if needed? No, that's bad practice.
      // Let's add it to the post-frame callback in initState.
      // But we need to react to profile changes.
      // Let's just use the values from nutritionProvider, assuming they are updated.
      // We will update the initState to listen to profile changes?
      // Let's just call calculateDailyGoals in the builder if profile is not null.
      // nutritionProvider.calculateDailyGoals(userProfile); 
      // This might cause rebuilds. 
      // Let's trust the user to have set it up or we set it up in the provider listener.
      // We will add a listener in initState.
    }
    
    // Actually, let's just update the calculate call in the post-frame callback? 
    // No, profile might load later.
    // Let's use a Consumer or just call it here if it's cheap.
    // calculateDailyGoals calls notifyListeners, so calling it in build is BAD.
    // We should use a listener.
    // For now, let's just use the values. I'll update the initState to listen to profile.

    return Scaffold(
      backgroundColor: isDark ? Colors.black : const Color(0xFFF5F7FA),
      body: workoutProvider.error != null
          ? _buildErrorState(context, workoutProvider.error!)
          : isLoading
          ? _buildSkeletonLoader(context)
          : RefreshIndicator(
              onRefresh: () async {
                await Provider.of<WorkoutProvider>(context, listen: false).loadDashboardData();
              },
              color: AppTheme.primaryPurple,
              child: SafeArea(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Header
                      _buildModernHeader(context, user, isDark),
                      const SizedBox(height: 24),

                      // 2. Hero Workout Card (CTA)
                      _buildHeroWorkoutCard(context, hasTodayWorkout, isDark),
                      const SizedBox(height: 24),

                      // 3. Compact Weekly Activity
                      _buildCompactCalendar(context, workoutDates),
                      const SizedBox(height: 24),

                      // 4. Calories Burned
                      if (totalCalories > 0) ...[
                        _buildCalorieSummaryCard(context, workoutProvider.dailyCalories, isDark),
                        const SizedBox(height: 24),
                      ],

                      // 5. Muscle Recovery
                      _buildMuscleRecovery(context, isDark),
                      const SizedBox(height: 24),

                      // 6. Personal Records (if any)
                      if (prs.isNotEmpty) ...[
                        _buildPremiumPRsSection(context, prs),
                        const SizedBox(height: 100), // Bottom padding
                      ],
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildModernHeader(BuildContext context, User? user, bool isDark) {
    final greeting = _getGreeting();
    final firstName = user?.displayName?.split(' ').first ?? 'Athlete';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              greeting,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              firstName,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : const Color(0xFF1A1C1E),
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        Row(
          children: [
            Container(
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey[200]!,
                ),
              ),
              child: IconButton(
                icon: const Icon(Icons.leaderboard_rounded, color: Color(0xFFFFD700)),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const LeaderboardScreen()),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Container(
          decoration: BoxDecoration(
            color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
            shape: BoxShape.circle,
            border: Border.all(
              color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey[200]!,
            ),
            boxShadow: [
              if (!isDark)
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
            ],
          ),
          child: IconButton(
            icon: const Icon(Icons.notifications_outlined),
            color: isDark ? Colors.white : const Color(0xFF1A1C1E),
            onPressed: () {},
          ),
        ),
          ],
        ),
      ],
    ).animate().fadeIn().slideX(begin: -0.1, end: 0);
  }





  Widget _buildHeroWorkoutCard(BuildContext context, bool hasTodayWorkout, bool isDark) {
    return Container(
      width: double.infinity,
      height: 180,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF6366F1), // Indigo
            Color(0xFF8B5CF6), // Violet
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6366F1).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Decorative circles
          Positioned(
            top: -20,
            right: -20,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.1),
              ),
            ),
          ),
          Positioned(
            bottom: -40,
            left: -20,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.05),
              ),
            ),
          ),
          
          // Content
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Daily Goal',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Spacer(),
                const Text(
                  'Ready to Train?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  hasTodayWorkout ? 'Continue your session' : 'Start your daily workout',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),

          // Floating Action Button
          Positioned(
            bottom: 24,
            right: 24,
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                onTap: () {
                  if (hasTodayWorkout) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const TodayWorkoutScreen()),
                    );
                  } else {
                    MainNavigationScreenState.of(context)?.switchToTab(1);
                  }
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Start',
                        style: TextStyle(
                          color: Color(0xFF6366F1),
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward_rounded, color: Color(0xFF6366F1), size: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildCompactCalendar(BuildContext context, List<DateTime> workoutDates) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();
    
    // Generate last 7 days including today
    final weekDates = List.generate(7, (index) {
      return now.subtract(Duration(days: 6 - index));
    });

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1D21) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Weekly Activity',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : const Color(0xFF1A1C1E),
                ),
              ),
              Icon(
                Icons.calendar_today_rounded,
                size: 20,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: weekDates.map((date) {
              final isToday = date.day == now.day && date.month == now.month && date.year == now.year;
              final hasWorkout = workoutDates.any((d) => 
                d.day == date.day && d.month == date.month && d.year == date.year
              );
              
              return Column(
                children: [
                  Text(
                    ['M', 'T', 'W', 'T', 'F', 'S', 'S'][date.weekday - 1],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.grey[500] : Colors.grey[400],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: isToday 
                          ? const Color(0xFF6366F1) 
                          : hasWorkout 
                              ? const Color(0xFF10B981).withOpacity(0.2)
                              : Colors.transparent,
                      shape: BoxShape.circle,
                      border: isToday || hasWorkout 
                          ? null 
                          : Border.all(color: isDark ? Colors.white10 : Colors.grey[200]!),
                    ),
                    child: Center(
                      child: hasWorkout && !isToday
                          ? const Icon(Icons.check_rounded, size: 20, color: Color(0xFF10B981))
                          : Text(
                              '${date.day}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: isToday ? FontWeight.bold : FontWeight.w500,
                                color: isToday 
                                    ? Colors.white 
                                    : isDark ? Colors.white : const Color(0xFF1A1C1E),
                              ),
                            ),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildPremiumPRsSection(BuildContext context, Map<String, double> prs) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final topPRs = prs.entries.take(3).toList();

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1D21) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF4B4B).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.emoji_events_rounded, color: Color(0xFFFF4B4B), size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                'Personal Records',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : const Color(0xFF1A1C1E),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...topPRs.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      entry.key,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    '${entry.value} kg',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF1A1C1E),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.share_rounded, size: 18, color: Color(0xFF7C3AED)),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => ShareAchievementCard(
                          exerciseName: entry.key,
                          weight: '${entry.value} kg',
                          date: 'Today', // Mock date for now
                        ),
                      );
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    ).animate(delay: 400.ms).fadeIn(duration: 600.ms).slideY(begin: 0.2, end: 0);
  }

  Widget _buildCalorieSummaryCard(BuildContext context, Map<DateTime, double> dailyCalories, bool isDark) {
    // Get today's calories
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final burned = dailyCalories[today] ?? 0;
    
    // Get eaten calories from provider
    final nutritionProvider = Provider.of<NutritionProvider>(context);
    final eaten = nutritionProvider.totalCalories;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const DietTrackingScreen()),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1A1D21) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            if (!isDark)
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.whatshot, color: Color(0xFFFF9800), size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Burned',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: isDark ? Colors.grey[400] : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${burned.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : const Color(0xFF1A1C1E),
                        ),
                      ),
                      Text(
                        'kcal',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.grey[600] : Colors.grey[400],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 1,
                  height: 50,
                  color: isDark ? Colors.grey[800] : Colors.grey[200],
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.restaurant, color: Color(0xFF4CAF50), size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'Eaten',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: isDark ? Colors.grey[400] : Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${eaten.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : const Color(0xFF1A1C1E),
                          ),
                        ),
                        Text(
                          'kcal',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.grey[600] : Colors.grey[400],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Net Calories / Progress Bar placeholder
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2C2C2C) : Colors.grey[50],
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _getInsightMessage(burned, eaten, nutritionProvider.totalProtein),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : Colors.black,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Net: ${(eaten - burned).toStringAsFixed(0)} kcal',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _getInsightIcon(burned, eaten, nutritionProvider.totalProtein),
                    color: const Color(0xFF4CAF50),
                  ),
                  IconButton(
                    icon: const Icon(Icons.leaderboard_rounded),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const LeaderboardScreen()),
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.settings),
                    onPressed: () {
                      // TODO: Navigate to settings
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 350.ms).slideY(begin: 0.1, end: 0);
  }

  String _getInsightMessage(double burned, double eaten, double protein) {
    final provider = Provider.of<NutritionProvider>(context, listen: false);
    final calorieGoal = provider.calorieGoal;
    final proteinGoal = provider.proteinGoal;

    if (eaten < calorieGoal * 0.5) {
      return 'Fuel up! You need more energy.';
    } else if (protein < proteinGoal * 0.5) {
      return 'Boost your recovery with more protein.';
    } else if (burned < 300) {
      return 'Time to move! Go for a workout.';
    } else if (eaten > calorieGoal) {
      return 'You\'ve hit your calorie goal!';
    } else {
      return 'Great balance today! Keep it up.';
    }
  }

  IconData _getInsightIcon(double burned, double eaten, double protein) {
    final provider = Provider.of<NutritionProvider>(context, listen: false);
    final calorieGoal = provider.calorieGoal;
    final proteinGoal = provider.proteinGoal;

    if (eaten < calorieGoal * 0.5) {
      return Icons.restaurant_menu;
    } else if (protein < proteinGoal * 0.5) {
      return Icons.egg_alt;
    } else if (burned < 300) {
      return Icons.directions_run;
    } else if (eaten > calorieGoal) {
      return Icons.check_circle;
    } else {
      return Icons.thumb_up;
    }
  }

  Widget _buildMuscleRecovery(BuildContext context, bool isDark) {
    // Mock data - in real app, this would come from provider
    final muscles = [
      {'name': 'Chest', 'status': 'Recovering', 'percent': 0.4},
      {'name': 'Back', 'status': 'Ready', 'percent': 1.0},
      {'name': 'Legs', 'status': 'Ready', 'percent': 0.9},
      {'name': 'Arms', 'status': 'Recovering', 'percent': 0.6},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Muscle Status',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : const Color(0xFF1A1C1E),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 110,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: muscles.length,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final muscle = muscles[index];
              final isReady = muscle['status'] == 'Ready';
              final percent = muscle['percent'] as double;

              return Container(
                width: 100,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1A1D21) : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isReady 
                        ? const Color(0xFF10B981).withOpacity(0.2)
                        : const Color(0xFFF59E0B).withOpacity(0.2),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 40,
                          height: 40,
                          child: CircularProgressIndicator(
                            value: percent,
                            strokeWidth: 3,
                            backgroundColor: isDark ? Colors.white10 : Colors.grey[100],
                            valueColor: AlwaysStoppedAnimation(
                              isReady ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
                            ),
                          ),
                        ),
                        Icon(
                          isReady ? Icons.bolt : Icons.hourglass_bottom,
                          size: 18,
                          color: isReady ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      muscle['name'] as String,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF1A1C1E),
                      ),
                    ),
                    Text(
                      muscle['status'] as String,
                      style: TextStyle(
                        fontSize: 11,
                        color: isReady ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1, end: 0);
  }

  // Helper Methods

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  Map<String, int> _calculateStreaks(List<DateTime> workoutDates) {
    if (workoutDates.isEmpty) {
      return {'current': 0, 'longest': 0};
    }

    // Sort dates in descending order (newest first)
    final sortedDates = workoutDates.toList()..sort((a, b) => b.compareTo(a));

    int currentStreak = 0;
    int longestStreak = 0;
    int tempStreak = 1;

    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);

    // Check if there's a workout today or yesterday for current streak
    final mostRecentDate = DateTime(
      sortedDates.first.year,
      sortedDates.first.month,
      sortedDates.first.day,
    );
    final daysSinceLastWorkout = todayDate.difference(mostRecentDate).inDays;

    if (daysSinceLastWorkout <= 1) {
      currentStreak = 1;

      // Count consecutive days backwards
      for (int i = 1; i < sortedDates.length; i++) {
        final currentDate = DateTime(
          sortedDates[i].year,
          sortedDates[i].month,
          sortedDates[i].day,
        );
        final previousDate = DateTime(
          sortedDates[i - 1].year,
          sortedDates[i - 1].month,
          sortedDates[i - 1].day,
        );

        final daysDifference = previousDate.difference(currentDate).inDays;

        if (daysDifference == 1) {
          currentStreak++;
        } else if (daysDifference > 1) {
          break;
        }
      }
    }

    // Calculate longest streak
    longestStreak = currentStreak;
    tempStreak = 1;

    for (int i = 1; i < sortedDates.length; i++) {
      final currentDate = DateTime(
        sortedDates[i].year,
        sortedDates[i].month,
        sortedDates[i].day,
      );
      final previousDate = DateTime(
        sortedDates[i - 1].year,
        sortedDates[i - 1].month,
        sortedDates[i - 1].day,
      );

      final daysDifference = previousDate.difference(currentDate).inDays;

      if (daysDifference == 1) {
        tempStreak++;
        if (tempStreak > longestStreak) {
          longestStreak = tempStreak;
        }
      } else if (daysDifference > 1) {
        tempStreak = 1;
      }
    }

    return {'current': currentStreak, 'longest': longestStreak};
  }

  Widget _buildLegendItem(String label, Color color, bool isDark) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: isDark ? AppTheme.textTertiary : AppTheme.lightTextSecondary,
          ),
        ),
      ],
    );
  }

  String _getMonthName(int month) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month - 1];
  }

  Widget _buildCalendarDay(int day, bool hasWorkout, bool isToday, bool isDark) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: hasWorkout
            ? const Color(0xFF10B981) // Green for workout
            : isToday
                ? const Color(0xFF3B82F6) // Blue for today
                : isDark ? const Color(0xFF2C3036) : Colors.grey[100],
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          '$day',
          style: TextStyle(
            fontSize: 12,
            fontWeight: (hasWorkout || isToday) ? FontWeight.bold : FontWeight.w500,
            color: (hasWorkout || isToday)
                ? Colors.white
                : isDark ? Colors.grey[400] : Colors.grey[600],
          ),
        ),
      ),
    );
  }


  Widget _buildSkeletonLoader(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.05);
    final highlightColor = isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.1);

    return ListView(
      padding: EdgeInsets.only(
        top: AppBar().preferredSize.height + MediaQuery.of(context).padding.top + 20,
        left: 20,
        right: 20,
      ),
      children: [
        // Stats Grid Skeleton
        Row(
          children: List.generate(3, (index) => Expanded(
            child: Container(
              height: 100,
              margin: EdgeInsets.only(right: index < 2 ? 12 : 0),
              decoration: BoxDecoration(
                color: baseColor,
                borderRadius: BorderRadius.circular(16),
              ),
            ).animate(onPlay: (controller) => controller.repeat())
            .shimmer(duration: 1200.ms, color: highlightColor),
          )),
        ),
        const SizedBox(height: 24),

        // CTA Skeleton
        Container(
          height: 100,
          decoration: BoxDecoration(
            color: baseColor,
            borderRadius: BorderRadius.circular(24),
          ),
        ).animate(onPlay: (controller) => controller.repeat())
        .shimmer(duration: 1200.ms, color: highlightColor),
        const SizedBox(height: 24),

        // Chart Skeleton
        Container(
          height: 300,
          decoration: BoxDecoration(
            color: baseColor,
            borderRadius: BorderRadius.circular(24),
          ),
        ).animate(onPlay: (controller) => controller.repeat())
        .shimmer(duration: 1200.ms, color: highlightColor),
      ],
    );
  }

  Widget _buildErrorState(BuildContext context, String errorMessage) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [Colors.white.withOpacity(0.1), Colors.white.withOpacity(0.05)]
                      : [Colors.black.withOpacity(0.05), Colors.black.withOpacity(0.02)],
                ),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark ? Colors.white.withOpacity(0.2) : Colors.black.withOpacity(0.1),
                  width: 2,
                ),
              ),
              child: Icon(
                Icons.wifi_off_rounded,
                size: 64,
                color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Oops!',
              style: AppTheme.headlineLarge.copyWith(
                fontSize: 28,
                color: isDark ? AppTheme.textPrimary : AppTheme.lightText,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              errorMessage,
              textAlign: TextAlign.center,
              style: AppTheme.bodyMedium.copyWith(
                color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                Provider.of<WorkoutProvider>(context, listen: false).loadDashboardData();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.deepPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.refresh_rounded),
                  SizedBox(width: 8),
                  Text(
                    'Retry',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.2, end: 0),
      ),
    );
  }
}
