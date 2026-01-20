import 'package:flutter/material.dart';
import '../presentation/habit/model/habit_model.dart';
import '../utils/theme_data.dart';

class CategoryFilterChip extends StatelessWidget {
  final CategoryTag category;
  final bool isSelected;
  final VoidCallback onTap;

  const CategoryFilterChip({
    super.key,
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  String get _categoryName {
    switch (category) {
      case CategoryTag.health:
        return 'Health';
      case CategoryTag.work:
        return 'Work';
      case CategoryTag.mindset:
        return 'Mindset';
    }
  }

  IconData get _categoryIcon {
    switch (category) {
      case CategoryTag.health:
        return Icons.favorite_rounded;
      case CategoryTag.work:
        return Icons.work_rounded;
      case CategoryTag.mindset:
        return Icons.psychology_rounded;
    }
  }

  Color get _categoryColor {
    return AppTheme.getCategoryColor(category.toString().split('.').last);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? _categoryColor.withOpacity(0.2)
              : theme.colorScheme.surface.withOpacity(0.3),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? _categoryColor : theme.colorScheme.onSurface.withOpacity(0.2),
            width: 2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _categoryIcon,
              size: 18,
              color: isSelected ? _categoryColor : theme.colorScheme.onSurface.withOpacity(0.6),
            ),
            const SizedBox(width: 6),
            Text(
              _categoryName,
              style: theme.textTheme.labelLarge?.copyWith(
                color: isSelected ? _categoryColor : theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
