import 'package:flutter/material.dart';
import '../utils/date_helpers.dart';

class WeeklyDayPicker extends StatefulWidget {
  final List<int> selectedDays;
  final Function(List<int>) onDaysChanged;

  const WeeklyDayPicker({
    super.key,
    required this.selectedDays,
    required this.onDaysChanged,
  });

  @override
  State<WeeklyDayPicker> createState() => _WeeklyDayPickerState();
}

class _WeeklyDayPickerState extends State<WeeklyDayPicker> {
  late List<int> _selectedDays;

  @override
  void initState() {
    super.initState();
    _selectedDays = List.from(widget.selectedDays);
  }

  void _toggleDay(int day) {
    setState(() {
      if (_selectedDays.contains(day)) {
        _selectedDays.remove(day);
      } else {
        _selectedDays.add(day);
      }
      widget.onDaysChanged(_selectedDays);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(7, (index) {
        final dayNumber = index + 1;
        final isSelected = _selectedDays.contains(dayNumber);
        final dayName = DateHelpers.getShortDayName(dayNumber);

        return GestureDetector(
          onTap: () => _toggleDay(dayNumber),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isSelected
                  ? theme.colorScheme.secondary
                  : theme.colorScheme.surface.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? theme.colorScheme.secondary
                    : theme.colorScheme.onSurface.withOpacity(0.2),
                width: 2,
              ),
            ),
            child: Center(
              child: Text(
                dayName.substring(0, 1),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: isSelected
                      ? theme.colorScheme.onSecondary
                      : theme.colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
