import 'package:get/get.dart';
import '../../../services/storage_service.dart';
import '../../../routes/app_routes.dart';

class SplashController extends GetxController {
  final _storage = StorageService();

  @override
  void onInit() {
    super.onInit();
    _navigateToNextScreen();
  }

  Future<void> _navigateToNextScreen() async {
    // Wait for the animation to play (e.g., 3 seconds)
    // You can adjust this duration based on the GIF length
    await Future.delayed(const Duration(seconds: 3));

    final settings = await _storage.getSettings();
    
    if (settings.hasCompletedOnboarding) {
      Get.offAllNamed(AppRoutes.home);
    } else {
      Get.offAllNamed(AppRoutes.onboarding);
    }
  }
}
