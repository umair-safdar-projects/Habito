import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/onboarding_controller.dart';
import '../../../widgets/glassmorphic_container.dart';
import '../../../utils/theme_data.dart';

class InitialHabitsStep extends GetView<OnboardingController> {
  const InitialHabitsStep({super.key});

  IconData _getIconForCategory(String category) {
    switch (category) {
      case 'health':
        return Icons.favorite_rounded;
      case 'work':
        return Icons.work_rounded;
      case 'mindset':
        return Icons.psychology_rounded;
      default:
        return Icons.check_circle_rounded;
    }
  }

  Color _getColorForCategory(String category) {
    return AppTheme.getCategoryColor(category);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 40),
          
          // Title
          Text(
            'Choose your first habits',
            style: theme.textTheme.displaySmall,
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 12),
          
          // Subtitle
          Text(
            'Select habits you want to start tracking. You can add more later!',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.textTheme.bodyLarge?.color?.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 40),
          
          // Habit suggestions
          ...controller.habitSuggestions.map((habit) {
            final title = habit['title'] as String;
            final category = habit['category'] as String;
            
            return Obx(() {
              final isSelected = controller.selectedHabits.contains(title);
              
              return GestureDetector(
                onTap: () => controller.toggleHabitSelection(title),
                child: GlassmorphicContainer(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  backgroundColor: isSelected
                      ? _getColorForCategory(category).withOpacity(0.2)
                      : null,
                  borderColor: isSelected
                      ? _getColorForCategory(category)
                      : null,
                  child: Row(
                    children: [
                      // Icon
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _getColorForCategory(category).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          _getIconForCategory(category),
                          color: _getColorForCategory(category),
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      
                      // Title
                      Expanded(
                        child: Text(
                          title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      
                      // Checkbox
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? _getColorForCategory(category)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: _getColorForCategory(category),
                            width: 2,
                          ),
                        ),
                        child: isSelected
                            ? const Icon(
                                Icons.check,
                                size: 16,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    ],
                  ),
                ),
              );
            });
          }).toList(),
          
          const SizedBox(height: 20),
          
          // Selected count
          Obx(() {
            final count = controller.selectedHabits.length;
            return Center(
              child: Text(
                count > 0
                    ? '$count habit${count > 1 ? 's' : ''} selected'
                    : 'No habits selected (you can skip this)',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.textTheme.bodyMedium?.color?.withOpacity(0.6),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
