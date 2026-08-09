import 'package:metroline/domain/models/station.dart';

/// A single leg of a route (travel on one line without transfers).
class RouteLeg {
  final int lineId;
  final String lineName;
  final String lineColorHex;
  final String directionTerminal; // e.g. "Towards Helwan"
  final List<Station> stations;   // Ordered stop sequence for this leg
  final int durationSeconds;
  final int distanceMeters;

  const RouteLeg({
    required this.lineId,
    required this.lineName,
    required this.lineColorHex,
    required this.directionTerminal,
    required this.stations,
    required this.durationSeconds,
    required this.distanceMeters,
  });

  int get stopsCount => stations.length - 1; // boarding stop is not counted
}

/// A complete route option from origin to destination.
class RouteOption {
  final List<RouteLeg> legs;
  final int totalDurationSeconds;
  final int totalDistanceMeters;
  final double fareEgp;
  final int transferCount;
  final String? tag; // e.g. 'Fastest Route', 'Fewest Transfers'

  const RouteOption({
    required this.legs,
    required this.totalDurationSeconds,
    required this.totalDistanceMeters,
    required this.fareEgp,
    required this.transferCount,
    this.tag,
  });

  int get totalDurationMinutes => (totalDurationSeconds / 60).ceil();

  int get totalStops =>
      legs.fold(0, (sum, leg) => sum + leg.stopsCount);

  List<Station> get allStations {
    if (legs.isEmpty) return [];
    final result = <Station>[...legs.first.stations];
    for (var i = 1; i < legs.length; i++) {
      // Skip the first station of subsequent legs (it's the transfer station, already in list)
      result.addAll(legs[i].stations.skip(1));
    }
    return result;
  }
}
