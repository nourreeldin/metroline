import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:animate_do/animate_do.dart';
import 'package:metroline/core/constants/app_colors.dart';
import 'package:metroline/core/constants/app_typography.dart';
import 'package:metroline/presentation/onboarding/onboarding_controller.dart';

/// First-launch preferences screen: nickname, language, and theme selection.
class OnboardingScreen extends GetView<OnboardingController> {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: FadeInUp(
            duration: const Duration(milliseconds: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                // Title
                Text(
                  'onboarding_title'.tr,
                  style: AppTypography.displayLgMobile.copyWith(
                    color: isDark
                        ? AppColors.primaryContainer
                        : AppColors.inversePrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'onboarding_subtitle'.tr,
                  style: AppTypography.bodyMd.copyWith(
                    color: isDark
                        ? AppColors.onSurfaceVariant
                        : AppColors.lightOnSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 40),

                // ── Nickname ──
                Text('nickname_label'.tr,
                    style: AppTypography.labelCaps.copyWith(
                        color: isDark
                            ? AppColors.onSurfaceVariant
                            : AppColors.lightOnSurfaceVariant)),
                const SizedBox(height: 8),
                TextField(
                  controller: controller.nicknameController,
                  maxLength: 10,
                  decoration: InputDecoration(
                    hintText: 'nickname_hint'.tr,
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 32),

                // ── Language ──
                Text('select_language'.tr,
                    style: AppTypography.labelCaps.copyWith(
                        color: isDark
                            ? AppColors.onSurfaceVariant
                            : AppColors.lightOnSurfaceVariant)),
                const SizedBox(height: 12),
                Obx(() => Row(
                      children: [
                        _buildChoiceChip(
                          label: 'English',
                          selected:
                              controller.selectedLanguage.value == 'en',
                          onTap: () => controller.setLanguage('en'),
                          isDark: isDark,
                        ),
                        const SizedBox(width: 12),
                        _buildChoiceChip(
                          label: 'العربية',
                          selected:
                              controller.selectedLanguage.value == 'ar',
                          onTap: () => controller.setLanguage('ar'),
                          isDark: isDark,
                        ),
                      ],
                    )),
                const SizedBox(height: 32),

                // ── Theme ──
                Text('select_theme'.tr,
                    style: AppTypography.labelCaps.copyWith(
                        color: isDark
                            ? AppColors.onSurfaceVariant
                            : AppColors.lightOnSurfaceVariant)),
                const SizedBox(height: 12),
                Obx(() => Row(
                      children: [
                        _buildThemeOption(
                          icon: Icons.light_mode_outlined,
                          label: 'theme_light'.tr,
                          value: 'light',
                          selected: controller.selectedTheme.value == 'light',
                          onTap: () => controller.setTheme('light'),
                          isDark: isDark,
                        ),
                        const SizedBox(width: 12),
                        _buildThemeOption(
                          icon: Icons.dark_mode_outlined,
                          label: 'theme_dark'.tr,
                          value: 'dark',
                          selected: controller.selectedTheme.value == 'dark',
                          onTap: () => controller.setTheme('dark'),
                          isDark: isDark,
                        ),
                        const SizedBox(width: 12),
                        _buildThemeOption(
                          icon: Icons.settings_suggest_outlined,
                          label: 'theme_system'.tr,
                          value: 'system',
                          selected:
                              controller.selectedTheme.value == 'system',
                          onTap: () => controller.setTheme('system'),
                          isDark: isDark,
                        ),
                      ],
                    )),
                const SizedBox(height: 48),

                // ── Continue Button ──
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: controller.completeOnboarding,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryContainer,
                      foregroundColor: AppColors.onPrimaryContainer,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'continue_btn'.tr,
                      style: AppTypography.bodyMd.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.onPrimaryContainer,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChoiceChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primaryContainer.withValues(alpha: isDark ? 0.2 : 0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: selected
                ? AppColors.primaryContainer
                : (isDark
                    ? AppColors.outlineVariant
                    : AppColors.lightOutlineVariant),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.bodyMd.copyWith(
            color: selected
                ? (isDark
                    ? AppColors.primaryContainer
                    : AppColors.inversePrimary)
                : (isDark
                    ? AppColors.onSurfaceVariant
                    : AppColors.lightOnSurfaceVariant),
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _buildThemeOption({
    required IconData icon,
    required String label,
    required String value,
    required bool selected,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primaryContainer.withValues(alpha: isDark ? 0.2 : 0.15)
                : (isDark
                    ? AppColors.surfaceContainerHigh
                    : AppColors.lightSurfaceContainerHigh),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? AppColors.primaryContainer
                  : (isDark
                      ? AppColors.outlineVariant
                      : AppColors.lightOutlineVariant),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 28,
                color: selected
                    ? (isDark
                        ? AppColors.primaryContainer
                        : AppColors.inversePrimary)
                    : (isDark
                        ? AppColors.onSurfaceVariant
                        : AppColors.lightOnSurfaceVariant),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: AppTypography.bodySm.copyWith(
                  color: selected
                      ? (isDark
                          ? AppColors.primaryContainer
                          : AppColors.inversePrimary)
                      : (isDark
                          ? AppColors.onSurfaceVariant
                          : AppColors.lightOnSurfaceVariant),
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
