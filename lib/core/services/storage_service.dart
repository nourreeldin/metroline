import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

/// Wraps [GetStorage] for typed access to user preferences.
class StorageService extends GetxService {
  static StorageService get to => Get.find<StorageService>();

  final _box = GetStorage();

  // ── Keys ──
  static const _kOnboardingComplete = 'onboarding_complete';
  static const _kNickname = 'nickname';
  static const _kLanguage = 'language';
  static const _kTheme = 'theme_mode';

  // ── Onboarding ──
  bool get isOnboardingComplete => _box.read<bool>(_kOnboardingComplete) ?? false;
  Future<void> setOnboardingComplete(bool value) =>
      _box.write(_kOnboardingComplete, value);

  // ── Nickname ──
  String get nickname => _box.read<String>(_kNickname) ?? '';
  Future<void> setNickname(String value) => _box.write(_kNickname, value);

  // ── Language ──
  String get language => _box.read<String>(_kLanguage) ?? 'en';
  Future<void> setLanguage(String value) => _box.write(_kLanguage, value);

  // ── Theme ──
  String get themeMode => _box.read<String>(_kTheme) ?? 'system';
  Future<void> setThemeMode(String value) => _box.write(_kTheme, value);

  // ── Clear all user data ──
  Future<void> clearAll() async {
    await _box.erase();
  }
}
