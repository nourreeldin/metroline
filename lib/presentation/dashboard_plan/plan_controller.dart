import 'dart:collection';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:metroline/core/database/app_database.dart';
import 'package:metroline/domain/models/station.dart';
import 'package:metroline/domain/models/transit_system.dart';
import 'package:metroline/domain/models/user_trip.dart';
import 'package:metroline/domain/models/route_option.dart';

class PlanController extends GetxController {
  final isLoading = false.obs;
  final hasSearched = false.obs;

  final allSystems = <TransitSystem>[].obs;
  final selectedSystem = Rxn<TransitSystem>();

  final nearestStation = Rxn<Station>();
  final distanceToNearest = 0.0.obs;

  final fromStation = Rxn<Station>();
  final toStation = Rxn<Station>();
  final allStations = <Station>[].obs;
  final systemStations = <Station>[].obs;
  final recentTrips = <UserTrip>[].obs;
  final routeResults = <RouteOption>[].obs;

  final activeTrip = Rxn<UserTrip>();

  @override
  void onInit() {
    super.onInit();
    _initData();
  }

  Future<void> _initData() async {
    isLoading.value = true;
    try {
      await _loadSystems();
      await _loadStations();
      await updateSystemStations();
      await _loadRecentTrips();
      await fetchNearestStation();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadSystems() async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query('transit_systems');
    allSystems.value = rows.map((r) => TransitSystem.fromMap(r)).toList();
    if (allSystems.isNotEmpty) {
      selectedSystem.value = allSystems.first;
    }
  }

  void selectSystem(TransitSystem sys) {
    if (selectedSystem.value?.id != sys.id) {
      selectedSystem.value = sys;
      fromStation.value = null;
      toStation.value = null;
      routeResults.clear();
      hasSearched.value = false;
      updateSystemStations().then((_) {
        fetchNearestStation();
      });
    }
  }

  Future<void> _loadStations() async {
    try {
      final db = await AppDatabase.instance.database;
      final rows = await db.query('stations');
      allStations.value = rows.map((r) => Station.fromMap(r)).toList();
    } catch (e) {
      // ignore: avoid_print
      print('[PlanController] Error loading stations: $e');
    }
  }

  Future<void> updateSystemStations() async {
    if (selectedSystem.value == null) return;
    try {
      final db = await AppDatabase.instance.database;
      final sysId = selectedSystem.value!.id;
      final rows = await db.rawQuery('''
        SELECT DISTINCT s.* FROM stations s
        JOIN station_lines sl ON s.id = sl.station_id
        JOIN lines l ON sl.line_id = l.id
        WHERE l.system_id = ?
      ''', [sysId]);
      systemStations.value = rows.map((r) => Station.fromMap(r)).toList();
    } catch (e) {
      // ignore: avoid_print
      print('[PlanController] Error loading system stations: $e');
    }
  }

  Future<void> _loadRecentTrips() async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query(
      'user_trips',
      orderBy: 'created_at DESC',
      limit: 10,
    );
    recentTrips.value = rows.map((r) => UserTrip.fromMap(r)).toList();

    final activeRows = await db.query(
      'user_trips',
      where: "status = 'active'",
      limit: 1,
    );
    if (activeRows.isNotEmpty) {
      activeTrip.value = UserTrip.fromMap(activeRows.first);
    }
  }

  Future<void> fetchNearestStation() async {
    if (selectedSystem.value == null) return;
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }
    if (permission == LocationPermission.deniedForever) return;

