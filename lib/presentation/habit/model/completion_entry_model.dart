class CompletionEntry {
  final String habitId;
  final DateTime completionDate;
  final String notes;
  final DateTime timestamp;

  CompletionEntry({
    required this.habitId,
    required this.completionDate,
    this.notes = '',
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  // JSON Serialization
  Map<String, dynamic> toJson() {
    return {
      'habitId': habitId,
      'completionDate': completionDate.toIso8601String(),
      'notes': notes,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory CompletionEntry.fromJson(Map<String, dynamic> json) {
    return CompletionEntry(
      habitId: json['habitId'],
      completionDate: DateTime.parse(json['completionDate']),
      notes: json['notes'] ?? '',
      timestamp: DateTime.parse(json['timestamp']),
    );
  }

  // Helper methods for date comparisons
  bool isSameDay(DateTime other) {
    return completionDate.year == other.year &&
        completionDate.month == other.month &&
        completionDate.day == other.day;
  }

  // Create a copy with updated fields
  CompletionEntry copyWith({
    String? habitId,
    DateTime? completionDate,
    String? notes,
    DateTime? timestamp,
  }) {
    return CompletionEntry(
      habitId: habitId ?? this.habitId,
      completionDate: completionDate ?? this.completionDate,
      notes: notes ?? this.notes,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
