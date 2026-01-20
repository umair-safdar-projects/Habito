import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/habit_controller.dart';
import '../controller/completion_controller.dart';
import '../model/habit_model.dart';
import '../model/completion_entry_model.dart';
import '../../../widgets/glassmorphic_container.dart';
import '../../../utils/theme_data.dart';
import '../../../utils/date_helpers.dart';
import '../../../routes/app_routes.dart';

class HabitDetailView extends GetView<HabitController> {
  const HabitDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final String habitId = Get.arguments as String;
    final theme = Theme.of(context);
    final completionController = Get.find<CompletionController>();
    
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Habit Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_rounded),
            onPressed: () => Get.toNamed(AppRoutes.editHabit, arguments: habitId),
          ),
        ],
      ),
      body: Stack(
        children: [
           // Background
           Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: theme.brightness == Brightness.dark
                    ? [AppTheme.deepIndigoDark, const Color(0xFF232C3F)]
                    : [const Color(0xFFF0F4F8), AppTheme.softMintLight],
              ),
            ),
          ),
          
          SafeArea(
            child: Obx(() {
              // Reactive update when habit changes (e.g. after edit)
              final habit = controller.getHabitById(habitId);
              if (habit == null) return const Center(child: Text('Habit not found'));
              
              final completions = completionController.getHabitCompletions(habitId);
              final categoryColor = AppTheme.getCategoryColor(habit.categoryTag.toString().split('.').last);

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header Card
                    GlassmorphicContainer(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Icon(
                            _getCategoryIcon(habit.categoryTag),
                            size: 48,
                            color: categoryColor,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            habit.title,
                            style: theme.textTheme.displaySmall,
                            textAlign: TextAlign.center,
                          ),
                          if (habit.description.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              habit.description,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurface.withOpacity(0.6),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildStat(context, '${habit.currentStreak}', 'Current Streak'),
                              _buildStat(context, '${habit.longestStreak}', 'Best Streak'),
                              _buildStat(context, '${completions.length}', 'Total Done'),
                            ],
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // History / Heatmap placeholder
                    Text('Completion History', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 12),
                    GlassmorphicContainer(
                      height: 200,
                      padding: const EdgeInsets.all(16),
                      child: _buildCompletionList(context, completions, habitId),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(CategoryTag category) {
    switch (category) {
      case CategoryTag.health: return Icons.favorite_rounded;
      case CategoryTag.work: return Icons.work_rounded;
      case CategoryTag.mindset: return Icons.psychology_rounded;
    }
  }

  Widget _buildStat(BuildContext context, String value, String label) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
      ],
    );
  }

  Widget _buildCompletionList(BuildContext context, List<CompletionEntry> completions, String habitId) {
    if (completions.isEmpty) {
      return Center(
        child: Text(
          'No completions yet',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: completions.length,
      itemBuilder: (context, index) {
        final entry = completions[index];
        return ListTile(
          leading: const Icon(Icons.check_circle, color: Colors.green),
          title: Text(DateHelpers.formatDateWithDay(entry.completionDate)),
          subtitle: entry.notes.isNotEmpty ? Text(entry.notes) : null,
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.grey),
            onPressed: () {
               Get.find<CompletionController>().toggleHabitCompletionForDate(habitId, entry.completionDate);
            },
          ),
        );
      },
    );
  }
}
