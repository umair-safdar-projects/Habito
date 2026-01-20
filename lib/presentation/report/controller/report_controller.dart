import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../habit/model/habit_model.dart';
import '../../../utils/date_helpers.dart';
import '../../habit/controller/habit_controller.dart';

class ReportController extends GetxController {
  final habitController = Get.find<HabitController>();
  final selectedDateRange = Rx<DateTimeRange?>(null);

  @override
  void onInit() {
    super.onInit();
    final now = DateTime.now();
    selectedDateRange.value = DateTimeRange(
      start: DateHelpers.startOfWeek(now),
      end: DateHelpers.endOfWeek(now),
    );

    // REACTION: This ensures the report tab UI refreshes
    // when a habit is checked/unchecked on the home screen
    ever(habitController.completions, (_) => update());
    ever(habitController.habits, (_) => update());
  }

  Map<String, double> getWeeklyProgressData() {
    final now = DateTime.now();
    final weekDates = DateHelpers.getDatesInWeek(now);
    final completions = habitController.completions;
    final Map<String, double> data = {};

    for (var date in weekDates) {
      final dayName = DateHelpers.getShortDayName(date.weekday);
      final dayCompletions = completions.where((c) =>
          DateUtils.isSameDay(c.completionDate, date)).length;
      data[dayName] = dayCompletions.toDouble();
    }
    return data;
  }

  Map<DateTime, int> getMonthlyHeatmapData(DateTime month) {
    final dates = DateHelpers.getDatesInMonth(month);
    final completions = habitController.completions;
    final Map<DateTime, int> data = {};

    for (var date in dates) {
      final dayCompletions = completions.where((c) =>
          DateUtils.isSameDay(c.completionDate, date)).length;
      data[date] = dayCompletions;
    }
    return data;
  }

  int get totalHabits => habitController.habits.length;

  int get longestStreak {
    if (habitController.habits.isEmpty) return 0;
    return habitController.habits.fold<int>(
        0, (max, habit) => habit.longestStreak > max ? habit.longestStreak : max);
  }

  double getCompletionRate() {
    final range = selectedDateRange.value;
    if (range == null || habitController.habits.isEmpty) return 0;

    final habits = habitController.habits;
    final completions = habitController.completions;
    final daysInRange = range.end.difference(range.start).inDays + 1;

    int expected = 0;
    int actual = 0;

    for (var habit in habits) {
      final habitStartDate = DateHelpers.startOfDay(habit.startDate);

      for (int i = 0; i < daysInRange; i++) {
        // date from range is already start of day (midnight)
        final date = range.start.add(Duration(days: i));
        
        // Fix: Use startOfDay for comparison to ensure 'today' is included
        if (date.isBefore(habitStartDate)) continue;

        // Fix: Do not count future dates in the expected count
        if (date.isAfter(DateHelpers.startOfDay(DateTime.now()))) continue;

        bool shouldDo = false;
        if (habit.frequency == HabitFrequency.daily) {
          shouldDo = true;
        } else if (habit.frequency == HabitFrequency.weekly) {
          shouldDo = habit.selectedDays.contains(date.weekday);
        } else if (habit.frequency == HabitFrequency.monthly) {
          // For monthly, checking "daily adherence" is tricky.
          // We'll treat it as "active" for now to include it in stats 
          // if it's within the valid range, effectively treating it like Daily 
          // for the purpose of "potential" vs "actual".
          // Or strictly: one entry per month? 
          // Given the UI is "Weekly Progress", showing Monthly habits is ambiguous.
          // Let's assume for now the user treats Monthly as "Active" every day 
          // until meaningful "Monthly" logic is defined.
          // However, for correct % calculation avoiding "missing habits":
          shouldDo = true; 
        }

        if (shouldDo) {
          expected++;
          if (completions.any((c) => c.habitId == habit.id && DateUtils.isSameDay(c.completionDate, date))) {
            actual++;
          }
        }
      }
    }
    return expected == 0 ? 0 : (actual / expected) * 100;
  }
}