    try {
      final position = await Geolocator.getCurrentPosition();
      if (systemStations.isEmpty) return;

      double minDistance = double.infinity;
      Station? nearest;
      for (var st in systemStations) {
        final dist = Geolocator.distanceBetween(
          position.latitude, position.longitude, st.latitude, st.longitude
        );
        if (dist < minDistance) {
          minDistance = dist;
          nearest = st;
        }
      }
      nearestStation.value = nearest;
      distanceToNearest.value = minDistance;
    } catch (e) {
      // ignore: avoid_print
      print('[PlanController] Location error: $e');
    }
  }

  Future<void> useNearestAsDeparture() async {
    if (nearestStation.value == null) {
      await fetchNearestStation();
    }
    if (nearestStation.value != null) {
      fromStation.value = nearestStation.value;
    }
  }

  void swapStations() {
    final temp = fromStation.value;
    fromStation.value = toStation.value;
    toStation.value = temp;
  }

  Future<void> findRoute() async {
    if (fromStation.value == null || toStation.value == null) return;
    hasSearched.value = true;
    routeResults.clear();

    final db = await AppDatabase.instance.database;
    final sysId = selectedSystem.value!.id;
    
    final linesRows = await db.rawQuery('SELECT * FROM lines WHERE system_id = ?', [sysId]);
    final linesMap = <int, Map<String, dynamic>>{};
    for (var l in linesRows) {
      linesMap[l['id'] as int] = l;
    }

    final adj = <int, List<Map<String, dynamic>>>{};
    
    // 1. Try segments table first
    final segmentsRows = await db.rawQuery('''
      SELECT seg.* FROM segments seg
      JOIN lines l ON seg.line_id = l.id
      WHERE l.system_id = ?
    ''', [sysId]);
    
    if (segmentsRows.isNotEmpty) {
      for (var seg in segmentsRows) {
        final u = seg['from_station_id'] as int;
        final v = seg['to_station_id'] as int;
        adj.putIfAbsent(u, () => []).add(seg);
        adj.putIfAbsent(v, () => []).add({
          'from_station_id': v,
          'to_station_id': u,
          'line_id': seg['line_id'],
          'distance_meters': seg['distance_meters'],
          'duration_seconds': seg['duration_seconds'],
        });
      }
    } 
    
    // 2. Fallback: If segments table is empty, build graph from station_lines sequence order
    if (adj.isEmpty) {
      final stationLinesRows = await db.rawQuery('''
        SELECT sl.* FROM station_lines sl
        JOIN lines l ON sl.line_id = l.id
        WHERE l.system_id = ?
        ORDER BY sl.line_id, sl.sequence_order
      ''', [sysId]);
      
      int prevLine = -1;
      int prevStation = -1;
      for (var row in stationLinesRows) {
        final lineId = row['line_id'] as int;
        final stationId = row['station_id'] as int;
        if (prevLine == lineId) {
           final stU = allStations.firstWhereOrNull((s) => s.id == prevStation);
           final stV = allStations.firstWhereOrNull((s) => s.id == stationId);
           int dist = 1000;
           if (stU != null && stV != null) {
              dist = Geolocator.distanceBetween(stU.latitude, stU.longitude, stV.latitude, stV.longitude).toInt();
           }
           final seg1 = {
             'from_station_id': prevStation,
             'to_station_id': stationId,
             'line_id': lineId,
             'distance_meters': dist,
             'duration_seconds': (dist / 15).ceil(),
           };
           final seg2 = {
             'from_station_id': stationId,
             'to_station_id': prevStation,
             'line_id': lineId,
             'distance_meters': dist,
             'duration_seconds': (dist / 15).ceil(),
           };
           adj.putIfAbsent(prevStation, () => []).add(seg1);
           adj.putIfAbsent(stationId, () => []).add(seg2);
        }
        prevLine = lineId;
        prevStation = stationId;
      }
    }

    // Still empty?
    if (adj.isEmpty) return;

    final startId = fromStation.value!.id;
    final endId = toStation.value!.id;

    // 1. BFS for fewest stops
    final bfsQueue = ListQueue<List<Map<String, dynamic>>>();
    final bfsVisited = <int>{};
    bfsVisited.add(startId);

    if (adj.containsKey(startId)) {
      for (var edge in adj[startId]!) {
        bfsQueue.add([edge]);
      }
    }

    List<Map<String, dynamic>>? bfsPath;
    while (bfsQueue.isNotEmpty) {
      final path = bfsQueue.removeFirst();
      final lastNode = path.last['to_station_id'] as int;

      if (lastNode == endId) {
        bfsPath = path;
        break; 
      }

      bfsVisited.add(lastNode);
      if (adj.containsKey(lastNode)) {
        for (var edge in adj[lastNode]!) {
          if (!bfsVisited.contains(edge['to_station_id'])) {
            final newPath = List<Map<String, dynamic>>.from(path)..add(edge);
            bfsQueue.add(newPath);
          }
        }
      }
    }

    // 2. Dijkstra for shortest distance based heavily on Lat/Long
    final dist = <int, int>{};
    final prev = <int, Map<String, dynamic>?>{};
    final pq = <int>{};
    
    for (var node in adj.keys) {
      dist[node] = 999999999;
      prev[node] = null;
      pq.add(node);
    }
    dist[startId] = 0;
    
    while (pq.isNotEmpty) {
      int? u;
      int minD = 999999999;
      for (var node in pq) {
        if (dist[node]! < minD) {
          minD = dist[node]!;
          u = node;
        }
      }
      if (u == null) break;
      pq.remove(u);
      
      if (u == endId) break;
      
      if (adj.containsKey(u)) {
        for (var edge in adj[u]!) {
          final v = edge['to_station_id'] as int;
          if (pq.contains(v)) {
            final stU = allStations.firstWhereOrNull((s) => s.id == u);
            final stV = allStations.firstWhereOrNull((s) => s.id == v);
            int weight = edge['distance_meters'] as int;
            if (stU != null && stV != null) {
              weight = Geolocator.distanceBetween(
                stU.latitude, stU.longitude, 
                stV.latitude, stV.longitude
              ).toInt();
            }
            final alt = dist[u]! + weight;
            if (alt < dist[v]!) {
              dist[v] = alt;
              prev[v] = edge;
            }
          }
        }
      }
    }
    
    List<Map<String, dynamic>>? dijkstraPath;
    if (prev[endId] != null) {
      dijkstraPath = [];
      int curr = endId;
      while (curr != startId) {
        final edge = prev[curr]!;
        dijkstraPath.insert(0, edge);
        curr = edge['from_station_id'] as int;
      }
    }

    RouteOption? buildRoute(List<Map<String, dynamic>> path, String tag) {
      if (path.isEmpty) return null;
      final legs = <RouteLeg>[];
      int currentLine = path.first['line_id'] as int;
      List<Station> currentStations = [
         allStations.firstWhere((s) => s.id == path.first['from_station_id'])
      ];
      int legDuration = 0;
      int legDistance = 0;
      
      for (var edge in path) {
        final lineId = edge['line_id'] as int;
        final toStationObj = allStations.firstWhere((s) => s.id == edge['to_station_id']);
        
        if (lineId != currentLine) {
           final lineInfo = linesMap[currentLine]!;
           legs.add(RouteLeg(
             lineId: currentLine,
             lineName: lineInfo['name_en'],
             lineColorHex: lineInfo['color_hex'],
             directionTerminal: toStationObj.nameEn,
             stations: currentStations,
             durationSeconds: legDuration,
             distanceMeters: legDistance,
           ));
           currentLine = lineId;
           currentStations = [currentStations.last];
           legDuration = 0;
           legDistance = 0;
        }
        currentStations.add(toStationObj);
        legDuration += (edge['duration_seconds'] as int);
        legDistance += (edge['distance_meters'] as int);
      }
      
      final lineInfo = linesMap[currentLine]!;
      legs.add(RouteLeg(
        lineId: currentLine,
        lineName: lineInfo['name_en'],
        lineColorHex: lineInfo['color_hex'],
        directionTerminal: currentStations.last.nameEn,
        stations: currentStations,
        durationSeconds: legDuration,
        distanceMeters: legDistance,
      ));
      
      return RouteOption(
        legs: legs,
        totalDurationSeconds: path.fold(0, (s, e) => s + (e['duration_seconds'] as int)),
        totalDistanceMeters: path.fold(0, (s, e) => s + (e['distance_meters'] as int)),
        fareEgp: 15.0,
        transferCount: legs.length - 1,
        tag: tag,
      );
    }

    final opts = <RouteOption>[];
    if (dijkstraPath != null && dijkstraPath.isNotEmpty) {
      opts.add(buildRoute(dijkstraPath, 'Shortest Distance')!);
    }
    
    if (bfsPath != null && bfsPath.isNotEmpty) {
      final bfsDist = bfsPath.fold(0, (s, e) => s + (e['distance_meters'] as int));
      final djDist = dijkstraPath?.fold(0, (s, e) => s + (e['distance_meters'] as int)) ?? -1;
      if (bfsDist != djDist) {
        opts.add(buildRoute(bfsPath, 'Fewest Stops')!);
      }
    }
    
    routeResults.assignAll(opts);
  }

  Future<void> recordTrip(RouteOption route) async {
    if (fromStation.value == null || toStation.value == null) return;

    final trip = UserTrip(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      systemId: selectedSystem.value?.id ?? 1,
      fromStationId: fromStation.value!.id,
      toStationId: toStation.value!.id,
      fromStationNameEn: fromStation.value!.nameEn,
      fromStationNameAr: fromStation.value!.nameAr ?? fromStation.value!.nameEn,
      toStationNameEn: toStation.value!.nameEn,
      toStationNameAr: toStation.value!.nameAr ?? toStation.value!.nameEn,
      durationMinutes: route.totalDurationMinutes,
      transfersCount: route.transferCount,
      fareEgp: route.fareEgp,
      status: 'planned',
      createdAt: DateTime.now(),
    );

    final db = await AppDatabase.instance.database;
    await db.insert('user_trips', trip.toMap());
    await _loadRecentTrips();
  }

  Future<void> confirmBoarding(UserTrip trip) async {
    final db = await AppDatabase.instance.database;
    await db.update('user_trips', {'status': 'active'}, where: 'id = ?', whereArgs: [trip.id]);
    activeTrip.value = UserTrip(
      id: trip.id,
      systemId: trip.systemId,
      fromStationId: trip.fromStationId,
      toStationId: trip.toStationId,
      fromStationNameEn: trip.fromStationNameEn,
      fromStationNameAr: trip.fromStationNameAr,
      toStationNameEn: trip.toStationNameEn,
      toStationNameAr: trip.toStationNameAr,
      durationMinutes: trip.durationMinutes,
      transfersCount: trip.transfersCount,
      fareEgp: trip.fareEgp,
      linesSummaryJson: trip.linesSummaryJson,
      status: 'active',
      createdAt: trip.createdAt,
    );
    await _loadRecentTrips();
  }

  Future<void> confirmArrival() async {
    if (activeTrip.value == null) return;
    final db = await AppDatabase.instance.database;
    await db.update('user_trips', {'status': 'completed'}, where: 'id = ?', whereArgs: [activeTrip.value!.id]);
    activeTrip.value = null;
    await _loadRecentTrips();
  }

  void replayTrip(UserTrip trip) {
    fromStation.value = allStations.firstWhereOrNull((s) => s.id == trip.fromStationId);
    toStation.value = allStations.firstWhereOrNull((s) => s.id == trip.toStationId);
    if (fromStation.value != null && toStation.value != null) {
      findRoute();
    }
  }
}
