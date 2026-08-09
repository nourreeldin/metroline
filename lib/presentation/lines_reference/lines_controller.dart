import 'package:get/get.dart';
import 'package:metroline/core/database/app_database.dart';
import 'package:metroline/domain/models/transit_system.dart';
import 'package:metroline/domain/models/transit_line.dart';

/// Controller for the Lines Reference tab (Tab 2).
class LinesController extends GetxController {
  final systems = <TransitSystem>[].obs;
  final lines = <TransitLine>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadData();
  }

  Future<void> _loadData() async {
    isLoading.value = true;
    try {
      final db = await AppDatabase.instance.database;

      final sysRows = await db.query('transit_systems');
      systems.value = sysRows.map((r) => TransitSystem.fromMap(r)).toList();

      final lineRows = await db.query('lines');
      lines.value = lineRows.map((r) => TransitLine.fromMap(r)).toList();
    } finally {
      isLoading.value = false;
    }
  }

  List<TransitLine> linesForSystem(int systemId) =>
      lines.where((l) => l.systemId == systemId).toList();
}
