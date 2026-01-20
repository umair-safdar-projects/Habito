import 'package:get/get.dart';
import '../presentation/onboarding/view/onboarding_view.dart';
import '../presentation/home/view/home_view.dart';
import '../presentation/habit/view/habit_detail_view.dart';
import '../presentation/habit/view/add_habit_view.dart';
import '../presentation/habit/view/edit_habit_view.dart';
import '../presentation/onboarding/binding/onboarding_binding.dart';
import '../presentation/home/binding/home_binding.dart';
import '../presentation/splash/view/splash_view.dart';
import '../presentation/splash/binding/splash_binding.dart';

class AppRoutes {
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const home = '/home';
  static const addHabit = '/add-habit';
  static const editHabit = '/edit-habit';
  static const habitDetail = '/habit-detail';

  static final pages = [
    GetPage(
      name: splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: onboarding,
      page: () => const OnboardingView(),
      binding: OnboardingBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: home,
      page: () => const HomeView(),
      binding: HomeBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: addHabit,
      page: () => const AddHabitView(),
      transition: Transition.downToUp,
    ),
    GetPage(
      name: editHabit,
      page: () => const EditHabitView(),
      transition: Transition.downToUp,
    ),
    GetPage(
      name: habitDetail,
      page: () => const HabitDetailView(),
      transition: Transition.rightToLeft,
    ),
  ];
}
