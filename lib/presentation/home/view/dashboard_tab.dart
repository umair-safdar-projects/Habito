import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../habit/controller/habit_controller.dart';
import '../../../widgets/progress_ring.dart';
import '../../../widgets/habit_card.dart';
import '../../../widgets/category_filter_chip.dart';
import '../../habit/model/habit_model.dart';
import '../../../routes/app_routes.dart';
import '../../../utils/date_helpers.dart';

class DashboardTab extends GetView<HabitController> {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Header Widget
    final headerWidget = Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Date Header
          Text(
            DateHelpers.formatDateWithDay(DateTime.now()),
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.textTheme.titleMedium?.color?.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 20),
          
          // Progress Ring
          Obx(() {
            final total = controller.todayCompletionCount;
            // Count habits scheduled for today
            final scheduledHabitsCount = controller.habits.where((h) {
               // Simple check for now - in production would check exact schedule
               return true; 
            }).length;

            return ProgressRing(
              completed: total,
              total: scheduledHabitsCount > 0 ? scheduledHabitsCount : 1, // Avoid division by zero
              size: 180,
              strokeWidth: 16,
              progressColor: theme.colorScheme.secondary,
            );
          }),
          
          const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: CategoryTag.values.map((category) {
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Obx(() => CategoryFilterChip(
                    category: category,
                    isSelected: controller.selectedCategories.contains(category),
                    onTap: () => controller.toggleCategoryFilter(category),
                  )),
                );
              }).toList(),
            ),
          const SizedBox(height: 20),
        ],
      ),
    );

    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      final habits = controller.filteredHabits;

      if (habits.isEmpty) {
        // Show header + empty state
        return ListView(
          children: [
            headerWidget,
            SizedBox(
              height: 300,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.eco_outlined,
                      size: 64,
                      color: theme.colorScheme.onSurface.withOpacity(0.2),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No habits found',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.5),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Create a new habit to get started!',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.4),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }

      // Reorderable List
      // Note: We're sacrificing the initial stagger animation for Reorder capability unless we wrap carefully
      // But ReorderableListView handles animations for reordering which is key.
      return ReorderableListView.builder(
        padding: const EdgeInsets.only(bottom: 100), // Space for FAB
        header: headerWidget,
        itemCount: habits.length,
        onReorder: (oldIndex, newIndex) {
          controller.reorderHabits(oldIndex, newIndex);
        },
        proxyDecorator: (child, index, animation) {
          return AnimatedBuilder(
            animation: animation,
            builder: (BuildContext context, Widget? child) {
              return Material(
                elevation: 8,
                color: Colors.transparent,
                shadowColor: Colors.black.withOpacity(0.2),
                child: child,
              );
            },
            child: child,
          );
        },
        itemBuilder: (context, index) {
          final habit = habits[index];
          // Key is crucial for ReorderableListView
          return Container(
            key: ValueKey(habit.id),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: HabitCard(
              habit: habit,
              onTap: () => Get.toNamed(
                  AppRoutes.habitDetail, 
                  arguments: habit.id
              ),
            ),
          );
        },
      );
    });
  }
}
