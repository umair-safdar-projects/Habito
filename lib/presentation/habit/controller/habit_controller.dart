import 'package:flutter/material.dart'; // Required for DateUtils
import 'package:get/get.dart';
import '../model/habit_model.dart';
import '../model/completion_entry_model.dart';
import '../../../services/storage_service.dart';
import '../../../utils/streak_calculator.dart';
import '../../../utils/validators.dart';
import 'package:confetti/confetti.dart';


class HabitController extends GetxController {
  final _storage = StorageService();

  final habits = <Habit>[].obs;
  final completions = <CompletionEntry>[].obs;
  final selectedCategories = <CategoryTag>[].obs;
  final isLoading = false.obs;

  late ConfettiController confettiController;

  @override
  void onInit() {
    super.onInit();
    confettiController = ConfettiController(duration: const Duration(seconds: 1));
    loadHabits();
    loadCompletions();
  }

  @override
  void onClose() {
    confettiController.dispose();
    super.onClose();
  }


  // --- Core Loading Logic ---

  Future<void> loadHabits() async {
    isLoading.value = true;
    try {
      final loadedHabits = await _storage.getHabits();
      loadedHabits.sort((a, b) => (a.sortOrder).compareTo(b.sortOrder));
      habits.assignAll(loadedHabits);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadCompletions() async {
    final loadedCompletions = await _storage.getCompletions();
    completions.assignAll(loadedCompletions);
    _updateStreaks();
  }

  // --- Methods for Dashboard & Filters ---

  List<Habit> get filteredHabits {
    if (selectedCategories.isEmpty) {
      return habits;
    }
    return habits.where((h) => selectedCategories.contains(h.categoryTag)).toList();
  }

  void toggleCategoryFilter(CategoryTag category) {
    if (selectedCategories.contains(category)) {
      selectedCategories.remove(category);
    } else {
      selectedCategories.add(category);
    }
  }

  // --- CRUD Operations (Fixed Missing Methods) ---

  Future<bool> addHabit(Habit habit) async {
    final titleError = Validators.validateHabitTitle(habit.title, habits);
    if (titleError != null) {
      Get.snackbar('Validation Error', titleError, snackPosition: SnackPosition.BOTTOM);
      return false;
    }
    try {
      await _storage.addHabit(habit);
      await loadHabits();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateHabit(Habit habit) async {
    try {
      await _storage.updateHabit(habit);
      await loadHabits();
      _updateStreaks(); // Ensure streaks recalculate if frequency changed
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> deleteHabit(String habitId) async {
    try {
      await _storage.deleteHabit(habitId);
      await loadHabits();
      await loadCompletions();
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete habit');
    }
  }

  Habit? getHabitById(String id) {
    return habits.firstWhereOrNull((h) => h.id == id);
  }

  Future<void> reorderHabits(int oldIndex, int newIndex) async {
    if (oldIndex < newIndex) newIndex -= 1;
    final habit = habits.removeAt(oldIndex);
    habits.insert(newIndex, habit);

    for (int i = 0; i < habits.length; i++) {
      habits[i] = habits[i].copyWith(sortOrder: i);
      await _storage.updateHabit(habits[i]);
    }
  }

  // --- Completion Logic (Fixed isSameDay) ---

  Future<void> toggleCompletion(String habitId, DateTime date) async {
    final index = completions.indexWhere((c) =>
    c.habitId == habitId && DateUtils.isSameDay(c.completionDate, date));

    if (index != -1) {
      await _storage.removeCompletion(habitId, date);
    } else {
      await _storage.addCompletion(CompletionEntry(
        habitId: habitId,
        completionDate: date,
      ));
    }
    await loadCompletions();
  }

  void _updateStreaks() {
    for (int i = 0; i < habits.length; i++) {
      final habit = habits[i];
      final habitCompletions = completions.where((c) => c.habitId == habit.id).toList();
      final currentStreak = StreakCalculator.calculateCurrentStreak(habit, habitCompletions);
      final longestStreak = StreakCalculator.calculateLongestStreak(habit, habitCompletions);

      if (habit.currentStreak != currentStreak || habit.longestStreak != longestStreak) {
        final updatedHabit = habit.copyWith(
          currentStreak: currentStreak,
          longestStreak: longestStreak,
        );
        _storage.updateHabit(updatedHabit);
        habits[i] = updatedHabit; // This triggers the UI update
      }
    }
  }

  void celebrate() {
    confettiController.play();
  }

  int get todayCompletionCount {

    final now = DateTime.now();
    return completions.where((c) => DateUtils.isSameDay(c.completionDate, now)).length;
  }
}