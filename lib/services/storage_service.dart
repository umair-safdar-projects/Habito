import 'package:get_storage/get_storage.dart';
import '../presentation/habit/model/habit_model.dart';
import '../presentation/habit/model/completion_entry_model.dart';
import '../presentation/settings/model/user_settings_model.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  final _storage = GetStorage();

  // Storage Keys
  static const String _habitsKey = 'habits';
  static const String _completionsKey = 'completions';
  static const String _settingsKey = 'settings';

  // Habits CRUD
  Future<List<Habit>> getHabits() async {
    final data = _storage.read<List>(_habitsKey);
    if (data == null) return [];
    return data.map((json) => Habit.fromJson(Map<String, dynamic>.from(json))).toList();
  }

  Future<void> saveHabits(List<Habit> habits) async {
    await _storage.write(_habitsKey, habits.map((h) => h.toJson()).toList());
  }

  Future<void> addHabit(Habit habit) async {
    final habits = await getHabits();
    habits.add(habit);
    await saveHabits(habits);
  }

  Future<void> updateHabit(Habit habit) async {
    final habits = await getHabits();
    final index = habits.indexWhere((h) => h.id == habit.id);
    if (index != -1) {
      habits[index] = habit;
      await saveHabits(habits);
    }
  }

  Future<void> deleteHabit(String habitId) async {
    final habits = await getHabits();
    habits.removeWhere((h) => h.id == habitId);
    await saveHabits(habits);
    
    // Also delete associated completions
    final completions = await getCompletions();
    completions.removeWhere((c) => c.habitId == habitId);
    await saveCompletions(completions);
  }

  // Completions CRUD
  Future<List<CompletionEntry>> getCompletions() async {
    final data = _storage.read<List>(_completionsKey);
    if (data == null) return [];
    return data.map((json) => CompletionEntry.fromJson(Map<String, dynamic>.from(json))).toList();
  }

  Future<void> saveCompletions(List<CompletionEntry> completions) async {
    await _storage.write(_completionsKey, completions.map((c) => c.toJson()).toList());
  }

  Future<void> addCompletion(CompletionEntry completion) async {
    final completions = await getCompletions();
    completions.add(completion);
    await saveCompletions(completions);
  }

  Future<void> removeCompletion(String habitId, DateTime date) async {
    final completions = await getCompletions();
    completions.removeWhere((c) => 
      c.habitId == habitId && 
      c.completionDate.year == date.year &&
      c.completionDate.month == date.month &&
      c.completionDate.day == date.day
    );
    await saveCompletions(completions);
  }

  Future<List<CompletionEntry>> getCompletionsForHabit(String habitId) async {
    final completions = await getCompletions();
    return completions.where((c) => c.habitId == habitId).toList();
  }

  // User Settings
  Future<UserSettings> getSettings() async {
    final data = _storage.read<Map>(_settingsKey);
    if (data == null) return UserSettings();
    return UserSettings.fromJson(Map<String, dynamic>.from(data));
  }

  Future<void> saveSettings(UserSettings settings) async {
    await _storage.write(_settingsKey, settings.toJson());
  }

  // Clear all data (for testing)
  Future<void> clearAll() async {
    await _storage.erase();
  }
}
