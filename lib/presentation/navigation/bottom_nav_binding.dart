import 'package:get/get.dart';
import 'package:metroline/presentation/navigation/bottom_nav_controller.dart';
import 'package:metroline/presentation/dashboard_plan/plan_controller.dart';
import 'package:metroline/presentation/lines_reference/lines_controller.dart';
import 'package:metroline/presentation/settings/settings_controller.dart';

/// Bindings for the main navigation shell and all tab controllers.
class BottomNavBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => BottomNavController());
    Get.lazyPut(() => PlanController());
    Get.lazyPut(() => LinesController());
    Get.lazyPut(() => SettingsController());
  }
}
