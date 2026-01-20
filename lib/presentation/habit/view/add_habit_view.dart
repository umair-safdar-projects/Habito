import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/habit_controller.dart';
import '../model/habit_model.dart';
import '../../../widgets/glassmorphic_container.dart';
import '../../../widgets/weekly_day_picker.dart';
import '../../../utils/theme_data.dart';

class AddHabitView extends StatefulWidget {
  const AddHabitView({super.key});

  @override
  State<AddHabitView> createState() => _AddHabitViewState();
}

class _AddHabitViewState extends State<AddHabitView> {
  final _formKey = GlobalKey<FormState>();
  final _habitController = Get.find<HabitController>(); // Use existing controller
  
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  CategoryTag _selectedCategory = CategoryTag.health;
  HabitFrequency _selectedFrequency = HabitFrequency.daily;
  List<int> _selectedDays = [1, 2, 3, 4, 5]; // Mon-Fri default
  DateTime _startDate = DateTime.now();

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedFrequency == HabitFrequency.weekly && _selectedDays.isEmpty) {
        Get.snackbar(
          'Error',
          'Please select at least one day for weekly frequency',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.7),
          colorText: Colors.white,
        );
        return;
      }

      final newHabit = Habit(
        id: DateTime.now().millisecondsSinceEpoch.toString(), // Simple ID gen
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        startDate: _startDate,
        frequency: _selectedFrequency,
        selectedDays: _selectedFrequency == HabitFrequency.weekly ? _selectedDays : [],
        categoryTag: _selectedCategory,
      );

      final success = await _habitController.addHabit(newHabit);
      if (success) {
        Get.back();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('New Habit'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Get.back(),
        ),
      ),
      body: Stack(
        children: [
          // Background Gradient (Same as Home)
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: theme.brightness == Brightness.dark
                    ? [
                        AppTheme.deepIndigoDark,
                        const Color(0xFF232C3F),
                      ]
                    : [
                        const Color(0xFFF0F4F8),
                        AppTheme.softMintLight,
                      ],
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
                              hintText: 'Habit Title',
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                              filled: false,
                            ),
                            validator: (value) => value == null || value.trim().isEmpty 
                                ? 'Please enter a title' : null,
                          ),
                          const Divider(),
                          TextFormField(
                            controller: _descriptionController,
                            style: theme.textTheme.bodyMedium,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              hintText: 'Description (optional)',
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                              filled: false,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Category Selection
                    Text('Category', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 12),
                    Row(
                      children: CategoryTag.values.map((category) {
                        final isSelected = _selectedCategory == category;
                        return Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedCategory = category),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: isSelected 
                                    ? AppTheme.getCategoryColor(category.toString().split('.').last)
                                    : theme.cardTheme.color,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isSelected 
                                      ? Colors.transparent 
                                      : theme.colorScheme.onSurface.withOpacity(0.1),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    _getCategoryIcon(category),
                                    size: 18,
                                    color: isSelected ? Colors.white : theme.colorScheme.onSurface.withOpacity(0.7),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    category.toString().split('.').last.capitalizeFirst!,
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: isSelected ? Colors.white : theme.colorScheme.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Frequency Section
                    Text('Frequency', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 12),
                    GlassmorphicContainer(
                      padding: const EdgeInsets.all(4),
                      child: Row(
                        children: HabitFrequency.values.map((freq) {
                          final isSelected = _selectedFrequency == freq;
                          return Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedFrequency = freq),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: isSelected ? theme.colorScheme.secondary : Colors.transparent,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  freq.toString().split('.').last.capitalizeFirst!,
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: isSelected ? theme.colorScheme.onSecondary : theme.colorScheme.onSurface,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    
                    // Weekly Day Picker (Conditional)
                    if (_selectedFrequency == HabitFrequency.weekly) ...[
                      const SizedBox(height: 20),
                      Text('Select Days', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 12),
                      WeeklyDayPicker(
                        selectedDays: _selectedDays,
                        onDaysChanged: (days) => setState(() => _selectedDays = days),
                      ),
                    ],

                    const SizedBox(height: 40),

                    // Create Button
                    ElevatedButton(
                      onPressed: _submitForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        elevation: 4,
                      ),
                      child: Text(
                        'Create Habit',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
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
}
