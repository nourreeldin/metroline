/// An edge between two adjacent stations on a specific line.
class Segment {
  final int id;
  final int fromStationId;
  final int toStationId;
  final int lineId;
  final int distanceMeters;
  final int durationSeconds;

  const Segment({
    required this.id,
    required this.fromStationId,
    required this.toStationId,
    required this.lineId,
    required this.distanceMeters,
    required this.durationSeconds,
  });

  factory Segment.fromMap(Map<String, dynamic> map) => Segment(
        id: map['id'] as int,
        fromStationId: map['from_station_id'] as int,
        toStationId: map['to_station_id'] as int,
        lineId: map['line_id'] as int,
        distanceMeters: map['distance_meters'] as int,
        durationSeconds: map['duration_seconds'] as int,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'from_station_id': fromStationId,
        'to_station_id': toStationId,
        'line_id': lineId,
        'distance_meters': distanceMeters,
        'duration_seconds': durationSeconds,
      };
}
