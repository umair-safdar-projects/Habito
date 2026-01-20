import '../presentation/habit/model/habit_model.dart';
import '../presentation/habit/model/completion_entry_model.dart';

class StreakCalculator {
  /// Calculate the current streak for a habit
  static int calculateCurrentStreak(Habit habit, List<CompletionEntry> completions) {
    if (completions.isEmpty) return 0;

    // Sort completions by date (newest first)
    final sortedCompletions = completions
        .where((c) => c.habitId == habit.id)
        .toList()
      ..sort((a, b) => b.completionDate.compareTo(a.completionDate));

    if (sortedCompletions.isEmpty) return 0;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    int streak = 0;
    DateTime checkDate = today;

    // Check if we need to account for today or yesterday
    final lastCompletion = sortedCompletions.first.completionDate;
    final lastCompletionDay = DateTime(lastCompletion.year, lastCompletion.month, lastCompletion.day);
    
    // If last completion is not today or yesterday, streak is broken
    final daysDiff = today.difference(lastCompletionDay).inDays;
    if (daysDiff > 1) return 0;
    
    // Start checking from the last completion date
    checkDate = lastCompletionDay;

    switch (habit.frequency) {
      case HabitFrequency.daily:
        streak = _calculateDailyStreak(sortedCompletions, checkDate);
        break;
      case HabitFrequency.weekly:
        streak = _calculateWeeklyStreak(habit, sortedCompletions, checkDate);
        break;
      case HabitFrequency.monthly:
        streak = _calculateMonthlyStreak(sortedCompletions, checkDate);
        break;
    }

    return streak;
  }

  /// Calculate the longest streak in history
  static int calculateLongestStreak(Habit habit, List<CompletionEntry> completions) {
    final habitCompletions = completions
        .where((c) => c.habitId == habit.id)
        .toList()
      ..sort((a, b) => a.completionDate.compareTo(b.completionDate));

    if (habitCompletions.isEmpty) return 0;

    int maxStreak = 0;
    int currentStreak = 1;
    
    for (int i = 1; i < habitCompletions.length; i++) {
      final prev = habitCompletions[i - 1].completionDate;
      final current = habitCompletions[i].completionDate;
      
      final prevDay = DateTime(prev.year, prev.month, prev.day);
      final currentDay = DateTime(current.year, current.month, current.day);
      
      final daysDiff = currentDay.difference(prevDay).inDays;
      
      if (habit.frequency == HabitFrequency.daily && daysDiff == 1) {
        currentStreak++;
      } else if (habit.frequency == HabitFrequency.weekly && daysDiff <= 7) {
        currentStreak++;
      } else if (habit.frequency == HabitFrequency.monthly && daysDiff <= 31) {
        currentStreak++;
      } else {
        maxStreak = maxStreak > currentStreak ? maxStreak : currentStreak;
        currentStreak = 1;
      }
    }
    
    return maxStreak > currentStreak ? maxStreak : currentStreak;
  }

  static int _calculateDailyStreak(List<CompletionEntry> completions, DateTime startDate) {
    int streak = 0;
    DateTime checkDate = startDate;

    for (var completion in completions) {
      final compDate = DateTime(
        completion.completionDate.year,
        completion.completionDate.month,
        completion.completionDate.day,
      );

      if (compDate.isAtSameMomentAs(checkDate)) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else if (compDate.isBefore(checkDate)) {
        // Gap in streak
        break;
      }
    }

    return streak;
  }

  static int _calculateWeeklyStreak(Habit habit, List<CompletionEntry> completions, DateTime startDate) {
    // For weekly habits, check if all selected days in each week are completed
    int streak = 0;
    DateTime checkDate = startDate;

    // Group completions by week
    final weeklyCompletions = <String, List<CompletionEntry>>{};
    for (var completion in completions) {
      final weekKey = _getWeekKey(completion.completionDate);
      weeklyCompletions.putIfAbsent(weekKey, () => []).add(completion);
    }

    // Check consecutive weeks
    while (true) {
      final weekKey = _getWeekKey(checkDate);
      final weekComps = weeklyCompletions[weekKey] ?? [];
      
      // Check if all selected days are completed
      bool weekComplete = true;
      for (var day in habit.selectedDays) {
        final targetDate = _getDateForDayInWeek(checkDate, day);
        final hasCompletion = weekComps.any((c) {
          final compDate = DateTime(c.completionDate.year, c.completionDate.month, c.completionDate.day);
          final target = DateTime(targetDate.year, targetDate.month, targetDate.day);
          return compDate.isAtSameMomentAs(target);
        });
        
        if (!hasCompletion && targetDate.isBefore(DateTime.now())) {
          weekComplete = false;
          break;
        }
      }

      if (weekComplete) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 7));
      } else {
        break;
      }
    }

    return streak;
  }

  static int _calculateMonthlyStreak(List<CompletionEntry> completions, DateTime startDate) {
    int streak = 0;
    DateTime checkDate = startDate;

    // Group completions by month
    final monthlyCompletions = <String, bool>{};
    for (var completion in completions) {
      final monthKey = '${completion.completionDate.year}-${completion.completionDate.month}';
      monthlyCompletions[monthKey] = true;
    }

    // Check consecutive months
    while (true) {
      final monthKey = '${checkDate.year}-${checkDate.month}';
      if (monthlyCompletions.containsKey(monthKey)) {
        streak++;
        checkDate = DateTime(checkDate.year, checkDate.month - 1, 1);
      } else {
        break;
      }
    }

    return streak;
  }

  static String _getWeekKey(DateTime date) {
    final startOfWeek = date.subtract(Duration(days: date.weekday - 1));
    return '${startOfWeek.year}-${startOfWeek.month}-${startOfWeek.day}';
  }

  static DateTime _getDateForDayInWeek(DateTime weekDate, int targetDay) {
    final currentDay = weekDate.weekday;
    final diff = targetDay - currentDay;
    return weekDate.add(Duration(days: diff));
  }
}
