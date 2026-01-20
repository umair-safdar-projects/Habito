import 'package:get/get.dart';
import '../model/completion_entry_model.dart';
import '../model/habit_model.dart';
import '../../../services/storage_service.dart';
import 'habit_controller.dart';

class CompletionController extends GetxController {
  final _storage = StorageService();
  final habitController = Get.find<HabitController>();

  // Check if habit is completed for a specific date
  bool isHabitCompleted(String habitId, DateTime date) {
    final completions = habitController.completions;
    return completions.any((c) {
      return c.habitId == habitId &&
          c.completionDate.year == date.year &&
          c.completionDate.month == date.month &&
          c.completionDate.day == date.day;
    });
  }

  // Toggle habit completion for today
  Future<void> toggleHabitCompletion(String habitId, {String notes = ''}) async {
    final now = DateTime.now();
    await toggleHabitCompletionForDate(habitId, now, notes: notes);
  }

  // Toggle habit completion for a specific date
  Future<void> toggleHabitCompletionForDate(
    String habitId,
    DateTime date, {
    String notes = '',
  }) async {
    if (isHabitCompleted(habitId, date)) {
      // Remove completion
      await _storage.removeCompletion(habitId, date);
    } else {
      // Add completion
      final completion = CompletionEntry(
        habitId: habitId,
        completionDate: date,
        notes: notes,
      );
      await _storage.addCompletion(completion);
      
      // Trigger Celebration only when marking as done
      habitController.celebrate();
    }

    // Reload completions and update streaks
    await habitController.loadCompletions();
  }

  // Add or update notes for a completion
  Future<void> updateCompletionNotes(
    String habitId,
    DateTime date,
    String notes,
  ) async {
    final completions = await _storage.getCompletions();
    final index = completions.indexWhere((c) {
      return c.habitId == habitId &&
          c.completionDate.year == date.year &&
          c.completionDate.month == date.month &&
          c.completionDate.day == date.day;
    });

    if (index != -1) {
      final updated = completions[index].copyWith(notes: notes);
      completions[index] = updated;
      await _storage.saveCompletions(completions);
      await habitController.loadCompletions();
    }
  }

  // Get completion entry for a specific habit and date
  CompletionEntry? getCompletionEntry(String habitId, DateTime date) {
    final completions = habitController.completions;
    try {
      return completions.firstWhere((c) {
        return c.habitId == habitId &&
            c.completionDate.year == date.year &&
            c.completionDate.month == date.month &&
            c.completionDate.day == date.day;
      });
    } catch (e) {
      return null;
    }
  }

  // Get all completions for a habit
  List<CompletionEntry> getHabitCompletions(String habitId) {
    return habitController.completions
        .where((c) => c.habitId == habitId)
        .toList()
      ..sort((a, b) => b.completionDate.compareTo(a.completionDate));
  }

  // Reschedule habit (update frequency and/or start date)
  Future<void> rescheduleHabit(
    String habitId,
    HabitFrequency? newFrequency,
    List<int>? newSelectedDays,
    DateTime? newStartDate,
  ) async {
    final habit = habitController.getHabitById(habitId);
    if (habit == null) return;

    final updated = habit.copyWith(
      frequency: newFrequency ?? habit.frequency,
      selectedDays: newSelectedDays ?? habit.selectedDays,
      startDate: newStartDate ?? habit.startDate,
    );

    await habitController.updateHabit(updated);
  }
}
