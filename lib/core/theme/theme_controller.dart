import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:metroline/core/theme/app_theme.dart';

/// Permanent controller managing theme mode persistence and switching.
class ThemeController extends GetxController {
  static ThemeController get to => Get.find<ThemeController>();

  final _storage = GetStorage();
  static const _key = 'theme_mode';

  /// 'light', 'dark', or 'system'
  final themeMode = 'system'.obs;

  @override
  void onInit() {
    super.onInit();
    final stored = _storage.read<String>(_key);
    if (stored != null) themeMode.value = stored;
    _applyTheme();
  }

  void setTheme(String mode) {
    themeMode.value = mode;
    _storage.write(_key, mode);
    _applyTheme();
  }

  void _applyTheme() {
    switch (themeMode.value) {
      case 'light':
        Get.changeThemeMode(ThemeMode.light);
        break;
      case 'dark':
        Get.changeThemeMode(ThemeMode.dark);
        break;
      default:
        Get.changeThemeMode(ThemeMode.system);
    }
  }

  ThemeData get currentTheme {
    switch (themeMode.value) {
      case 'light':
        return AppTheme.light;
      case 'dark':
        return AppTheme.dark;
      default:
        return Get.isPlatformDarkMode ? AppTheme.dark : AppTheme.light;
    }
  }
}
