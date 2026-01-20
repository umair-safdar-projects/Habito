import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/theme_controller.dart';
import '../../onboarding/controller/onboarding_controller.dart';
import '../../../widgets/glassmorphic_container.dart';
import '../../../utils/theme_data.dart';


class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key});

  Future<void> _selectTime(BuildContext context, RxString timeObs, OnboardingController controller) async {
    final timeParts = timeObs.value.split(':');
    final initialTime = TimeOfDay(
      hour: int.parse(timeParts[0]),
      minute: int.parse(timeParts[1]),
    );

    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: AppTheme.deepIndigo,
              onPrimary: Colors.white,
              onSurface: Theme.of(context).brightness == Brightness.dark 
                  ? Colors.white 
                  : AppTheme.deepIndigo,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      final formattedTime =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      timeObs.value = formattedTime;

      // Persistence: Save to disk immediately after change
      controller.saveSettingsToDisk();
    }
  }

  void _showTargetDialog(BuildContext context, OnboardingController controller) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Daily Habit Goal"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("How many habits do you aim to complete daily?"),
            const SizedBox(height: 20),
            Obx(() => Column(
              children: [
                Text(
                  "${controller.dailyTarget.value}",
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: Theme.of(context).colorScheme.secondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Slider(
                  value: controller.dailyTarget.value.toDouble(),
                  min: 1,
                  max: 15,
                  divisions: 14,
                  activeColor: Theme.of(context).colorScheme.secondary,
                  onChanged: (val) {
                    controller.dailyTarget.value = val.toInt();
                  },
                ),
              ],
            )),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              // Persistence: Save to disk when closing dialog
              controller.saveSettingsToDisk();
              Navigator.pop(context);
            },
            child: const Text("Done"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeController = Get.find<ThemeController>();
    final settingsController = Get.find<OnboardingController>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Settings',
            style: theme.textTheme.displaySmall?.copyWith(fontSize: 28),
          ),
          const SizedBox(height: 24),

          _buildSectionHeader(context, 'Appearance'),
          GlassmorphicContainer(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                Obx(() => SwitchListTile(
                  title: const Text('Dark Mode'),
                  subtitle: Text(themeController.isDarkMode ? "Eyes protected" : "Standard view"),
                  secondary: Icon(
                    themeController.isDarkMode
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded,
                    color: theme.colorScheme.secondary,
                  ),
                  value: themeController.isDarkMode,
                  onChanged: (val) => themeController.toggleTheme(),
                  activeColor: theme.colorScheme.secondary,
                )),
              ],
            ),
          ),

          const SizedBox(height: 24),

          _buildSectionHeader(context, 'General Routine'),
          GlassmorphicContainer(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                Obx(() => ListTile(
                  title: const Text('Wake-up Time'),
                  subtitle: Text(settingsController.wakeUpTime.value),
                  leading: const Icon(Icons.wb_sunny_outlined),
                  trailing: const Icon(Icons.edit_calendar_outlined, size: 18),
                  onTap: () => _selectTime(context, settingsController.wakeUpTime, settingsController),
                )),
                const Divider(height: 1, indent: 50),
                Obx(() => ListTile(
                  title: const Text('Sleep Time'),
                  subtitle: Text(settingsController.sleepTime.value),
                  leading: const Icon(Icons.nightlight_round_outlined),
                  trailing: const Icon(Icons.edit_calendar_outlined, size: 18),
                  onTap: () => _selectTime(context, settingsController.sleepTime, settingsController),
                )),
                const Divider(height: 1, indent: 50),
                Obx(() => ListTile(
                  title: const Text('Daily Goal'),
                  subtitle: Text('${settingsController.dailyTarget.value} habits per day'),
                  leading: const Icon(Icons.track_changes_rounded),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                  onTap: () => _showTargetDialog(context, settingsController),
                )),
              ],
            ),
          ),

          const SizedBox(height: 24),

          _buildSectionHeader(context, 'App Info'),
          GlassmorphicContainer(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                ListTile(
                  title: const Text('Version'),
                  leading: const Icon(Icons.info_outline_rounded),
                  trailing: Text(
                    '1.0.0',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.textTheme.bodyMedium?.color?.withOpacity(0.5),
                    ),
                  ),
                ),
                const Divider(height: 1, indent: 50),
                ListTile(
                  title: const Text('Privacy Policy'),
                  leading: const Icon(Icons.security_rounded),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 16),
                  onTap: () {
                    Get.snackbar("Info", "Privacy Policy coming soon!");
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 12, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: Theme.of(context).colorScheme.primary.withOpacity(0.7),
          letterSpacing: 1.2,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}