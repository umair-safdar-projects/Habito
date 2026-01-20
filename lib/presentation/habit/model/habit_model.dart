enum HabitFrequency {
  daily,
  weekly,
  monthly,
}

enum CategoryTag {
  health,
  work,
  mindset,
}

class Habit {
  final String id;
  final String title;
  final String description;
  final DateTime startDate;
  final HabitFrequency frequency;
  final List<int> selectedDays; // For weekly: 1=Mon, 7=Sun
  final CategoryTag categoryTag;
  final int sortOrder;
  int currentStreak;
  int longestStreak;

  Habit({
    required this.id,
    required this.title,
    required this.description,
    required this.startDate,
    required this.frequency,
    this.selectedDays = const [],
    required this.categoryTag,
    this.sortOrder = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
  });

  // JSON Serialization
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'startDate': startDate.toIso8601String(),
      'frequency': frequency.toString().split('.').last,
      'selectedDays': selectedDays,
      'categoryTag': categoryTag.toString().split('.').last,
      'sortOrder': sortOrder,
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
    };
  }

  factory Habit.fromJson(Map<String, dynamic> json) {
    return Habit(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      startDate: DateTime.parse(json['startDate']),
      frequency: HabitFrequency.values.firstWhere(
        (e) => e.toString().split('.').last == json['frequency'],
      ),
      selectedDays: List<int>.from(json['selectedDays'] ?? []),
      categoryTag: CategoryTag.values.firstWhere(
        (e) => e.toString().split('.').last == json['categoryTag'],
      ),
      sortOrder: json['sortOrder'] ?? 0,
      currentStreak: json['currentStreak'] ?? 0,
      longestStreak: json['longestStreak'] ?? 0,
    );
  }

  // Create a copy with updated fields
  Habit copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? startDate,
    HabitFrequency? frequency,
    List<int>? selectedDays,
    CategoryTag? categoryTag,
    int? sortOrder,
    int? currentStreak,
    int? longestStreak,
  }) {
    return Habit(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      startDate: startDate ?? this.startDate,
      frequency: frequency ?? this.frequency,
      selectedDays: selectedDays ?? this.selectedDays,
      categoryTag: categoryTag ?? this.categoryTag,
      sortOrder: sortOrder ?? this.sortOrder,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
    );
  }

  // Validation
  bool isValid() {
    if (title.trim().isEmpty) return false;
    if (frequency == HabitFrequency.weekly && selectedDays.isEmpty) return false;
    return true;
  }
}
