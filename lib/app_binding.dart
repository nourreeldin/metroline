import 'package:get/get.dart';
import 'package:metroline/core/database/app_database.dart';
import 'package:metroline/core/services/storage_service.dart';
import 'package:metroline/core/theme/theme_controller.dart';

/// Global bindings injected at app startup.
class AppBinding extends Bindings {
  @override
  void dependencies() {
    // Core services (permanent singletons)
    Get.put(StorageService(), permanent: true);
    Get.put(ThemeController(), permanent: true);

    // Database singleton
    Get.lazyPut(() => AppDatabase.instance, fenix: true);
  }
}
