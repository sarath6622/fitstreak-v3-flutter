class StreakData {
  final int currentStreak;
  final int longestStreak;
  final int workoutsThisWeek;

  StreakData({
    required this.currentStreak,
    required this.longestStreak,
    required this.workoutsThisWeek,
  });
}

class StreakCalculator {
  /// Calculate streak based on weekly frequency target
  /// dates should be in YYYY-MM-DD format
  static StreakData calculateWeeklyFrequencyStreak(
    List<String> dates,
    int weeklyFrequency,
  ) {
    if (dates.isEmpty) {
      return StreakData(
        currentStreak: 0,
        longestStreak: 0,
        workoutsThisWeek: 0,
      );
    }

    final sortedDates = dates.map((d) => DateTime.parse(d)).toList()
      ..sort((a, b) => a.compareTo(b));

    // Group workouts by ISO week
    final weeksMap = <String, List<DateTime>>{};
    for (final date in sortedDates) {
      final weekKey = _getYearWeek(date);
      weeksMap.putIfAbsent(weekKey, () => []).add(date);
    }

    final sortedWeeks = weeksMap.keys.toList()
      ..sort((a, b) {
        final aParts = a.split('-W');
        final bParts = b.split('-W');
        final aYear = int.parse(aParts[0]);
        final aWeek = int.parse(aParts[1]);
        final bYear = int.parse(bParts[0]);
        final bWeek = int.parse(bParts[1]);
        return aYear == bYear ? aWeek - bWeek : aYear - bYear;
      });

    int currentStreak = 0;
    int longestStreak = 0;

    final today = DateTime.now();
    final currentWeekKey = _getYearWeek(today);
    final workoutsThisWeek = weeksMap[currentWeekKey]?.length ?? 0;

    for (int i = 0; i < sortedWeeks.length; i++) {
      final weekKey = sortedWeeks[i];
      final workouts = weeksMap[weekKey]!.length;

      if (weekKey != currentWeekKey) {
        // Past weeks: either met target or streak resets
        if (workouts >= weeklyFrequency) {
          currentStreak += workouts; // count workout days in successful weeks
        } else {
          currentStreak = 0;
        }
      } else {
        // Current week: keep streak alive if target still achievable
        final end = _endOfISOWeek(today);
        final todayMidnight = DateTime(today.year, today.month, today.day);
        final daysLeft = ((end.difference(todayMidnight).inHours) / 24).ceil() + 1;
        final stillPossible = workouts + daysLeft >= weeklyFrequency;

        if (workouts >= weeklyFrequency || stillPossible) {
          currentStreak += workouts; // add logged days so far
        } else {
          currentStreak = 0; // cannot meet target anymore this week
        }
      }

      longestStreak = longestStreak > currentStreak ? longestStreak : currentStreak;
    }

    return StreakData(
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      workoutsThisWeek: workoutsThisWeek,
    );
  }

  /// Get start of ISO week (Monday)
  static DateTime _startOfISOWeek(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    final day = (d.weekday + 6) % 7; // 0 = Monday
    return d.subtract(Duration(days: day));
  }

  /// Get end of ISO week (Sunday)
  static DateTime _endOfISOWeek(DateTime date) {
    final start = _startOfISOWeek(date);
    return start.add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));
  }

  /// Get year-week string (e.g., "2025-W2")
  static String _getYearWeek(DateTime date) {
    final weekStart = _startOfISOWeek(date);
    final jan4 = DateTime(weekStart.year, 1, 4);
    final week1 = _startOfISOWeek(jan4);
    final diffDays = weekStart.difference(week1).inDays;
    final weekNum = (diffDays / 7).floor() + 1;
    return '${weekStart.year}-W$weekNum';
  }
}
