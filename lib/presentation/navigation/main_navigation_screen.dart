import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:metroline/core/constants/app_colors.dart';
import 'package:metroline/presentation/navigation/bottom_nav_controller.dart';
import 'package:metroline/presentation/dashboard_plan/plan_screen.dart';
import 'package:metroline/presentation/lines_reference/lines_screen.dart';
import 'package:metroline/presentation/settings/settings_screen.dart';

/// Root navigation shell with persistent bottom navigation bar.
class MainNavigationScreen extends StatelessWidget {
  const MainNavigationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<BottomNavController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Obx(() => IndexedStack(
            index: controller.currentIndex.value,
            children: const [
              PlanScreen(),
              LinesScreen(),
              SettingsScreen(),
            ],
          )),
      bottomNavigationBar: Obx(() => Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: isDark
                      ? AppColors.outlineVariant
                      : AppColors.lightOutlineVariant,
                  width: 0.5,
                ),
              ),
            ),
            child: BottomNavigationBar(
              currentIndex: controller.currentIndex.value,
              onTap: controller.changePage,
              items: [
                BottomNavigationBarItem(
                  icon: const Icon(Icons.route_outlined),
                  activeIcon: const Icon(Icons.route),
                  label: 'nav_plan'.tr,
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.map_outlined),
                  activeIcon: const Icon(Icons.map),
                  label: 'nav_lines'.tr,
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.settings_outlined),
                  activeIcon: const Icon(Icons.settings),
                  label: 'nav_settings'.tr,
                ),
              ],
            ),
          )),
    );
  }
}
