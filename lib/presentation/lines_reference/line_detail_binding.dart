import 'package:get/get.dart';
import 'package:metroline/presentation/lines_reference/line_detail_controller.dart';

class LineDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => LineDetailController());
  }
}
