import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:metroline/core/constants/app_colors.dart';
import 'package:metroline/core/constants/app_typography.dart';
import 'package:metroline/core/utils/formatters.dart';
import 'package:metroline/core/services/storage_service.dart';
import 'package:metroline/presentation/dashboard_plan/plan_controller.dart';

/// Dashboard / Plan screen — Tab 1.
class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<PlanController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final storage = Get.find<StorageService>();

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
                // Greeting header
                Text(
                  '${Formatters.greetingKey().tr}, ${storage.nickname.isNotEmpty ? storage.nickname : ""}',
                  style: AppTypography.bodySm.copyWith(
                    color: isDark ? AppColors.onSurfaceVariant : AppColors.lightOnSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'where_heading'.tr,
                  style: AppTypography.headlineMd.copyWith(
                    color: isDark ? AppColors.onSurface : AppColors.lightOnSurface,
                  ),
                ),
                const SizedBox(height: 24),

                // Active trip banner (user-feedback based)
                if (c.activeTrip.value != null) ...[
                  _buildActiveTripBanner(c, isDark),
                  const SizedBox(height: 24),
                ],

                // System Selector
                _buildSystemSelector(c, isDark),
                
                // Nearest Station Card
                _buildNearestStationCard(c, isDark),
                const SizedBox(height: 24),

                // Trip planning card
                _buildTripPlannerCard(c, isDark),
                const SizedBox(height: 24),

                // Recent trips
                if (c.recentTrips.isNotEmpty) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('recent_trips'.tr, style: AppTypography.headlineSm.copyWith(
                        color: isDark ? AppColors.onSurface : AppColors.lightOnSurface,
                      )),
                      TextButton(
                        onPressed: () {},
                        child: Text('clear'.tr),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...c.recentTrips.take(5).map((trip) => _buildRecentTripTile(trip, c, isDark)),
                ],

                // Route results
                if (c.hasSearched.value) ...[
                  const SizedBox(height: 24),
                  if (c.routeResults.isEmpty)
                    Center(child: Text('no_route_found'.tr, style: AppTypography.bodyMd))
                  else
                    ...c.routeResults.map((route) => _buildRouteCard(route, c, isDark)),
                ],
              ],
            ),
          );
        }),
      ),
    );
  }

  /// Banner displayed when the user has confirmed boarding (active trip).
  Widget _buildActiveTripBanner(PlanController c, bool isDark) {
    final trip = c.activeTrip.value!;
    final locale = Get.locale?.languageCode ?? 'en';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer.withValues(alpha: isDark ? 0.15 : 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primaryContainer.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.statusOperational,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'active_trip'.tr,
                style: AppTypography.labelCaps.copyWith(
                  color: AppColors.statusOperational,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${trip.fromName(locale)} → ${trip.toName(locale)}',
            style: AppTypography.bodyMd.copyWith(
              color: isDark ? AppColors.onSurface : AppColors.lightOnSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'trip_in_progress'.tr,
            style: AppTypography.bodySm.copyWith(
              color: isDark ? AppColors.onSurfaceVariant : AppColors.lightOnSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => c.confirmArrival(),
              icon: const Icon(Icons.check_circle_outline, size: 18),
              label: Text('confirm_arrival'.tr),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.statusOperational,
                side: const BorderSide(color: AppColors.statusOperational),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSystemSelector(PlanController c, bool isDark) {
    return Obx(() {
      if (c.allSystems.isEmpty) return const SizedBox.shrink();
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: c.allSystems.map((sys) {
            final isSelected = c.selectedSystem.value?.id == sys.id;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(sys.localizedName(Get.locale?.languageCode ?? 'en')),
                selected: isSelected,
                onSelected: (_) => c.selectSystem(sys),
                selectedColor: isDark ? AppColors.primaryContainer.withValues(alpha: 0.2) : AppColors.primaryContainer.withValues(alpha: 0.15),
                backgroundColor: isDark ? AppColors.surfaceContainerHigh : AppColors.lightSurfaceContainerHigh,
                labelStyle: AppTypography.bodySm.copyWith(
                  color: isSelected ? AppColors.primaryContainer : (isDark ? AppColors.onSurfaceVariant : AppColors.lightOnSurfaceVariant),
                ),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
              ),
            );
          }).toList(),
        ),
      );
    });
  }

  Widget _buildNearestStationCard(PlanController c, bool isDark) {
    return Obx(() {
      final st = c.nearestStation.value;
      if (st == null) return const SizedBox.shrink();
      
      final distMeters = c.distanceToNearest.value.toInt();
      final walkMins = (distMeters / 80).ceil(); // ~80m per min walk speed

      return Container(
        margin: const EdgeInsets.only(top: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceContainer : AppColors.lightSurfaceContainer,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isDark ? AppColors.outlineVariant : AppColors.lightOutlineVariant),
        ),
        child: Row(
          children: [
            Icon(Icons.near_me, color: AppColors.primaryContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('nearest_station'.tr, style: AppTypography.labelCaps),
                  const SizedBox(height: 4),
                  Text(st.localizedName(Get.locale?.languageCode ?? 'en'), style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(
                    '${distMeters}m away • ~${walkMins} min walk', 
                    style: AppTypography.bodySm.copyWith(
                      color: isDark ? AppColors.onSurfaceVariant : AppColors.lightOnSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(Icons.arrow_forward_ios, size: 16, color: isDark ? AppColors.onSurfaceVariant : AppColors.lightOnSurfaceVariant),
              onPressed: c.useNearestAsDeparture,
              tooltip: 'use_my_location'.tr,
            ),
          ],
        ),
      );
    });
  }

  Widget _buildTripPlannerCard(PlanController c, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceContainerHigh : AppColors.lightSurfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? AppColors.outlineVariant : AppColors.lightOutlineVariant),
      ),
      child: Column(
        children: [
          // From field
          Row(
            children: [
              Icon(Icons.circle_outlined, size: 14, color: isDark ? AppColors.onSurfaceVariant : AppColors.lightOnSurfaceVariant),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () => _showStationPicker(isDark, c, true),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.surfaceContainer : AppColors.lightSurfaceContainer,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: isDark ? AppColors.outlineVariant : AppColors.lightOutlineVariant),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Obx(() => Text(
                            c.fromStation.value?.localizedName(Get.locale?.languageCode ?? 'en') ?? 'where_from'.tr,
                            style: AppTypography.bodyMd.copyWith(
                              color: c.fromStation.value != null
                                  ? (isDark ? AppColors.onSurface : AppColors.lightOnSurface)
                                  : (isDark ? AppColors.onSurfaceVariant : AppColors.lightOnSurfaceVariant).withValues(alpha: 0.5),
                            ),
                          )),
                        ),
                        InkWell(
                          onTap: () => c.useNearestAsDeparture(),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 8.0, right: 4.0),
                            child: Icon(Icons.location_on, size: 20, color: isDark ? AppColors.primaryContainer : AppColors.inversePrimary),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          // Swap button
          Padding(
            padding: const EdgeInsets.only(left: 2),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: IconButton(
                onPressed: c.swapStations,
                icon: Icon(Icons.swap_vert, color: isDark ? AppColors.primaryContainer : AppColors.inversePrimary),
                iconSize: 22,
              ),
            ),
          ),
          // To field
          Row(
            children: [
              Icon(Icons.location_on, size: 14, color: isDark ? AppColors.primaryContainer : AppColors.inversePrimary),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () => _showStationPicker(isDark, c, false),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.surfaceContainer : AppColors.lightSurfaceContainer,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: isDark ? AppColors.outlineVariant : AppColors.lightOutlineVariant),
                    ),
                    child: Obx(() => Text(
                      c.toStation.value?.localizedName(Get.locale?.languageCode ?? 'en') ?? 'where_to'.tr,
                      style: AppTypography.bodyMd.copyWith(
                        color: c.toStation.value != null
                            ? (isDark ? AppColors.onSurface : AppColors.lightOnSurface)
                            : (isDark ? AppColors.onSurfaceVariant : AppColors.lightOnSurfaceVariant).withValues(alpha: 0.5),
                      ),
                    )),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Find route button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: c.findRoute,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryContainer,
                foregroundColor: AppColors.onPrimaryContainer,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                elevation: 0,
              ),
              child: Text('find_route'.tr, style: AppTypography.bodyMd.copyWith(
                fontWeight: FontWeight.w600, color: AppColors.onPrimaryContainer,
              )),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentTripTile(dynamic trip, PlanController c, bool isDark) {
    final locale = Get.locale?.languageCode ?? 'en';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        tileColor: isDark ? AppColors.surfaceContainerHigh : AppColors.lightSurfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        leading: Icon(Icons.train, color: isDark ? AppColors.primaryContainer : AppColors.inversePrimary),
        title: Text('${trip.fromName(locale)} → ${trip.toName(locale)}', style: AppTypography.bodyMd),
        subtitle: Text('${trip.durationMinutes} min • ${trip.transfersCount} transfers', style: AppTypography.bodySm.copyWith(
          color: isDark ? AppColors.onSurfaceVariant : AppColors.lightOnSurfaceVariant,
        )),
        onTap: () => c.replayTrip(trip),
      ),
    );
  }

  Widget _buildRouteCard(dynamic route, PlanController c, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceContainerHigh : AppColors.lightSurfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? AppColors.outlineVariant : AppColors.lightOutlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Text('${route.totalDurationMinutes} min', style: AppTypography.headlineMd),
            const SizedBox(width: 8),
            Text('${Formatters.fareEgp(route.fareEgp)}', style: AppTypography.labelMd.copyWith(
              color: isDark ? AppColors.onSurfaceVariant : AppColors.lightOnSurfaceVariant,
            )),
          ]),
          if (route.tag != null) ...[
            const SizedBox(height: 4),
            Text(route.tag!, style: AppTypography.labelCaps.copyWith(color: AppColors.primaryContainer)),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => c.recordTrip(route),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryContainer,
                foregroundColor: AppColors.onPrimaryContainer,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Text('start_trip'.tr),
            ),
          ),
        ],
      ),
    );
  }

  void _showStationPicker(bool isDark, PlanController c, bool isFrom) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceContainerHigh : AppColors.lightSurfaceContainerHigh,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          children: [
            Text('select_station'.tr, style: AppTypography.headlineSm.copyWith(
              color: isDark ? AppColors.onSurface : AppColors.lightOnSurface,
            )),
            const SizedBox(height: 16),
            Expanded(
              child: Obx(() {
                if (c.systemStations.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                return ListView.builder(
                  itemCount: c.systemStations.length,
                  itemBuilder: (context, index) {
                    final station = c.systemStations[index];
                    return ListTile(
                      title: Text(
                        station.localizedName(Get.locale?.languageCode ?? 'en'),
                        style: AppTypography.bodyMd.copyWith(
                          color: isDark ? AppColors.onSurface : AppColors.lightOnSurface,
                        ),
                      ),
                      onTap: () {
                        if (isFrom) {
                          c.fromStation.value = station;
                        } else {
                          c.toStation.value = station;
                        }
                        Get.back();
                      },
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
      isScrollControlled: false,
    );
  }
}
