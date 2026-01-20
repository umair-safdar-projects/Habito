class UserSettings {
  final String wakeUpTime; // Format: "HH:mm"
  final String sleepTime; // Format: "HH:mm"
  final int dailyTarget;
  final bool isDarkMode;
  final bool hasCompletedOnboarding;

  UserSettings({
    this.wakeUpTime = '07:00',
    this.sleepTime = '23:00',
    this.dailyTarget = 3,
    this.isDarkMode = false,
    this.hasCompletedOnboarding = false,
  });

  // JSON Serialization
  Map<String, dynamic> toJson() {
    return {
      'wakeUpTime': wakeUpTime,
      'sleepTime': sleepTime,
      'dailyTarget': dailyTarget,
      'isDarkMode': isDarkMode,
      'hasCompletedOnboarding': hasCompletedOnboarding,
    };
  }

  factory UserSettings.fromJson(Map<String, dynamic> json) {
    return UserSettings(
      wakeUpTime: json['wakeUpTime'] ?? '07:00',
      sleepTime: json['sleepTime'] ?? '23:00',
      dailyTarget: json['dailyTarget'] ?? 3,
      isDarkMode: json['isDarkMode'] ?? false,
      hasCompletedOnboarding: json['hasCompletedOnboarding'] ?? false,
    );
  }

  // Create a copy with updated fields
  UserSettings copyWith({
    String? wakeUpTime,
    String? sleepTime,
    int? dailyTarget,
    bool? isDarkMode,
    bool? hasCompletedOnboarding,
  }) {
    return UserSettings(
      wakeUpTime: wakeUpTime ?? this.wakeUpTime,
      sleepTime: sleepTime ?? this.sleepTime,
      dailyTarget: dailyTarget ?? this.dailyTarget,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      hasCompletedOnboarding: hasCompletedOnboarding ?? this.hasCompletedOnboarding,
    );
  }
}
