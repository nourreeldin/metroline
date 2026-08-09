import 'dart:collection';
import 'package:metroline/domain/models/segment.dart';
import 'package:metroline/domain/models/station.dart';
import 'package:metroline/domain/models/route_option.dart';
import 'package:metroline/domain/models/fare_rule.dart';

/// A graph node wrapping station ID and the line used to reach it.
class _GraphNode {
  final int stationId;
  final int? viaLineId;
  _GraphNode(this.stationId, this.viaLineId);
}

/// An edge in the transit graph.
class _GraphEdge {
  final int toStationId;
  final int lineId;
  final int weight; // seconds
  final int distanceMeters;
  _GraphEdge({
    required this.toStationId,
    required this.lineId,
    required this.weight,
    required this.distanceMeters,
  });
}

/// On-device Dijkstra pathfinding engine for the transit graph.
class RoutingEngine {
  final Map<int, List<_GraphEdge>> _adjacency = {};
  final Map<int, Station> _stations = {};
  final Map<int, String> _lineNames = {};
  final Map<int, String> _lineColors = {};
  final List<Fare> _fares = [];

  /// Transfer penalty in seconds (walking between platforms).
  static const int transferPenaltySeconds = 300;

  /// Builds the in-memory graph from database entities.
  void buildGraph({
    required List<Station> stations,
    required List<Segment> segments,
    required List<Fare> fares,
    required Map<int, String> lineNames,
    required Map<int, String> lineColors,
  }) {
    _adjacency.clear();
    _stations.clear();

    for (final s in stations) {
      _stations[s.id] = s;
      _adjacency.putIfAbsent(s.id, () => []);
    }
    _lineNames.addAll(lineNames);
    _lineColors.addAll(lineColors);
    _fares
      ..clear()
      ..addAll(fares);

    for (final seg in segments) {
      _adjacency.putIfAbsent(seg.fromStationId, () => []);
      _adjacency.putIfAbsent(seg.toStationId, () => []);

      _adjacency[seg.fromStationId]!.add(_GraphEdge(
        toStationId: seg.toStationId,
        lineId: seg.lineId,
        weight: seg.durationSeconds,
        distanceMeters: seg.distanceMeters,
      ));
      // Bidirectional edges
      _adjacency[seg.toStationId]!.add(_GraphEdge(
        toStationId: seg.fromStationId,
        lineId: seg.lineId,
        weight: seg.durationSeconds,
        distanceMeters: seg.distanceMeters,
      ));
    }
  }

  /// Finds the shortest path (by duration) using Dijkstra's algorithm.
  /// Returns null if no path exists.
  RouteOption? findFastestRoute(int fromStationId, int toStationId) {
    if (!_adjacency.containsKey(fromStationId) ||
        !_adjacency.containsKey(toStationId)) {
      return null;
    }

    final dist = <int, int>{};
    final prev = <int, _GraphNode>{};
    final visited = <String>{};

    // Priority queue: (cost, stationId, currentLineId)
    final pq = SplayTreeSet<(int, int, int?)>((a, b) {
      final cmp = a.$1.compareTo(b.$1);
      if (cmp != 0) return cmp;
      final cmp2 = a.$2.compareTo(b.$2);
      if (cmp2 != 0) return cmp2;
      return (a.$3 ?? 0).compareTo(b.$3 ?? 0);
    });

    dist[fromStationId] = 0;
    pq.add((0, fromStationId, null));

    while (pq.isNotEmpty) {
      final (cost, current, currentLine) = pq.first;
      pq.remove(pq.first);

      if (visited.contains('$current:$currentLine')) continue;
      visited.add('$current:$currentLine');

      if (current == toStationId) break;

      for (final edge in _adjacency[current] ?? <_GraphEdge>[]) {
        final isTransfer = currentLine != null && edge.lineId != currentLine;
        final penalty = isTransfer ? transferPenaltySeconds : 0;
        final newCost = cost + edge.weight + penalty;

        final key = edge.toStationId;
        if (!dist.containsKey(key) || newCost < dist[key]!) {
          dist[key] = newCost;
          prev[key] = _GraphNode(current, edge.lineId);
          pq.add((newCost, edge.toStationId, edge.lineId));
        }
      }
    }

    if (!dist.containsKey(toStationId)) return null;

    // Reconstruct path
    final path = <(int stationId, int lineId)>[];
    int? current = toStationId;
    while (current != null && current != fromStationId) {
      final node = prev[current];
      if (node == null) break;
      path.add((current, node.viaLineId ?? 0));
      current = node.stationId;
    }
    path.add((fromStationId, path.isNotEmpty ? path.last.$2 : 0));
    final reversedPath = path.reversed.toList();

    return _buildRouteOption(reversedPath, tag: 'Fastest Route');
  }

