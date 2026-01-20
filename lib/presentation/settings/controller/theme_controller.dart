import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../services/storage_service.dart';

class ThemeController extends GetxController {
  final _storage = StorageService();
  final _isDarkMode = false.obs;

  bool get isDarkMode => _isDarkMode.value;
  ThemeMode get themeMode => _isDarkMode.value ? ThemeMode.dark : ThemeMode.light;

  @override
  void onInit() {
    super.onInit();
    _loadThemePreference();
  }

  Future<void> _loadThemePreference() async {
    final settings = await _storage.getSettings();
    _isDarkMode.value = settings.isDarkMode;
  }

  Future<void> toggleTheme() async {
    _isDarkMode.value = !_isDarkMode.value;
    
    // Save preference
    final settings = await _storage.getSettings();
    await _storage.saveSettings(settings.copyWith(isDarkMode: _isDarkMode.value));
    
    // Update app theme
    Get.changeThemeMode(themeMode);
  }

  // Get glassmorphic colors based on theme
  Color get glassBackground {
    return _isDarkMode.value
        ? const Color(0xFF1A2332).withOpacity(0.3)
        : Colors.white.withOpacity(0.2);
  }

  Color get glassBorder {
    return _isDarkMode.value
        ? Colors.white.withOpacity(0.1)
        : Colors.white.withOpacity(0.3);
  }
}
