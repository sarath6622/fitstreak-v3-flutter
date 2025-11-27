import 'tracking_models.dart';
import 'dart:math' as math;

class ExerciseAnalytics {
  final List<WorkoutHistory> history;
  final String exerciseName;

  ExerciseAnalytics({
    required this.history,
    required this.exerciseName,
  });

  // Current performance (most recent workout)
  WorkoutHistory? get currentWorkout => history.isNotEmpty ? history.first : null;

  // All-time PR
  PRRecord get allTimePR {
    if (history.isEmpty) {
      return PRRecord(weight: 0, reps: 0, date: DateTime.now());
    }

    double maxWeight = 0;
    int repsAtMax = 0;
    DateTime prDate = history.first.date;

    for (var workout in history) {
      for (var set in workout.sets) {
        if (set.weight > maxWeight) {
          maxWeight = set.weight;
          repsAtMax = set.reps;
          prDate = workout.date;
        }
      }
    }

    return PRRecord(weight: maxWeight, reps: repsAtMax, date: prDate);
  }

  // Estimated 1RM using Epley formula
  double get estimated1RM {
    if (history.isEmpty) return 0;

    double max1RM = 0;
    for (var workout in history) {
      for (var set in workout.sets) {
        if (set.reps > 0) {
          final e1rm = set.weight * (1 + set.reps / 30);
          if (e1rm > max1RM) max1RM = e1rm;
        }
      }
    }
    return max1RM;
  }

  // Total volume across all history
  double get totalVolume {
    return history.fold(0.0, (sum, workout) => sum + workout.totalVolume);
  }

  // Total sets performed
  int get totalSets {
    return history.fold(0, (sum, workout) => sum + workout.sets.length);
  }

  // Growth percentage (current vs 6 months ago)
  double get growthPercentage {
    if (history.length < 2) return 0;

    final recent = history.first;
    final old = history.last;

    final recentMax = recent.sets.map((s) => s.weight).reduce(math.max);
    final oldMax = old.sets.map((s) => s.weight).reduce(math.max);

    if (oldMax == 0) return 0;
    return ((recentMax - oldMax) / oldMax) * 100;
  }

  // Workouts this month
  int get workoutsThisMonth {
    final now = DateTime.now();
    final thisMonth = DateTime(now.year, now.month);
    
    return history.where((w) {
      return w.date.year == thisMonth.year && w.date.month == thisMonth.month;
    }).length;
  }

  // Success rate (sets with target reps achieved)
  double get successRate {
    if (history.isEmpty) return 0;

    int totalSets = 0;
    int successfulSets = 0;

    for (var workout in history) {
      for (var set in workout.sets) {
        totalSets++;
        // Consider successful if reps >= 8 (arbitrary threshold)
        if (set.reps >= 8) successfulSets++;
      }
    }

    return totalSets > 0 ? (successfulSets / totalSets) * 100 : 0;
  }

  // Best day of week analysis
  String get bestDayOfWeek {
    if (history.isEmpty) return 'N/A';

    final dayPerformance = <int, List<double>>{};

    for (var workout in history) {
      final day = workout.date.weekday;
      final maxWeight = workout.sets.map((s) => s.weight).reduce(math.max);
      
      dayPerformance.putIfAbsent(day, () => []);
      dayPerformance[day]!.add(maxWeight);
    }

    // Find day with highest average
    int bestDay = 1;
    double bestAvg = 0;

    dayPerformance.forEach((day, weights) {
      final avg = weights.reduce((a, b) => a + b) / weights.length;
      if (avg > bestAvg) {
        bestAvg = avg;
        bestDay = day;
      }
    });

    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[bestDay - 1];
  }

  // Average recovery time (days between workouts)
  double get avgRecoveryDays {
    if (history.length < 2) return 0;

    final sortedHistory = List<WorkoutHistory>.from(history)
      ..sort((a, b) => a.date.compareTo(b.date));

    double totalDays = 0;
    for (int i = 1; i < sortedHistory.length; i++) {
      totalDays += sortedHistory[i].date.difference(sortedHistory[i - 1].date).inDays;
    }

    return totalDays / (sortedHistory.length - 1);
  }

