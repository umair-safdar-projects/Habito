import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../presentation/habit/model/habit_model.dart';
import '../presentation/habit/controller/completion_controller.dart';
import '../utils/theme_data.dart';
import 'glassmorphic_container.dart';

class HabitCard extends StatelessWidget {
  final Habit habit;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const HabitCard({
    super.key,
    required this.habit,
    required this.onTap,
    this.onEdit,
    this.onDelete,
  });

  // Helper getters remain the same
  String get _frequencyText {
    switch (habit.frequency) {
      case HabitFrequency.daily: return 'Daily';
      case HabitFrequency.weekly: return 'Weekly';
      case HabitFrequency.monthly: return 'Monthly';
    }
  }

  IconData get _categoryIcon {
    switch (habit.categoryTag) {
      case CategoryTag.health: return Icons.favorite_rounded;
      case CategoryTag.work: return Icons.work_rounded;
      case CategoryTag.mindset: return Icons.psychology_rounded;
    }
  }

  Color get _categoryColor => AppTheme.getCategoryColor(habit.categoryTag.toString().split('.').last);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final completionController = Get.find<CompletionController>();

    // Wrap the entire return in Obx so it listens to changes in habitController.completions
    return Obx(() {
      // Moving this inside Obx ensures the UI rebuilds when the completions list changes
      final isCompleted = completionController.isHabitCompleted(habit.id, DateTime.now());

      return GestureDetector(
        onTap: onTap,
        child: GlassmorphicContainer(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Completion checkbox
              GestureDetector(
                onTap: () => completionController.toggleHabitCompletion(habit.id),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: isCompleted ? _categoryColor : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isCompleted ? _categoryColor : _categoryColor.withOpacity(0.5),
                      width: 2,
                    ),
                  ),
                  child: isCompleted
                      ? const Icon(Icons.check, size: 18, color: Colors.white)
                      : null,
                ),
              ),
              const SizedBox(width: 12),

              // Habit info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(_categoryIcon, size: 16, color: _categoryColor),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            habit.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              // Visual feedback for completion
                              color: isCompleted ? theme.textTheme.bodyMedium?.color?.withOpacity(0.5) : null,
                              decoration: isCompleted ? TextDecoration.lineThrough : null,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          _frequencyText,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.textTheme.bodySmall?.color?.withOpacity(0.6),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Icon(Icons.local_fire_department_rounded, size: 14, color: AppTheme.accentOrange),
                        const SizedBox(width: 4),
                        Text(
                          '${habit.currentStreak} day streak',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppTheme.accentOrange,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Icon(
                Icons.drag_handle_rounded,
                color: theme.colorScheme.onSurface.withOpacity(0.3),
              ),
            ],
          ),
        ),
      );
    });
  }
}