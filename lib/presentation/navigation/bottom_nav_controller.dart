import 'package:get/get.dart';

/// Controls the bottom navigation bar tab index.
class BottomNavController extends GetxController {
  static BottomNavController get to => Get.find<BottomNavController>();

  final currentIndex = 0.obs;

  void changePage(int index) => currentIndex.value = index;

  void goToPlan() => currentIndex.value = 0;
  void goToLines() => currentIndex.value = 1;
  void goToSettings() => currentIndex.value = 2;
}
