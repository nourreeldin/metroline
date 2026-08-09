import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:animate_do/animate_do.dart';
import 'package:metroline/core/constants/app_colors.dart';
import 'package:metroline/core/constants/app_typography.dart';
import 'package:metroline/presentation/splash/splash_controller.dart';

/// Full-screen splash with branding and initialization.
class SplashScreen extends GetView<SplashController> {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Ensure controller is instantiated
    Get.find<SplashController>();

    return Scaffold(
      backgroundColor: AppColors.bgMidnight,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Animated logo glow
            FadeInDown(
              duration: const Duration(milliseconds: 800),
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryContainer.withValues(alpha: 0.15),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryContainer.withValues(alpha: 0.3),
                      blurRadius: 40,
                      spreadRadius: 10,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.train_rounded,
                  size: 40,
                  color: AppColors.primaryContainer,
                ),
              ),
            ),
            const SizedBox(height: 24),
            // App name
            FadeIn(
              delay: const Duration(milliseconds: 400),
              duration: const Duration(milliseconds: 600),
              child: Text(
                'app_name'.tr,
                style: AppTypography.headlineMd.copyWith(
                  color: AppColors.primaryContainer,
                  letterSpacing: 2,
                ),
              ),
            ),
            const SizedBox(height: 8),
            // Tagline
            FadeIn(
              delay: const Duration(milliseconds: 700),
              duration: const Duration(milliseconds: 600),
              child: Text(
                'splash_tagline'.tr,
                style: AppTypography.bodySm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
