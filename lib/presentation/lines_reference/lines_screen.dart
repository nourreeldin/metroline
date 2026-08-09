import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:metroline/core/constants/app_colors.dart';
import 'package:metroline/core/constants/app_typography.dart';
import 'package:metroline/presentation/lines_reference/lines_controller.dart';
import 'package:metroline/presentation/navigation/app_routes.dart';

/// Lines Reference screen — Tab 3.
class LinesScreen extends StatelessWidget {
  const LinesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<LinesController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final locale = Get.locale?.languageCode ?? 'en';

    return Scaffold(
      body: SafeArea(
        child: Obx(() {
          if (c.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'lines'.tr,
                  style: AppTypography.displayLgMobile.copyWith(
                    color: isDark ? AppColors.primaryContainer : AppColors.inversePrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'lines_subtitle'.tr,
                  style: AppTypography.bodySm.copyWith(
                    color: isDark ? AppColors.onSurfaceVariant : AppColors.lightOnSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                ...c.systems.map((system) {
                  final systemLines = c.linesForSystem(system.id);
                  return _buildSystemCard(system, systemLines, isDark, locale);
                }),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSystemCard(dynamic system, List<dynamic> lines, bool isDark, String locale) {
    final modeColor = AppColors.transitColor(system.type);
    final statusColor = AppColors.statusColor(system.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceContainerHigh : AppColors.lightSurfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? AppColors.outlineVariant : AppColors.lightOutlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // System header
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: modeColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.train, color: modeColor, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  system.localizedName(locale),
                  style: AppTypography.headlineSm.copyWith(
                    color: isDark ? AppColors.onSurface : AppColors.lightOnSurface,
                  ),
                ),
              ),
              // Status badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      system.status == 'Operational'
                          ? 'Operational'.tr
                          : system.status == 'trial'
                              ? 'trial'.tr
                              : 'under_construction'.tr,
                      style: AppTypography.labelCaps.copyWith(color: statusColor),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Lines within this system
          ...lines.map((line) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: ListTile(
                  dense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  tileColor: isDark
                      ? AppColors.surfaceContainer
                      : AppColors.lightSurfaceContainer,
                  leading: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: _parseHexColor(line.colorHex),
                      shape: BoxShape.circle,
                    ),
                  ),
                  title: Text(
                    line.localizedName(locale),
                    style: AppTypography.bodyMd.copyWith(
                      color: isDark ? AppColors.onSurface : AppColors.lightOnSurface,
                    ),
                  ),
                  trailing: Icon(
                    Icons.chevron_right,
                    color: isDark ? AppColors.onSurfaceVariant : AppColors.lightOnSurfaceVariant,
                  ),
                  onTap: () => Get.toNamed(AppRoutes.lineDetail, arguments: line),
                ),
              )),
        ],
      ),
    );
  }

  Color _parseHexColor(String hex) {
    final cleaned = hex.replaceAll('#', '');
    return Color(int.parse('FF$cleaned', radix: 16));
  }
}
