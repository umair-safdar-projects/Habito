import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/habit_controller.dart';
import '../controller/completion_controller.dart';
import '../model/habit_model.dart';
import '../../../widgets/glassmorphic_container.dart';
import '../../../widgets/weekly_day_picker.dart';
import '../../../utils/theme_data.dart';
import '../../../utils/date_helpers.dart';
import 'package:collection/collection.dart';
import '../../../widgets/category_filter_chip.dart';


class EditHabitView extends StatefulWidget {
  const EditHabitView({super.key});

  @override
  State<EditHabitView> createState() => _EditHabitViewState();
}

class _EditHabitViewState extends State<EditHabitView> {
  final _formKey = GlobalKey<FormState>();
  final _habitController = Get.find<HabitController>();
  final _completionController = Get.find<CompletionController>();
  
  late Habit _habit;
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  
  late CategoryTag _selectedCategory;
  late HabitFrequency _selectedFrequency;
  late List<int> _selectedDays;
  late DateTime _startDate;
  
  @override
  void initState() {
    super.initState();
    // Get habit from arguments/ID
    final String habitId = Get.arguments as String;
    _habit = _habitController.getHabitById(habitId)!;
    
    _titleController = TextEditingController(text: _habit.title);
    _descriptionController = TextEditingController(text: _habit.description);
    _selectedCategory = _habit.categoryTag;
    _selectedFrequency = _habit.frequency;
    _selectedDays = List.from(_habit.selectedDays);
    _startDate = _habit.startDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedFrequency == HabitFrequency.weekly && _selectedDays.isEmpty) {
        Get.snackbar('Error', 'Please select at least one day for weekly frequency');
        return;
      }

      // Check if critical fields changed that might affect streaks
      final frequencyChanged = _habit.frequency != _selectedFrequency;
      final daysChanged = _habit.frequency == HabitFrequency.weekly && 
          _selectedFrequency == HabitFrequency.weekly &&
          !const ListEquality().equals(_habit.selectedDays, _selectedDays);
      
      if (frequencyChanged || daysChanged) {
        // Show warning dialog
        final confirm = await Get.dialog<bool>(
          AlertDialog(
            title: const Text('Change Schedule?'),
            content: const Text(
              'Changing the frequency or schedule might affect your current streak calculation. Do you want to proceed?'
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(result: false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Get.back(result: true),
                child: const Text('Update'),
              ),
            ],
          ),
        );
        
        if (confirm != true) return;
        
        // Use reschedule logic if needed, or just update
        if (frequencyChanged || daysChanged) {
           await _completionController.rescheduleHabit(
             _habit.id, 
             _selectedFrequency, 
             _selectedDays, 
             _startDate
           );
        }
      }

      final updatedHabit = _habit.copyWith(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        startDate: _startDate,
        frequency: _selectedFrequency,
        selectedDays: _selectedFrequency == HabitFrequency.weekly ? _selectedDays : [],
        categoryTag: _selectedCategory,
      );

      final success = await _habitController.updateHabit(updatedHabit);
      if (success) {
        Get.back();
        Get.snackbar('Success', 'Habit updated');
      }
    }
  }

  void _deleteHabit() async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete Habit?'),
        content: const Text(
          'This will permanently delete this habit and all its history. This action cannot be undone.'
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _habitController.deleteHabit(_habit.id);
      Get.back(); // Close Edit view
      Get.back(); // Close Detail view (assuming we came from there)
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Edit Habit'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
            onPressed: _deleteHabit,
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
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Title Input
                    GlassmorphicContainer(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextFormField(
                            controller: _titleController,
                            style: theme.textTheme.titleLarge,
                            decoration: const InputDecoration(
                              labelText: 'Title',
                              filled: false,
                              contentPadding: EdgeInsets.symmetric(vertical: 12),
                            ),
                            validator: (value) => value == null || value.trim().isEmpty 
                                ? 'Required' : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _descriptionController,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              labelText: 'Description',
                              filled: false,
                              contentPadding: EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Category
                    Text('Category', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: CategoryTag.values.map((category) {
                          final isSelected = _selectedCategory == category;
                          //final color = AppTheme.getCategoryColor(category.toString().split('.').last);
                          
                          return Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: CategoryFilterChip(
                              category: category,
                              isSelected: isSelected,
                              onTap: () => setState(() => _selectedCategory = category),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 24),
                    
                    // Frequency & Start Date
                    Text('Schedule', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 12),
                    GlassmorphicContainer(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          DropdownButtonFormField<HabitFrequency>(
                            value: _selectedFrequency,
                            decoration: const InputDecoration(
                              labelText: 'Frequency',
                              filled: false,
                            ),
                            items: HabitFrequency.values.map((f) {
                              return DropdownMenuItem(
                                value: f,
                                child: Text(f.toString().split('.').last.capitalizeFirst!),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => _selectedFrequency = val);
                            },
                          ),
                          
                          if (_selectedFrequency == HabitFrequency.weekly) ...[
                            const SizedBox(height: 16),
                            WeeklyDayPicker(
                              selectedDays: _selectedDays,
                              onDaysChanged: (days) => setState(() => _selectedDays = days),
                            ),
                          ],
                          
                          const SizedBox(height: 16),
                          
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Start Date'),
                            trailing: Text(DateHelpers.formatDate(_startDate)),
                            onTap: () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate: _startDate,
                                firstDate: DateTime(2020),
                                lastDate: DateTime(2030),
                              );
                              if (date != null) setState(() => _startDate = date);
                            },
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 40),
                    
                    ElevatedButton(
                      onPressed: _submitForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                       ),
                      child: const Text('Save Changes'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
