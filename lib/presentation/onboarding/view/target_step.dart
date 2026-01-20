import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/onboarding_controller.dart';
import '../../../widgets/glassmorphic_container.dart';
import '../../../widgets/progress_ring.dart';

class TargetStep extends GetView<OnboardingController> {
  const TargetStep({super.key});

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
            'Set your daily target',
            style: theme.textTheme.displaySmall,
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 12),
          
          // Subtitle
          Text(
            'How many habits do you want to complete each day?',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.textTheme.bodyLarge?.color?.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 60),
          
          // Progress ring preview
          Center(
            child: Obx(() => ProgressRing(
              completed: 0,
              total: controller.dailyTarget.value,
              size: 160,
              showPercentage: false,
            )),
          ),
          
          const SizedBox(height: 60),
          
          // Target selector
          Center(
            child: GlassmorphicContainer(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Text(
                    'Daily Target',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.textTheme.titleMedium?.color?.withOpacity(0.7),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: () {
                          if (controller.dailyTarget.value > 1) {
                            controller.dailyTarget.value--;
                          }
                        },
                        icon: const Icon(Icons.remove_circle_outline_rounded),
                        iconSize: 40,
                        color: theme.colorScheme.secondary,
                      ),
                      const SizedBox(width: 24),
                      Obx(() => Text(
                        '${controller.dailyTarget.value}',
                        style: theme.textTheme.displayLarge?.copyWith(
                          fontSize: 64,
                          color: theme.colorScheme.secondary,
                        ),
                      )),
                      const SizedBox(width: 24),
                      IconButton(
                        onPressed: () {
                          if (controller.dailyTarget.value < 20) {
                            controller.dailyTarget.value++;
                          }
                        },
                        icon: const Icon(Icons.add_circle_outline_rounded),
                        iconSize: 40,
                        color: theme.colorScheme.secondary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'habits per day',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.textTheme.bodyMedium?.color?.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
