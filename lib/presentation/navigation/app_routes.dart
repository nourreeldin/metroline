import 'package:get/get.dart';
import 'package:metroline/presentation/splash/splash_screen.dart';
import 'package:metroline/presentation/splash/splash_binding.dart';
import 'package:metroline/presentation/onboarding/onboarding_screen.dart';
import 'package:metroline/presentation/onboarding/onboarding_binding.dart';
import 'package:metroline/presentation/navigation/main_navigation_screen.dart';
import 'package:metroline/presentation/navigation/bottom_nav_binding.dart';
import 'package:metroline/presentation/lines_reference/subpages/line_detail_page.dart';
import 'package:metroline/presentation/lines_reference/line_detail_binding.dart';

/// Centralized named routes for the entire app.
abstract class AppRoutes {
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const main = '/main';
  static const lineDetail = '/line-detail';

  static final pages = [
    GetPage(
      name: splash,
      page: () => const SplashScreen(),
      binding: SplashBinding(),
      transition: Transition.fade,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: onboarding,
      page: () => const OnboardingScreen(),
      binding: OnboardingBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 500),
    ),
    GetPage(
      name: main,
      page: () => const MainNavigationScreen(),
      binding: BottomNavBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 500),
    ),
    GetPage(
      name: lineDetail,
      page: () => const LineDetailPage(),
      binding: LineDetailBinding(),
      transition: Transition.rightToLeft,
    ),
  ];
}
