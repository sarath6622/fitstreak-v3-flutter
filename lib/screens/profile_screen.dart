import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../providers/theme_provider.dart';
import '../providers/user_profile_provider.dart';
import '../providers/workout_provider.dart';
import '../theme/app_theme.dart';
import '../services/firebase_auth_service.dart';
import '../widgets/edit_profile_dialog.dart';
import '../config/warmup_config.dart';
import 'body_measurements_screen.dart';
import 'notification_settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UserProfileProvider>(context, listen: false).loadUserProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final profileProvider = Provider.of<UserProfileProvider>(context);
    final workoutProvider = Provider.of<WorkoutProvider>(context);
    final authService = Provider.of<FirebaseAuthService>(context);
    final user = authService.currentUser;
    final isDark = themeProvider.isDarkMode;
    final profile = profileProvider.userProfile;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBgStart : AppTheme.lightBackground,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Text(
                  'Profile',
                  style: AppTheme.headlineXL.copyWith(
                    color: isDark ? AppTheme.textPrimary : AppTheme.lightText,
                  ),
                ).animate().fadeIn(duration: 500.ms).slideX(begin: -0.2, end: 0),
              ),
            ),

            // Profile Header Card
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppTheme.deepPurple,
                      AppTheme.vibrantBlue,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.deepPurple.withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Avatar
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.white.withValues(alpha: 0.2),
                          backgroundImage: profile?.photoUrl != null
                              ? NetworkImage(profile!.photoUrl!)
                              : null,
                          child: profile?.photoUrl == null
                              ? Text(
                                  (profile?.displayName ?? user?.email ?? 'A')
                                      .substring(0, 1)
                                      .toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 40,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppTheme.softMint,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(Icons.edit, size: 16, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    // Name & Email
                    Text(
                      profile?.displayName ?? user?.displayName ?? 'Athlete',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      profile?.email ?? user?.email ?? '',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Quick Stats
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildQuickStat(
                          '${workoutProvider.totalWorkouts}',
                          'Workouts',
                          Icons.fitness_center_rounded,
                        ),
                        Container(
                          width: 1,
                          height: 40,
                          color: Colors.white.withValues(alpha: 0.3),
                        ),
                        _buildQuickStat(
                          '${workoutProvider.streak}',
                          'Streak',
                          Icons.local_fire_department_rounded,
                        ),
                        Container(
                          width: 1,
                          height: 40,
                          color: Colors.white.withValues(alpha: 0.3),
                        ),
                        _buildQuickStat(
                          '${workoutProvider.prs.length}',
                          'PRs',
                          Icons.emoji_events_rounded,
                        ),
                      ],
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 500.ms, delay: 100.ms).slideY(begin: 0.2, end: 0),
            ),

            // Personal Information Section
            _buildSection(
              'Personal Information',
              Icons.person_rounded,
              isDark,
              [
                _buildInfoTile(
                  'Age',
                  profile?.age?.toString() ?? 'Not set',
                  Icons.cake_rounded,
                  isDark,
                  onTap: () async {
                    final date = await EditProfileDialog.showDateDialog(
                      context: context,
                      title: 'Select Date of Birth',
                      currentDate: profile?.dateOfBirth,
                    );
                    if (date != null && profile != null) {
                      await profileProvider.updateProfile(
                        profile.copyWith(dateOfBirth: date),
                      );
                    }
                  },
                ),
                _buildInfoTile(
                  'Gender',
                  profile?.gender ?? 'Not set',
                  Icons.wc_rounded,
                  isDark,
                  onTap: () async {
                    final gender = await EditProfileDialog.showDropdownDialog(
                      context: context,
                      title: 'Select Gender',
                      currentValue: profile?.gender ?? '',
                      options: ['Male', 'Female', 'Other', 'Prefer not to say'],
                    );
                    if (gender != null && profile != null) {
                      await profileProvider.updateProfile(
                        profile.copyWith(gender: gender),
                      );
                    }
                  },
                ),
                _buildInfoTile(
                  'Height',
                  profile?.height != null ? '${profile!.height!.toStringAsFixed(0)} cm' : 'Not set',
                  Icons.height_rounded,
                  isDark,
                  onTap: () async {
                    final height = await EditProfileDialog.showNumberDialog(
                      context: context,
                      title: 'Enter Height',
                      currentValue: profile?.height,
                      hint: 'Height in cm',
                      suffix: 'cm',
                      min: 0,
                      max: 300,
                    );
                    if (height != null && profile != null) {
                      await profileProvider.updateProfile(
                        profile.copyWith(height: height),
                      );
                    }
                  },
                ),
                _buildInfoTile(
                  'Weight',
                  profile?.weight != null ? '${profile!.weight!.toStringAsFixed(1)} kg' : 'Not set',
                  Icons.monitor_weight_rounded,
                  isDark,
                  onTap: () async {
                    final weight = await EditProfileDialog.showNumberDialog(
                      context: context,
                      title: 'Enter Weight',
                      currentValue: profile?.weight,
                      hint: 'Weight in kg',
                      suffix: 'kg',
                      min: 0,
                      max: 500,
                    );
                    if (weight != null && profile != null) {
                      await profileProvider.updateProfile(
                        profile.copyWith(weight: weight),
                      );
                    }
                  },
                ),
                _buildInfoTile(
                  'Body Measurements',
                  'Track progress',
                  Icons.straighten_rounded,
                  isDark,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const BodyMeasurementsScreen(),
                      ),
                    );
                  },
                ),
                if (profile?.bmi != null)
                  _buildInfoTile(
                    'BMI',
                    profile!.bmi!.toStringAsFixed(1),
                    Icons.analytics_rounded,
                    isDark,
                  ),
              ],
            ),

            // Fitness Goals Section
            _buildSection(
              'Fitness Goals',
              Icons.flag_rounded,
              isDark,
              [
                _buildInfoTile(
                  'Primary Goal',
                  profile?.primaryGoal ?? 'Not set',
                  Icons.track_changes_rounded,
                  isDark,
                  onTap: () async {
                    final goal = await EditProfileDialog.showDropdownDialog(
                      context: context,
                      title: 'Select Primary Goal',
                      currentValue: profile?.primaryGoal ?? '',
                      options: [
                        'Build Muscle',
                        'Lose Weight',
                        'Get Fit',
                        'Increase Strength',
                        'Improve Endurance'
                      ],
                    );
                    if (goal != null && profile != null) {
                      await profileProvider.updateProfile(
                        profile.copyWith(primaryGoal: goal),
                      );
                    }
                  },
                ),
                _buildInfoTile(
                  'Target Weight',
                  profile?.targetWeight != null ? '${profile!.targetWeight!.toStringAsFixed(1)} kg' : 'Not set',
                  Icons.trending_down_rounded,
                  isDark,
                  onTap: () async {
                    final weight = await EditProfileDialog.showNumberDialog(
                      context: context,
                      title: 'Enter Target Weight',
                      currentValue: profile?.targetWeight,
                      hint: 'Target Weight in kg',
                      suffix: 'kg',
                      min: 0,
                      max: 500,
                    );
                    if (weight != null && profile != null) {
                      await profileProvider.updateProfile(
                        profile.copyWith(targetWeight: weight),
                      );
                    }
                  },
                ),
                _buildInfoTile(
                  'Weekly Workout Goal',
                  profile?.weeklyWorkoutGoal != null ? '${profile!.weeklyWorkoutGoal} workouts' : 'Not set',
                  Icons.calendar_today_rounded,
                  isDark,
                  onTap: () async {
                    final goal = await EditProfileDialog.showNumberDialog(
                      context: context,
                      title: 'Weekly Workout Goal',
                      currentValue: profile?.weeklyWorkoutGoal?.toDouble(),
                      hint: 'Number of workouts',
                      min: 1,
                      max: 14,
                    );
                    if (goal != null && profile != null) {
                      await profileProvider.updateProfile(
                        profile.copyWith(weeklyWorkoutGoal: goal.toInt()),
                      );
                    }
                  },
                ),
              ],
            ),

            // Workout Preferences Section
            _buildSection(
              'Workout Preferences',
              Icons.settings_rounded,
              isDark,
              [
                _buildInfoTile(
                  'Experience Level',
                  profile?.experienceLevel ?? 'Not set',
                  Icons.bar_chart_rounded,
                  isDark,
                  onTap: () async {
                    final level = await EditProfileDialog.showDropdownDialog(
                      context: context,
                      title: 'Select Experience Level',
                      currentValue: profile?.experienceLevel ?? '',
                      options: ['Beginner', 'Intermediate', 'Advanced'],
                    );
                    if (level != null && profile != null) {
                      await profileProvider.updateProfile(
                        profile.copyWith(experienceLevel: level),
                      );
                    }
                  },
                ),
                _buildInfoTile(
                  'Equipment',
                  profile?.equipmentAvailable ?? 'Not set',
                  Icons.fitness_center_rounded,
                  isDark,
                  onTap: () async {
                    final equipment = await EditProfileDialog.showDropdownDialog(
                      context: context,
                      title: 'Equipment Available',
                      currentValue: profile?.equipmentAvailable ?? '',
                      options: ['Home (No Equipment)', 'Home (Basic Equipment)', 'Gym', 'Full Gym'],
                    );
                    if (equipment != null && profile != null) {
                      await profileProvider.updateProfile(
                        profile.copyWith(equipmentAvailable: equipment),
                      );
                    }
                  },
                ),
                _buildInfoTile(
                  'Preferred Time',
                  profile?.preferredTime ?? 'Not set',
                  Icons.access_time_rounded,
                  isDark,
                  onTap: () async {
                    final time = await EditProfileDialog.showDropdownDialog(
                      context: context,
                      title: 'Preferred Workout Time',
                      currentValue: profile?.preferredTime ?? '',
                      options: ['Morning', 'Afternoon', 'Evening', 'Late Night'],
                    );
                    if (time != null && profile != null) {
                      await profileProvider.updateProfile(
                        profile.copyWith(preferredTime: time),
                      );
                    }
                  },
                ),
              ],
            ),

            // Settings Section
            _buildSection(
              'Settings',
              Icons.tune_rounded,
              isDark,
              [
                _buildInfoTile(
                  'Notification Settings',
                  'Customize your reminders',
                  Icons.notifications_rounded,
                  isDark,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const NotificationSettingsScreen(),
                      ),
                    );
                  },
                ),
                _buildInfoTile(
                  'Theme',
                  isDark ? 'Dark Mode' : 'Light Mode',
                  Icons.dark_mode_rounded,
                  isDark,
                  trailing: Switch(
                    value: isDark,
                    onChanged: (value) {
                      themeProvider.toggleTheme();
                    },
                    activeTrackColor: AppTheme.deepPurple,
                  ),
                ),
                _buildInfoTile(
                  'Units',
                  profile?.units == 'metric' ? 'Metric (kg, cm)' : 'Imperial (lbs, in)',
                  Icons.straighten_rounded,
                  isDark,
                  onTap: () {},
                ),
                _buildInfoTile(
                  'Rest Timer',
                  profile?.defaultRestTime != null ? '${profile!.defaultRestTime}s' : '60s',
                  Icons.timer_rounded,
                  isDark,
                  onTap: () {},
                ),
              ],
            ),

            // Account Section
            _buildSection(
              'Account',
              Icons.account_circle_rounded,
              isDark,
              [
                _buildInfoTile(
                  'Change Password',
                  '',
                  Icons.lock_rounded,
                  isDark,
                  onTap: () {},
                ),
                _buildInfoTile(
                  'Privacy Policy',
                  '',
                  Icons.privacy_tip_rounded,
                  isDark,
                  onTap: () {},
                ),
                _buildInfoTile(
                  'Terms of Service',
                  '',
                  Icons.description_rounded,
                  isDark,
                  onTap: () {},
                ),
                _buildInfoTile(
                  'Sign Out',
                  '',
                  Icons.logout_rounded,
                  isDark,
                  isDestructive: true,
                  onTap: () async {
                    await authService.signOut();
                  },
                ),
              ],
            ),

            // App Info Section
            _buildSection(
              'About',
              Icons.info_rounded,
              isDark,
              [
                _buildInfoTile(
                  'App Version',
                  '1.0.0',
                  Icons.code_rounded,
                  isDark,
                ),
                _buildInfoTile(
                  'Rate App',
                  '',
                  Icons.star_rounded,
                  isDark,
                  onTap: () {},
                ),
                _buildInfoTile(
                  'Help & Support',
                  '',
                  Icons.help_rounded,
                  isDark,
                  onTap: () {},
                ),
              ],
            ),

            // Bottom Spacing
            const SliverToBoxAdapter(
              child: SizedBox(height: 40),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStat(String value, String label, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }

  Widget _buildSection(
    String title,
    IconData icon,
    bool isDark,
    List<Widget> children,
  ) {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: AppTheme.purpleGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppTheme.textPrimary : AppTheme.lightText,
                  ),
                ),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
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
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(
    String title,
    String value,
    IconData icon,
    bool isDark, {
    VoidCallback? onTap,
    Widget? trailing,
    bool isDestructive = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDestructive
                    ? AppTheme.energeticCoral.withValues(alpha: 0.1)
                    : (isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade100),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 20,
                color: isDestructive
                    ? AppTheme.energeticCoral
                    : (isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isDestructive
                          ? AppTheme.energeticCoral
                          : (isDark ? AppTheme.textPrimary : AppTheme.lightText),
                    ),
                  ),
                  if (value.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      value,
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark ? AppTheme.textTertiary : AppTheme.lightTextSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null)
              trailing
            else if (onTap != null)
              Icon(
                Icons.chevron_right_rounded,
                color: isDark ? AppTheme.textTertiary : AppTheme.lightTextSecondary,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile(
    String title,
    bool value,
    IconData icon,
    bool isDark,
    ValueChanged<bool> onChanged,
  ) {
    return _buildInfoTile(
      title,
      '',
      icon,
      isDark,
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeTrackColor: AppTheme.deepPurple,
      ),
    );
  }
}
