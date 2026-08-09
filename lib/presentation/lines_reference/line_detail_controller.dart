import 'package:get/get.dart';
import 'package:metroline/core/database/app_database.dart';
import 'package:metroline/domain/models/transit_line.dart';
import 'package:metroline/domain/models/station.dart';

/// Controller for the Line Detail subpage.
class LineDetailController extends GetxController {
  final stations = <Station>[].obs;
  final isLoading = false.obs;
  late final TransitLine line;

  @override
  void onInit() {
    super.onInit();
    line = Get.arguments as TransitLine;
    _loadStations();
  }

  Future<void> _loadStations() async {
    isLoading.value = true;
    try {
      final db = await AppDatabase.instance.database;
      final rows = await db.rawQuery('''
        SELECT s.* FROM stations s
        INNER JOIN station_lines sl ON s.id = sl.station_id
        WHERE sl.line_id = ?
        ORDER BY sl.sequence_order ASC
      ''', [line.id]);
      stations.value = rows.map((r) => Station.fromMap(r)).toList();
    } finally {
      isLoading.value = false;
    }
  }
}
