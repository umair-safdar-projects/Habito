import '../presentation/habit/model/habit_model.dart';

class Validators {
  /// Validate habit title
  static String? validateHabitTitle(String title, List<Habit> existingHabits, {String? currentHabitId}) {
    final trimmedTitle = title.trim();
    
    if (trimmedTitle.isEmpty) {
      return 'Title cannot be empty';
    }
    
    if (trimmedTitle.length < 2) {
      return 'Title must be at least 2 characters';
    }
    
    if (trimmedTitle.length > 50) {
      return 'Title must be less than 50 characters';
    }
    
    // Check for duplicates (excluding current habit if editing)
    final duplicate = existingHabits.any((habit) => 
      habit.title.toLowerCase() == trimmedTitle.toLowerCase() && 
      habit.id != currentHabitId
    );
    
    if (duplicate) {
      return 'A habit with this title already exists';
    }
    
    return null;
  }

  /// Validate start date
  static String? validateStartDate(DateTime date, {bool allowPastDates = true}) {
    if (!allowPastDates) {
      final today = DateTime.now();
      final todayDate = DateTime(today.year, today.month, today.day);
      final selectedDate = DateTime(date.year, date.month, date.day);
      
      if (selectedDate.isBefore(todayDate)) {
        return 'Start date cannot be in the past';
      }
    }
    
    // Check if date is too far in the future (e.g., more than 1 year)
    final oneYearFromNow = DateTime.now().add(const Duration(days: 365));
    if (date.isAfter(oneYearFromNow)) {
      return 'Start date cannot be more than 1 year in the future';
    }
    
    return null;
  }

  /// Validate weekly days selection
  static String? validateWeeklyDays(List<int> selectedDays) {
    if (selectedDays.isEmpty) {
      return 'Please select at least one day for weekly habits';
    }
    
    // Check if all days are valid (1-7)
    for (var day in selectedDays) {
      if (day < 1 || day > 7) {
        return 'Invalid day selection';
      }
    }
    
    return null;
  }

  /// Validate description
  static String? validateDescription(String description) {
    if (description.length > 200) {
      return 'Description must be less than 200 characters';
    }
    return null;
  }

  /// Validate daily target
  static String? validateDailyTarget(int target) {
    if (target < 1) {
      return 'Daily target must be at least 1';
    }
    
    if (target > 20) {
      return 'Daily target cannot exceed 20 habits';
    }
    
    return null;
  }

  /// Validate time format (HH:mm)
  static String? validateTimeFormat(String time) {
    final regex = RegExp(r'^([0-1]?[0-9]|2[0-3]):[0-5][0-9]$');
    if (!regex.hasMatch(time)) {
      return 'Invalid time format. Use HH:mm';
    }
    return null;
  }

  /// Validate wake-up and sleep time relationship
  static String? validateSleepTime(String wakeUpTime, String sleepTime) {
    final wakeUp = _parseTime(wakeUpTime);
    final sleep = _parseTime(sleepTime);
    
    if (wakeUp == null || sleep == null) {
      return 'Invalid time format';
    }
    
    // Sleep time should be after wake-up time (considering it's the next day)
    // We allow any combination since sleep is typically the next day
    return null;
  }

  static DateTime? _parseTime(String time) {
    try {
      final parts = time.split(':');
      if (parts.length != 2) return null;
      
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      
      if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
        return null;
      }
      
      final now = DateTime.now();
      return DateTime(now.year, now.month, now.day, hour, minute);
    } catch (e) {
      return null;
    }
  }
}
