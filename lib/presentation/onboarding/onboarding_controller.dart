import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:metroline/core/services/storage_service.dart';
import 'package:metroline/core/theme/theme_controller.dart';
import 'package:metroline/presentation/navigation/app_routes.dart';

/// Manages first-launch onboarding: nickname, language, theme.
class OnboardingController extends GetxController {
  final nicknameController = TextEditingController();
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
    final locale =
        lang == 'ar' ? const Locale('ar', 'EG') : const Locale('en', 'US');
    Get.updateLocale(locale);
  }

  void setTheme(String mode) {
    selectedTheme.value = mode;
    Get.find<ThemeController>().setTheme(mode);
  }

  Future<void> completeOnboarding() async {
    final storage = Get.find<StorageService>();
    final nickname = nicknameController.text.trim();
    if (nickname.isNotEmpty) {
      await storage.setNickname(nickname);
    }
    await storage.setLanguage(selectedLanguage.value);
    await storage.setThemeMode(selectedTheme.value);
    await storage.setOnboardingComplete(true);

    Get.offAllNamed(AppRoutes.main);
  }

  @override
  void onClose() {
    nicknameController.dispose();
    super.onClose();
  }
}
