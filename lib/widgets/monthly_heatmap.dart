import 'package:flutter/material.dart';
import '../utils/date_helpers.dart';

class MonthlyHeatmap extends StatelessWidget {
  final Map<DateTime, int> data;
  final DateTime month;
  final int maxCompletions;

  const MonthlyHeatmap({
    super.key,
    required this.data,
    required this.month,
    this.maxCompletions = 10,
  });

  Color _getColorForValue(int value, BuildContext context) {
    final theme = Theme.of(context);
    final baseColor = theme.colorScheme.secondary;

    if (value == 0) {
      return theme.colorScheme.surface.withOpacity(0.3);
    }

    final intensity = (value / maxCompletions).clamp(0.0, 1.0);
    return Color.lerp(
      baseColor.withOpacity(0.2),
      baseColor,
      intensity,
    )!;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dates = DateHelpers.getDatesInMonth(month);
    final firstDayOfWeek = dates.first.weekday; // 1 = Monday, 7 = Sunday

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            DateHelpers.getMonthName(month.month),
            style: theme.textTheme.titleLarge,
          ),
        ),

        Table(
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            // Header Row
            TableRow(
              children: ['M', 'T', 'W', 'T', 'F', 'S', 'S'].map((day) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Center(
                    child: Text(
                      day,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.textTheme.bodySmall?.color?.withOpacity(
                            0.6),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            // Date Rows
            ..._buildMonthRows(dates, firstDayOfWeek, theme, context),
          ],
        ),
      ],
    );
  }

  List<TableRow> _buildMonthRows(List<DateTime> dates, int firstWeekday,
      ThemeData theme, BuildContext context) {
    final rows = <TableRow>[];
    var currentWeek = <Widget>[];

    // Pad start
    for (int i = 0; i < firstWeekday - 1; i++) {
      currentWeek.add(const SizedBox(height: 36));
    }

    // Add days
    for (var date in dates) {
      final value = data[date] ?? 0;
      final isToday = DateHelpers.isToday(date);

      currentWeek.add(
        Center(
          child: Container(
            margin: const EdgeInsets.all(2),
            // Spacing
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: _getColorForValue(value, context),
              borderRadius: BorderRadius.circular(6),
              border: isToday
                  ? Border.all(color: theme.colorScheme.primary, width: 2)
                  : null,
            ),
            child: Center(
              child: Text(
                '${date.day}',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                  color: value > 0
                      ? Colors.white
                      : theme.textTheme.bodySmall?.color?.withOpacity(0.6),
                ),
              ),
            ),
          ),
        ),
      );

      if (currentWeek.length == 7) {
        rows.add(TableRow(children: List.from(currentWeek)));
        currentWeek.clear();
      }
    }

    // Pad end
    if (currentWeek.isNotEmpty) {
      while (currentWeek.length < 7) {
        currentWeek.add(const SizedBox(height: 36));
      }
      rows.add(TableRow(children: List.from(currentWeek)));
    }

    return rows;
  }
}