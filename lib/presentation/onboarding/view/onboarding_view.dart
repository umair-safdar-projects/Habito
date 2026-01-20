import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';
import '../controller/onboarding_controller.dart';
import '../../../widgets/glassmorphic_container.dart';
import 'wake_up_step.dart';
import 'sleep_step.dart';
import 'target_step.dart';
import 'initial_habits_step.dart';

class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // 1. Progress Indicator (Top)
            Padding(
              padding: EdgeInsets.all(3.h),
              child: Obx(() => Row(
                children: List.generate(4, (index) {
                  final isActive = index == controller.currentStep.value;
                  final isCompleted = index < controller.currentStep.value;

                  return Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      height: 0.6.h,
                      margin: EdgeInsets.only(right: index < 3 ? 2.w : 0),
                      decoration: BoxDecoration(
                        color: isCompleted || isActive
                            ? theme.colorScheme.secondary
                            : theme.colorScheme.surface.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(1.h),
                      ),
                    ),
                  );
                }),
              )),
            ),

            // 2. Main Content (PageView)
            Expanded(
              child: PageView(
                physics: const NeverScrollableScrollPhysics(), // Prevent manual swiping
                controller: controller.pageController, // Linked to controller logic
                onPageChanged: (index) {
                  controller.currentStep.value = index;
                },
                children: const [
                  WakeUpStep(),
                  SleepStep(),
                  TargetStep(),
                  InitialHabitsStep(),
                ],
              ),
            ),

            // 3. Bottom Navigation Buttons
            Padding(
              padding: EdgeInsets.all(3.h),
              child: Obx(() {
                final isLastStep = controller.currentStep.value == 3;

                return Row(
                  children: [
                    // Skip button
                    if (!isLastStep)
                      TextButton(
                        onPressed: controller.skipOnboarding,
                        child: Text(
                          'Skip',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: theme.colorScheme.onSurface.withOpacity(0.6),
                            fontSize: 12.sp,
                          ),
                        ),
                      ),

                    const Spacer(),

                    // Back button (Only shows after step 1)
                    if (controller.currentStep.value > 0)
                      Padding(
                        padding: EdgeInsets.only(right: 3.w),
                        child: IconButton(
                          onPressed: controller.previousStep,
                          icon: Icon(
                            Icons.arrow_back_rounded,
                            color: theme.colorScheme.onSurface,
                            size: 20.sp,
                          ),
                          style: IconButton.styleFrom(
                            backgroundColor: theme.colorScheme.surface.withOpacity(0.2),
                            padding: EdgeInsets.all(1.5.h),
                          ),
                        ),
                      ),

                    // Next/Finish button
                    GestureDetector(
                      onTap: () {
                        if (isLastStep) {
                          controller.completeOnboarding();
                        } else if (controller.validateCurrentStep()) {
                          controller.nextStep();
                        } else {
                          // Optional: Add a Get.snackbar to tell user why validation failed
                          Get.snackbar(
                            "Selection Required",
                            "Please complete the current step to proceed.",
                            snackPosition: SnackPosition.BOTTOM,
                          );
                        }
                      },
                      child: GlassmorphicContainer(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 2.h,
                        ),
                        backgroundColor: theme.colorScheme.secondary,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              isLastStep ? 'Get Started' : 'Next',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: theme.colorScheme.onSecondary,
                                fontWeight: FontWeight.bold,
                                fontSize: 12.sp,
                              ),
                            ),
                            SizedBox(width: 2.w),
                            Icon(
                              isLastStep
                                  ? Icons.check_rounded
                                  : Icons.arrow_forward_rounded,
                              color: theme.colorScheme.onSecondary,
                              size: 16.sp,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}