  // Volume trend (monthly growth)
  double get volumeTrendPercentage {
    if (history.length < 2) return 0;

    final now = DateTime.now();
    final thisMonth = history.where((w) => 
      w.date.year == now.year && w.date.month == now.month
    );
    final lastMonth = history.where((w) {
      final lastMonthDate = DateTime(now.year, now.month - 1);
      return w.date.year == lastMonthDate.year && w.date.month == lastMonthDate.month;
    });

    if (thisMonth.isEmpty || lastMonth.isEmpty) return 0;

    final thisMonthVol = thisMonth.fold(0.0, (sum, w) => sum + w.totalVolume);
    final lastMonthVol = lastMonth.fold(0.0, (sum, w) => sum + w.totalVolume);

    if (lastMonthVol == 0) return 0;
    return ((thisMonthVol - lastMonthVol) / lastMonthVol) * 100;
  }

  // Consistency check (reps variation)
  bool get isConsistentReps {
    if (history.isEmpty) return false;

    final allReps = <int>[];
    for (var workout in history) {
      for (var set in workout.sets) {
        allReps.add(set.reps);
      }
    }

    if (allReps.isEmpty) return false;

    final avg = allReps.reduce((a, b) => a + b) / allReps.length;
    final variance = allReps.map((r) => math.pow(r - avg, 2)).reduce((a, b) => a + b) / allReps.length;
    final stdDev = math.sqrt(variance);

    // Consistent if std dev < 2
    return stdDev < 2;
  }

  // Generate insights
  List<String> get insights {
    final insights = <String>[];

    if (isConsistentReps) {
      insights.add('Consistent rep range across all sets');
    }

    final recovery = avgRecoveryDays;
    if (recovery > 0) {
      insights.add('Recovery time averaging ${recovery.toStringAsFixed(0)} hours between sessions');
    }

    if (bestDayOfWeek != 'N/A') {
      insights.add('Best performance on ${bestDayOfWeek}s');
    }

    final volTrend = volumeTrendPercentage;
    if (volTrend > 0) {
      insights.add('Volume trending up ${volTrend.toStringAsFixed(0)}% monthly');
    } else if (volTrend < 0) {
      insights.add('Volume trending down ${volTrend.abs().toStringAsFixed(0)}% monthly');
    }

    return insights;
  }

  // Generate recommendation
  String get recommendation {
    if (history.isEmpty) return 'Start tracking to get recommendations';

    final current = currentWorkout!;
    final maxWeight = current.sets.map((s) => s.weight).reduce(math.max);
    final avgReps = current.sets.map((s) => s.reps).reduce((a, b) => a + b) / current.sets.length;

    if (avgReps >= 12) {
      return 'Ready for ${(maxWeight + 2.5).toStringAsFixed(1)}kg next workout';
    } else if (avgReps <= 6) {
      return 'Consider reducing to ${(maxWeight - 2.5).toStringAsFixed(1)}kg for better form';
    } else {
      return 'Maintain ${maxWeight.toStringAsFixed(1)}kg and aim for ${(avgReps + 1).toInt()}-${(avgReps + 2).toInt()} reps';
    }
  }

  // Status relative to PR
  String get statusMessage {
    if (history.isEmpty) return 'Start your journey!';

    final pr = allTimePR;
    final current = currentWorkout!;
    final currentMax = current.sets.map((s) => s.weight).reduce(math.max);

    if (currentMax >= pr.weight) {
      return 'At your peak! 🔥';
    }

    final diff = ((pr.weight - currentMax) / pr.weight) * 100;
    if (diff < 5) {
      return 'Very close to your PR!';
    } else if (diff < 15) {
      return 'You\'re ${diff.toStringAsFixed(0)}% below your peak - Let\'s get it back!';
    } else {
      return 'Building back up - stay consistent!';
    }
  }
}

class PRRecord {
  final double weight;
  final int reps;
  final DateTime date;

  PRRecord({
    required this.weight,
    required this.reps,
    required this.date,
  });
}
