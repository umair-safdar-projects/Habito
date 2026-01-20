import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/onboarding_controller.dart';
import '../../../widgets/glassmorphic_container.dart';

class WakeUpStep extends GetView<OnboardingController> {
  const WakeUpStep({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 40),
          
          // Icon
          Center(
            child: GlassmorphicContainer(
              padding: const EdgeInsets.all(24),
              borderRadius: 30,
              child: Icon(
                Icons.wb_sunny_rounded,
                size: 80,
                color: theme.colorScheme.secondary,
              ),
            ),
          ),
          
          const SizedBox(height: 40),
          
          // Title
          Text(
            'What time do you wake up?',
            style: theme.textTheme.displaySmall,
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 12),
          
          // Subtitle
          Text(
            'Help us understand your daily routine to provide better habit suggestions.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.textTheme.bodyLarge?.color?.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 60),
          
          // Time picker
          Center(
            child: GlassmorphicContainer(
              padding: const EdgeInsets.all(24),
              child: Obx(() {
                final timeParts = controller.wakeUpTime.value.split(':');
                final hour = int.parse(timeParts[0]);
                final minute = int.parse(timeParts[1]);
                
                return Column(
                  children: [
                    Text(
                      controller.wakeUpTime.value,
                      style: theme.textTheme.displayLarge?.copyWith(
                        fontSize: 56,
                        color: theme.colorScheme.secondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay(hour: hour, minute: minute),
                        );
                        
                        if (time != null) {
                          final formattedTime = '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
                          controller.wakeUpTime.value = formattedTime;
                        }
                      },
                      icon: const Icon(Icons.access_time_rounded),
                      label: const Text('Change Time'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.secondary,
                        foregroundColor: theme.colorScheme.onSecondary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
