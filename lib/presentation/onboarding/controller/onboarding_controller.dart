import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:habito/routes/app_routes.dart';
import '../../settings/model/user_settings_model.dart';
import '../../../services/storage_service.dart';
import '../../habit/model/habit_model.dart';

class OnboardingController extends GetxController {
  final _storage = StorageService();

  final PageController pageController = PageController();

  final currentStep = 0.obs;
  final wakeUpTime = '07:00'.obs;
  final sleepTime = '23:00'.obs;
  final dailyTarget = 3.obs;
  final selectedHabits = <String>[].obs;

  final habitSuggestions = [
    {'title': 'Morning Exercise', 'category': 'health'},
    {'title': 'Drink Water', 'category': 'health'},
    {'title': 'Meditation', 'category': 'mindset'},
    {'title': 'Read Book', 'category': 'mindset'},
    {'title': 'Work on Project', 'category': 'work'},
    {'title': 'Learn New Skill', 'category': 'work'},
  ];

  @override
  void onInit() {
    super.onInit();
    // Load existing settings if they exist
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final settings = await _storage.getSettings();
    // Only update values if they aren't the default '00:00' or similar
    // UserSettings likely provides default values in its constructor
    wakeUpTime.value = settings.wakeUpTime;
    sleepTime.value = settings.sleepTime;
    dailyTarget.value = settings.dailyTarget;
  }

  // Method to save settings specifically from the Settings Tab
  Future<void> saveSettingsToDisk() async {
    final settings = UserSettings(
      wakeUpTime: wakeUpTime.value,
      sleepTime: sleepTime.value,
      dailyTarget: dailyTarget.value,
      hasCompletedOnboarding: true, // If we are in settings, this is true
    );
    await _storage.saveSettings(settings);
  }

  void nextStep() {
    if (currentStep.value < 3) {
      currentStep.value++;
      pageController.animateToPage(
        currentStep.value,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void previousStep() {
    if (currentStep.value > 0) {
      currentStep.value--;
      pageController.animateToPage(
        currentStep.value,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  Future<void> skipOnboarding() async {
    // Save default/current settings but mark as completed
    final settings = UserSettings(
      wakeUpTime: wakeUpTime.value,
      sleepTime: sleepTime.value,
      dailyTarget: dailyTarget.value,
      hasCompletedOnboarding: true,
    );
    await _storage.saveSettings(settings);
    
    _completeOnboarding();
  }

  bool validateCurrentStep() {
    switch (currentStep.value) {
      case 0: // Wake-up time
        return wakeUpTime.value.isNotEmpty;
      case 1: // Sleep time
        return sleepTime.value.isNotEmpty && _validateSleepTime();
      case 2: // Daily target
        return dailyTarget.value > 0 && dailyTarget.value <= 20;
      case 3: // Initial habits
        return true;
      default:
        return true;
    }
  }

  bool _validateSleepTime() {
    return sleepTime.value != wakeUpTime.value;
  }

  void toggleHabitSelection(String habitTitle) {
    if (selectedHabits.contains(habitTitle)) {
      selectedHabits.remove(habitTitle);
    } else {
      selectedHabits.add(habitTitle);
    }
  }

  Future<void> completeOnboarding() async {
    final settings = UserSettings(
      wakeUpTime: wakeUpTime.value,
      sleepTime: sleepTime.value,
      dailyTarget: dailyTarget.value,
      hasCompletedOnboarding: true,
    );

    await _storage.saveSettings(settings);

    if (selectedHabits.isNotEmpty) {
      for (final habitTitle in selectedHabits) {
        final suggestion = habitSuggestions.firstWhere(
                (s) => s['title'] == habitTitle,
            orElse: () => {'category': 'health'});

        final habit = Habit(
          id: DateTime.now().millisecondsSinceEpoch.toString() + habitTitle.hashCode.toString(),
          title: habitTitle,
          description: 'Started during onboarding',
          startDate: DateTime.now(),
          frequency: HabitFrequency.daily,
          categoryTag: CategoryTag.values.firstWhere(
                  (e) => e.toString().split('.').last == suggestion['category'],
              orElse: () => CategoryTag.health),
        );
        await _storage.addHabit(habit);
      }
    }

    _completeOnboarding();
  }

  void _completeOnboarding() {
    Get.offAllNamed(AppRoutes.home);
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}