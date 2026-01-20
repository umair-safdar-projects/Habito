import 'package:get/get.dart';
import '../../habit/controller/habit_controller.dart';
import '../../habit/controller/completion_controller.dart';
import '../../onboarding/controller/onboarding_controller.dart';
import '../../report/controller/report_controller.dart';
import '../../settings/controller/theme_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ThemeController>(() => ThemeController());
    Get.lazyPut<HabitController>(() => HabitController());
    Get.lazyPut<ReportController>(() => ReportController());
    Get.lazyPut<CompletionController>(() => CompletionController());
    Get.lazyPut<OnboardingController>(() => OnboardingController());
  }
}
