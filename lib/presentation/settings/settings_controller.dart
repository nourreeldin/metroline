import 'dart:ui';

import 'package:get/get.dart';
import 'package:metroline/core/services/storage_service.dart';
import 'package:metroline/core/theme/theme_controller.dart';
import 'package:metroline/core/database/app_database.dart';

/// Controller for the Settings tab — MVP scope.
class SettingsController extends GetxController {
  final selectedLanguage = 'en'.obs;
  final selectedTheme = 'system'.obs;

  @override
  void onInit() {
    super.onInit();
    final storage = Get.find<StorageService>();
    selectedLanguage.value = storage.language;
    selectedTheme.value = storage.themeMode;
  }

  void setLanguage(String lang) {
    selectedLanguage.value = lang;
    Get.find<StorageService>().setLanguage(lang);
    final locale =
        lang == 'ar' ? const Locale('ar', 'EG') : const Locale('en', 'US');
    Get.updateLocale(locale);
  }

  void setTheme(String mode) {
    selectedTheme.value = mode;
    Get.find<StorageService>().setThemeMode(mode);
    Get.find<ThemeController>().setTheme(mode);
  }

  Future<void> clearHistory() async {
    await AppDatabase.instance.clearAllTrips();
  }
}
