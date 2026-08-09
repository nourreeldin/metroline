import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:metroline/core/constants/app_colors.dart';
import 'package:metroline/core/constants/app_typography.dart';
import 'package:metroline/presentation/settings/settings_controller.dart';

/// Settings screen — Tab 3 (MVP: language, theme, clear history).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<SettingsController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('settings'.tr, style: AppTypography.displayLgMobile.copyWith(
                color: isDark ? AppColors.primaryContainer : AppColors.inversePrimary,
              )),
              const SizedBox(height: 4),
              Text('settings_subtitle'.tr, style: AppTypography.bodySm.copyWith(
                color: isDark ? AppColors.onSurfaceVariant : AppColors.lightOnSurfaceVariant,
              )),
              const SizedBox(height: 24),

              // ── App Preferences Card ──
              _sectionCard(
                isDark: isDark,
                title: 'app_preferences'.tr,
                children: [
                  // Language
                  _settingRow(
                    isDark: isDark,
                    label: 'language'.tr,
                    child: Obx(() => Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.end,
                      children: [
                        _toggleChip('English', c.selectedLanguage.value == 'en',
                            () => c.setLanguage('en'), isDark),
                        _toggleChip('العربية', c.selectedLanguage.value == 'ar',
                            () => c.setLanguage('ar'), isDark),
                      ],
                    )),
                  ),
                  const Divider(height: 1),
                  // Appearance
                  _settingRow(
                    isDark: isDark,
                    label: 'appearance'.tr,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.end,
                      children: [
                        _themeIcon(Icons.light_mode, 'light', c, isDark),
                        _themeIcon(Icons.dark_mode, 'dark', c, isDark),
                        _themeIcon(Icons.settings_suggest, 'system', c, isDark),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ── Data Card ──
              _sectionCard(
                isDark: isDark,
                title: 'data_account'.tr,
                children: [
                  // Clear history
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('clear_history'.tr, style: AppTypography.bodyMd.copyWith(
                          color: isDark ? AppColors.onSurface : AppColors.lightOnSurface,
                        )),
                        const SizedBox(height: 4),
                        Text('clear_history_desc'.tr, style: AppTypography.bodySm.copyWith(
                          color: isDark ? AppColors.onSurfaceVariant : AppColors.lightOnSurfaceVariant,
                        )),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: c.clearHistory,
                            icon: const Icon(Icons.delete_outline, size: 18),
                            label: Text('clear_data'.tr),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.error,
                              side: const BorderSide(color: AppColors.error),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionCard({required bool isDark, required String title, required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceContainerHigh : AppColors.lightSurfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? AppColors.outlineVariant : AppColors.lightOutlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.headlineSm.copyWith(
            color: isDark ? AppColors.primaryContainer : AppColors.inversePrimary,
          )),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _settingRow({required bool isDark, required String label, required Widget child}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTypography.bodyMd.copyWith(
            color: isDark ? AppColors.onSurface : AppColors.lightOnSurface,
          )),
          const SizedBox(width: 16),
          Expanded(child: Align(alignment: Alignment.centerRight, child: child)),
        ],
      ),
    );
  }

  Widget _toggleChip(String label, bool selected, VoidCallback onTap, bool isDark) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primaryContainer.withValues(alpha: isDark ? 0.2 : 0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: selected ? AppColors.primaryContainer : (isDark ? AppColors.outlineVariant : AppColors.lightOutlineVariant),
          ),
        ),
        child: Text(label, style: AppTypography.bodySm.copyWith(
          color: selected ? AppColors.primaryContainer : (isDark ? AppColors.onSurfaceVariant : AppColors.lightOnSurfaceVariant),
          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
        )),
      ),
    );
  }

  Widget _themeIcon(IconData icon, String value, SettingsController c, bool isDark) {
    return Obx(() {
      final selected = c.selectedTheme.value == value;
      return GestureDetector(
        onTap: () => c.setTheme(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primaryContainer.withValues(alpha: isDark ? 0.2 : 0.15)
                : (isDark ? AppColors.surfaceContainer : AppColors.lightSurfaceContainer),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? AppColors.primaryContainer : (isDark ? AppColors.outlineVariant : AppColors.lightOutlineVariant),
            ),
          ),
          child: Icon(icon, size: 22, color: selected
              ? AppColors.primaryContainer
              : (isDark ? AppColors.onSurfaceVariant : AppColors.lightOnSurfaceVariant)),
        ),
      );
    });
  }
}
