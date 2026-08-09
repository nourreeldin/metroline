import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:metroline/core/constants/supabase_config.dart';
import 'package:metroline/core/theme/app_theme.dart';
import 'package:metroline/core/localization/app_translations.dart';
import 'package:metroline/core/services/storage_service.dart';
import 'package:metroline/app_binding.dart';
import 'package:metroline/presentation/navigation/app_routes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize GetStorage for user preferences
  await GetStorage.init();

  // Initialize Supabase
  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
  );

  // Lock portrait orientation
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Transparent status bar / navigation for glassmorphism
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  runApp(const MetrolineApp());
}

class MetrolineApp extends StatelessWidget {
  const MetrolineApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Read persisted language preference
    final storage = StorageService();
    Get.put(storage, permanent: true);
    final langCode = storage.language;
    final locale = langCode == 'ar'
        ? const Locale('ar', 'EG')
        : const Locale('en', 'US');

    return GetMaterialApp(
      title: 'Metroline',
      debugShowCheckedModeBanner: false,

      // Theme
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _resolveThemeMode(storage.themeMode),

      // Localization
      translations: AppTranslations(),
      locale: locale,
      fallbackLocale: const Locale('en', 'US'),

      // Navigation
      initialBinding: AppBinding(),
      initialRoute: AppRoutes.splash,
      getPages: AppRoutes.pages,
    );
  }

  ThemeMode _resolveThemeMode(String mode) {
    switch (mode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
}