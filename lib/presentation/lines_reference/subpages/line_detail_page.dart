import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:metroline/core/constants/app_colors.dart';
import 'package:metroline/core/constants/app_typography.dart';
import 'package:metroline/presentation/lines_reference/line_detail_controller.dart';

/// Line Detail page showing line info header + ordered station thread list.
class LineDetailPage extends GetView<LineDetailController> {
  const LineDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final locale = Get.locale?.languageCode ?? 'en';
    final lineColor = _parseHex(controller.line.colorHex);

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(controller.line.localizedName(locale)),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Line info header card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.surfaceContainerHigh : AppColors.lightSurfaceContainerHigh,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: isDark ? AppColors.outlineVariant : AppColors.lightOutlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: lineColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              controller.line.id.toString(),
                              style: AppTypography.bodyMd.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            controller.line.localizedName(locale),
                            style: AppTypography.headlineMd.copyWith(
                              color: isDark ? AppColors.onSurface : AppColors.lightOnSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _infoChip('stations_count'.tr, '${controller.stations.length}', isDark),
                        const SizedBox(width: 12),
                        if (controller.line.totalLengthKm != null)
                          _infoChip('total_length'.tr, '${controller.line.totalLengthKm} km', isDark),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Station thread list
              Text(
                'route_stations'.tr,
                style: AppTypography.headlineSm.copyWith(
                  color: isDark ? AppColors.onSurface : AppColors.lightOnSurface,
                ),
              ),
              const SizedBox(height: 16),
              ...List.generate(controller.stations.length, (i) {
                final station = controller.stations[i];
                final isFirst = i == 0;
                final isLast = i == controller.stations.length - 1;
                return _buildStationTile(station, lineColor, isFirst, isLast, isDark, locale);
              }),
            ],
          ),
        );
      }),
    );
  }

  Widget _infoChip(String label, String value, bool isDark) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceContainer : AppColors.lightSurfaceContainer,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isDark ? AppColors.outlineVariant : AppColors.lightOutlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTypography.labelCaps.copyWith(
              color: isDark ? AppColors.onSurfaceVariant : AppColors.lightOnSurfaceVariant,
            )),
            const SizedBox(height: 4),
            Text(value, style: AppTypography.headlineSm),
          ],
        ),
      ),
    );
  }

  Widget _buildStationTile(dynamic station, Color lineColor, bool isFirst, bool isLast, bool isDark, String locale) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Vertical thread line + dot
          SizedBox(
            width: 32,
            child: Column(
              children: [
                // Line above dot (hidden for first)
                Expanded(
                  child: Container(
                    width: 2.5,
                    color: isFirst ? Colors.transparent : lineColor,
                  ),
                ),
                // Station dot
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: (isFirst || isLast) ? lineColor : Colors.transparent,
                    border: Border.all(color: lineColor, width: 2.5),
                  ),
                ),
                // Line below dot (hidden for last)
                Expanded(
                  child: Container(
                    width: 2.5,
                    color: isLast ? Colors.transparent : lineColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Station name card
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 4),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceContainerHigh : AppColors.lightSurfaceContainerHigh,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: isDark ? AppColors.outlineVariant : AppColors.lightOutlineVariant),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          station.localizedName(locale),
                          style: AppTypography.bodyMd.copyWith(
                            fontWeight: (isFirst || isLast) ? FontWeight.w600 : FontWeight.w400,
                            color: isDark ? AppColors.onSurface : AppColors.lightOnSurface,
                          ),
                        ),
                        if (isFirst || isLast)
                          Text(
                            isFirst ? 'terminus'.tr : 'terminus'.tr,
                            style: AppTypography.labelCaps.copyWith(
                              color: isDark ? AppColors.onSurfaceVariant : AppColors.lightOnSurfaceVariant,
                            ),
                          ),
                        if (station.isInterchange)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              'interchange'.tr,
                              style: AppTypography.labelCaps.copyWith(color: AppColors.statusTrial),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (station.isInterchange)
                    Icon(Icons.swap_horiz, size: 18, color: AppColors.statusTrial),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _parseHex(String hex) {
    final cleaned = hex.replaceAll('#', '');
    return Color(int.parse('FF$cleaned', radix: 16));
  }
}
