import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';
import '../services/workout_service.dart';
import '../models/muscle_summary.dart';

class WorkoutProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  
  List<DateTime> _workoutDates = [];
  Map<String, double> _prs = {};
  List<MuscleSummary> _muscleSummaries = [];
  bool _isLoading = false;
  bool _isLoadingAnalysis = false;
  bool _hasTodayWorkout = false;
  String? _error;
  double _totalCalories = 0;
  Map<DateTime, double> _dailyCalories = {};

  // Getters
  List<DateTime> get workoutDates => _workoutDates;
  Map<String, double> get prs => _prs;
  List<MuscleSummary> get muscleSummaries => _muscleSummaries;
  bool get isLoading => _isLoading;
  bool get isLoadingAnalysis => _isLoadingAnalysis;
  bool get hasTodayWorkout => _hasTodayWorkout;
  String? get error => _error;
  double get totalCalories => _totalCalories;
  Map<DateTime, double> get dailyCalories => _dailyCalories;
  
  int get streak => _calculateStreak();

  Future<void> loadDashboardData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Optimization: Limit to last 90 days
      final ninetyDaysAgo = DateTime.now().subtract(const Duration(days: 90));
      final dateStr = '${ninetyDaysAgo.year}-${ninetyDaysAgo.month.toString().padLeft(2, '0')}-${ninetyDaysAgo.day.toString().padLeft(2, '0')}';

      final workoutsRef = _firestoreService.workoutsCollection(user.uid)
          .where(FieldPath.documentId, isGreaterThanOrEqualTo: dateStr);
      
      final snapshot = await workoutsRef.get();

      final dates = snapshot.docs
          .map((doc) {
            try {
              return DateTime.parse(doc.id);
            } catch (e) {
              return null;
            }
          })
          .where((date) => date != null)
          .cast<DateTime>()
          .toList();

      final prs = <String, double>{};
      double totalCalories = 0;
      final dailyCalories = <DateTime, double>{};

      for (final doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>?;
        final exercises = data?['exercises'] as List<dynamic>?;
        
        // Add calories from this workout
        final workoutCalories = data?['calories'];
        if (workoutCalories is num) {
          final calories = workoutCalories.toDouble();
          totalCalories += calories;
          
          // Track daily calories
          try {
            final date = DateTime.parse(doc.id);
            // Normalize date to remove time
            final normalizedDate = DateTime(date.year, date.month, date.day);
            dailyCalories[normalizedDate] = (dailyCalories[normalizedDate] ?? 0) + calories;
          } catch (e) {
            print('Error parsing date for calories: $e');
          }
        }

        if (exercises != null) {
          for (final exercise in exercises) {
            final exerciseMap = exercise as Map<String, dynamic>;
            final name = exerciseMap['name'] ?? exerciseMap['exerciseName'] ?? '';
            final weights = exerciseMap['weight'];

            if (name.isNotEmpty && weights != null) {
              double maxWeight = 0;

              if (weights is List) {
                for (final w in weights) {
                  final weight = (w is num) ? w.toDouble() : 0.0;
                  if (weight > maxWeight) maxWeight = weight;
                }
              } else if (weights is num) {
                maxWeight = weights.toDouble();
              }

              if (maxWeight > 0 && (!prs.containsKey(name) || maxWeight > prs[name]!)) {
                prs[name] = maxWeight;
              }
            }
          }
        }
      }

      await _checkTodayWorkout(user.uid);

      _workoutDates = dates;
      _prs = prs;
      _totalCalories = totalCalories;
      _dailyCalories = dailyCalories;
      _isLoading = false;
      
      // _checkTodayWorkout already sets _hasTodayWorkout correctly based on Plan OR Log
      // so we don't need to re-calculate it from dates (which only includes Logs)
      
      notifyListeners();
    } on SocketException {
      _error = 'No internet connection. Please check your network and try again.';
      _isLoading = false;
      notifyListeners();
    } on FirebaseException catch (e) {
      if (e.code == 'unavailable') {
        _error = 'No internet connection. Please check your network and try again.';
      } else {
        _error = 'Something went wrong. Please try again later.';
      }
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Something went wrong. Please try again later.';
      _isLoading = false;
      notifyListeners();
      print('Error loading dashboard data: $e');
    }
  }

  Future<void> _checkTodayWorkout(String userId) async {
    try {
      final today = DateTime.now();
      final todayDateStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      
      bool hasWorkout = false;
      
      // Check Plan
      final plan = await _firestoreService.getWorkoutPlan(userId, todayDateStr);
      if (plan != null) {
        hasWorkout = true;
      } else {
        // Check Log
        final log = await _firestoreService.getWorkoutByDate(userId, todayDateStr);
        if (log != null) {
          hasWorkout = true;
        }
      }
      
      _hasTodayWorkout = hasWorkout;
    } catch (e) {
      print('Error checking today workout: $e');
    }
  }

  Future<void> analyzeMuscles() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    _isLoadingAnalysis = true;
    notifyListeners();

    try {
      final workoutService = WorkoutService();
      final summaries = await workoutService.analyzeMuscles(user.uid);
      
      // Sort by daysAgo descending (least trained first)
      summaries.sort((a, b) {
        final compare = b.daysAgo.compareTo(a.daysAgo);
        if (compare != 0) return compare;
        return a.muscleGroup.compareTo(b.muscleGroup); // Stable sort by name
      });

      _muscleSummaries = summaries;
      _isLoadingAnalysis = false;
      notifyListeners();
    } on SocketException {
      _error = 'No internet connection. Please check your network and try again.';
      _isLoadingAnalysis = false;
      notifyListeners();
    } on FirebaseException catch (e) {
      if (e.code == 'unavailable') {
        _error = 'No internet connection. Please check your network and try again.';
      } else {
        _error = 'Something went wrong. Please try again later.';
      }
      _isLoadingAnalysis = false;
      notifyListeners();
    } catch (e) {
      _error = 'Something went wrong. Please try again later.';
      _isLoadingAnalysis = false;
      notifyListeners();
      print('Error analyzing muscles: $e');
    }
  }

  int _calculateStreak() {
    if (_workoutDates.isEmpty) return 0;

    // Sort dates descending
    final sortedDates = _workoutDates.toList()..sort((a, b) => b.compareTo(a));
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    
    // Check if the most recent workout was today or yesterday
    final mostRecent = DateTime(
      sortedDates[0].year,
      sortedDates[0].month,
      sortedDates[0].day,
    );

    final difference = todayDate.difference(mostRecent).inDays;
    
    // If last workout was more than 1 day ago (yesterday), streak is broken
    // Unless the most recent IS today (difference 0) or yesterday (difference 1)
    if (difference > 1) return 0;

    int streak = 1;
    DateTime currentDate = mostRecent;

    for (int i = 1; i < sortedDates.length; i++) {
      final prevDate = DateTime(
        sortedDates[i].year,
        sortedDates[i].month,
        sortedDates[i].day,
      );

      final gap = currentDate.difference(prevDate).inDays;

      if (gap == 1) {
        streak++;
        currentDate = prevDate;
      } else if (gap == 0) {
        // Same day, continue
        continue;
      } else {
        // Gap > 1 day, streak ends
        break;
      }
    }

    return streak;
  }

  // PROGRESS SCREEN ANALYTICS METHODS

  /// Get detailed streak information including current and best streak
  Map<String, int> calculateDetailedStreak() {
    if (_workoutDates.isEmpty) {
      return {'current': 0, 'best': 0};
    }

    final sortedDates = _workoutDates.toList()..sort((a, b) => b.compareTo(a));
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    
    int currentStreak = 0;
    int bestStreak = 0;
    int tempStreak = 1;
    
    // Calculate current streak
    final mostRecent = DateTime(
      sortedDates[0].year,
      sortedDates[0].month,
      sortedDates[0].day,
    );
    
    final difference = todayDate.difference(mostRecent).inDays;
    
    if (difference <= 1) {
      currentStreak = 1;
      DateTime currentDate = mostRecent;
      
      for (int i = 1; i < sortedDates.length; i++) {
        final prevDate = DateTime(
          sortedDates[i].year,
          sortedDates[i].month,
          sortedDates[i].day,
        );
        
        final gap = currentDate.difference(prevDate).inDays;
        
        if (gap == 1) {
          currentStreak++;
          currentDate = prevDate;
        } else if (gap == 0) {
          continue;
        } else {
          break;
        }
      }
    }
    
    // Calculate best streak
    DateTime? lastDate;
    for (final date in sortedDates) {
      final normalizedDate = DateTime(date.year, date.month, date.day);
      
      if (lastDate == null) {
        lastDate = normalizedDate;
        tempStreak = 1;
      } else {
        final gap = lastDate.difference(normalizedDate).inDays;
        
        if (gap == 1) {
          tempStreak++;
          if (tempStreak > bestStreak) {
            bestStreak = tempStreak;
          }
        } else if (gap == 0) {
          continue;
        } else {
          tempStreak = 1;
        }
        
        lastDate = normalizedDate;
      }
    }
    
    if (tempStreak > bestStreak) {
      bestStreak = tempStreak;
    }
    
    return {'current': currentStreak, 'best': bestStreak};
  }

  /// Get streak calendar data for heatmap (last N days)
  List<Map<String, dynamic>> getStreakCalendar(int days) {
    final today = DateTime.now();
    final calendar = <Map<String, dynamic>>[];
    
    for (int i = days - 1; i >= 0; i--) {
      final date = today.subtract(Duration(days: i));
      final normalizedDate = DateTime(date.year, date.month, date.day);
      
      final hasWorkout = _workoutDates.any((workoutDate) {
        final normalized = DateTime(workoutDate.year, workoutDate.month, workoutDate.day);
        return normalized == normalizedDate;
      });
      
      calendar.add({
        'date': normalizedDate,
        'hasWorkout': hasWorkout,
      });
    }
    
    return calendar;
  }

  /// Get muscle group distribution (workout count by muscle)
  Map<String, int> getMuscleDistribution() {
    final distribution = <String, int>{};
    
    // Use muscle summaries to create distribution
    // Since we don't have workout count per muscle, we'll use a simplified approach
    // based on the number of muscle groups we have data for
    for (final summary in _muscleSummaries) {
      // Use daysAgo as an inverse indicator - more recent = more workouts
      // This is a simplification; ideally we'd track actual workout counts per muscle
      final estimatedWorkouts = summary.daysAgo == 0 ? 5 : (30 ~/ (summary.daysAgo + 1));
      distribution[summary.muscleGroup] = estimatedWorkouts;
    }
    
    return distribution;
  }

  /// Get volume progression over time (monthly aggregation)
  List<Map<String, dynamic>> getVolumeProgression(int months) {
    final now = DateTime.now();
    final progression = <Map<String, dynamic>>[];
    
    for (int i = months - 1; i >= 0; i--) {
      final monthDate = DateTime(now.year, now.month - i, 1);
      final monthStart = DateTime(monthDate.year, monthDate.month, 1);
      final monthEnd = DateTime(monthDate.year, monthDate.month + 1, 0);
      
      double totalVolume = 0;
      int workoutCount = 0;
      
      for (final date in _workoutDates) {
        if (date.isAfter(monthStart.subtract(const Duration(days: 1))) &&
            date.isBefore(monthEnd.add(const Duration(days: 1)))) {
          workoutCount++;
          // Note: We don't have individual workout volumes stored currently
          // This would need to be enhanced to fetch actual volume data
        }
      }
      
      progression.add({
        'month': monthDate,
        'volume': totalVolume,
        'workouts': workoutCount,
      });
    }
    
    return progression;
  }

  /// Get average workout duration
  /// Note: This requires storing workout durations in Firestore
  Duration getAverageDuration() {
    // Placeholder - would need actual duration data from workouts
    return const Duration(minutes: 45);
  }

  /// Get active days this month
  int getActiveDaysThisMonth() {
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);
    
    final activeDays = _workoutDates.where((date) {
      return date.year == now.year && date.month == now.month;
    }).map((date) => DateTime(date.year, date.month, date.day)).toSet();
    
    return activeDays.length;
  }

  /// Get total workouts count
  int get totalWorkouts => _workoutDates.length;

  /// Get total volume (sum of all PRs as approximation)
  double get totalVolume {
    return _prs.values.fold(0.0, (sum, weight) => sum + weight);
  }
}