  /// Converts a reconstructed path into a structured [RouteOption] with legs.
  RouteOption? _buildRouteOption(
    List<(int stationId, int lineId)> path, {
    String? tag,
  }) {
    if (path.length < 2) return null;

    final legs = <RouteLeg>[];
    var currentLineId = path[0].$2;
    var legStations = <Station>[_stations[path[0].$1]!];
    var legDuration = 0;
    var legDistance = 0;

    for (var i = 1; i < path.length; i++) {
      final stationId = path[i].$1;
      final lineId = path[i].$2;

      if (lineId != currentLineId && i > 0) {
        // Line changed — close current leg
        legs.add(RouteLeg(
          lineId: currentLineId,
          lineName: _lineNames[currentLineId] ?? '$currentLineId',
          lineColorHex: _lineColors[currentLineId] ?? '#00E5FF',
          directionTerminal: '',
          stations: List.from(legStations),
          durationSeconds: legDuration,
          distanceMeters: legDistance,
        ));
        // Start new leg from transfer station
        currentLineId = lineId;
        legStations = [_stations[legStations.last.id]!];
        legDuration = 0;
        legDistance = 0;
      }

      // Find edge weight
      final edges = _adjacency[path[i - 1].$1] ?? [];
      final edge = edges.cast<_GraphEdge?>().firstWhere(
            (e) => e!.toStationId == stationId && e.lineId == lineId,
            orElse: () => edges.cast<_GraphEdge?>().firstWhere(
                  (e) => e!.toStationId == stationId,
                  orElse: () => null,
                ),
          );
      if (edge != null) {
        legDuration += edge.weight;
        legDistance += edge.distanceMeters;
      }
      legStations.add(_stations[stationId]!);
    }

    // Close final leg
    if (legStations.length > 1) {
      legs.add(RouteLeg(
        lineId: currentLineId,
        lineName: _lineNames[currentLineId] ?? '$currentLineId',
        lineColorHex: _lineColors[currentLineId] ?? '#00E5FF',
        directionTerminal: '',
        stations: List.from(legStations),
        durationSeconds: legDuration,
        distanceMeters: legDistance,
      ));
    }

    if (legs.isEmpty) return null;

    final totalDuration = legs.fold(0, (s, l) => s + l.durationSeconds) +
        (legs.length - 1) * transferPenaltySeconds;
    final totalDistance = legs.fold(0, (s, l) => s + l.distanceMeters);
    final totalStops = legs.fold(0, (s, l) => s + l.stopsCount);

    return RouteOption(
      legs: legs,
      totalDurationSeconds: totalDuration,
      totalDistanceMeters: totalDistance,
      fareEgp: _calculateFare(totalStops),
      transferCount: legs.length - 1,
      tag: tag,
    );
  }

  /// Calculates fare based on zone-based fare tiers.
  ///
  /// Fares are sorted by [maxStations]. The fare whose [maxStations] is
  /// >= the number of stops is selected.
  double _calculateFare(int stopsCount) {
    if (_fares.isEmpty) return 0;

    // Sort by maxStations ascending
    final sorted = List<Fare>.from(_fares)
      ..sort((a, b) => a.maxStations.compareTo(b.maxStations));

    // Find the first tier that covers the stop count
    for (final fare in sorted) {
      if (stopsCount <= fare.maxStations) {
        return fare.priceEgp;
      }
    }

    // Fallback: highest tier
    return sorted.last.priceEgp;
  }
}
