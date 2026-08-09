import 'package:get/get.dart';
import 'package:metroline/core/database/app_database.dart';
import 'package:metroline/core/services/storage_service.dart';
import 'package:metroline/presentation/navigation/app_routes.dart';

/// Handles app initialization: DB seed, trip pruning, then navigation.
class SplashController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    _initialize();
  }

  Future<void> _initialize() async {
    // Initialize database (triggers seed on first launch)
    final db = AppDatabase.instance;
    await db.database;

    // Prune old trips (> 30 days)
    await db.pruneOldTrips();

    // Brief splash display (minimum 1.5s for branding)
    await Future.delayed(const Duration(milliseconds: 1500));

    // Navigate based on onboarding state
    final storage = Get.find<StorageService>();
    if (storage.isOnboardingComplete) {
      Get.offAllNamed(AppRoutes.main);
    } else {
      Get.offAllNamed(AppRoutes.onboarding);
    }
  }
}
