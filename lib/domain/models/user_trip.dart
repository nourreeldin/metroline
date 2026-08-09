/// A recorded user trip for the Recent Trips feature (30-day retention).
///
/// The [status] field supports user-feedback-based trip tracking:
/// - `planned`  — route computed, user has not started yet
/// - `active`   — user confirmed boarding
/// - `completed`— user confirmed arrival (or geofence triggered)
class UserTrip {
  final String id;
  final int systemId;
  final int fromStationId;
  final int toStationId;
  final String fromStationNameEn;
  final String fromStationNameAr;
  final String toStationNameEn;
  final String toStationNameAr;
  final int durationMinutes;
  final int transfersCount;
  final double? fareEgp;
  final String? linesSummaryJson;
  final String status;
  final DateTime createdAt;

  const UserTrip({
    required this.id,
    required this.systemId,
    required this.fromStationId,
    required this.toStationId,
    required this.fromStationNameEn,
    required this.fromStationNameAr,
    required this.toStationNameEn,
    required this.toStationNameAr,
    required this.durationMinutes,
    this.transfersCount = 0,
    this.fareEgp,
    this.linesSummaryJson,
    this.status = 'completed',
    required this.createdAt,
  });

  factory UserTrip.fromMap(Map<String, dynamic> map) => UserTrip(
        id: map['id'] as String,
        systemId: map['system_id'] as int,
        fromStationId: map['from_station_id'] as int,
        toStationId: map['to_station_id'] as int,
        fromStationNameEn: map['from_station_name_en'] as String,
        fromStationNameAr: map['from_station_name_ar'] as String,
        toStationNameEn: map['to_station_name_en'] as String,
        toStationNameAr: map['to_station_name_ar'] as String,
        durationMinutes: map['duration_minutes'] as int,
        transfersCount: map['transfers_count'] as int? ?? 0,
        fareEgp: (map['fare_egp'] as num?)?.toDouble(),
        linesSummaryJson: map['lines_summary_json'] as String?,
        status: map['status'] as String? ?? 'completed',
        createdAt: DateTime.parse(map['created_at'] as String),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'system_id': systemId,
        'from_station_id': fromStationId,
        'to_station_id': toStationId,
        'from_station_name_en': fromStationNameEn,
        'from_station_name_ar': fromStationNameAr,
        'to_station_name_en': toStationNameEn,
        'to_station_name_ar': toStationNameAr,
        'duration_minutes': durationMinutes,
        'transfers_count': transfersCount,
        'fare_egp': fareEgp,
        'lines_summary_json': linesSummaryJson,
        'status': status,
        'created_at': createdAt.toIso8601String(),
      };

  String fromName(String locale) =>
      locale.startsWith('ar') ? fromStationNameAr : fromStationNameEn;

  String toName(String locale) =>
      locale.startsWith('ar') ? toStationNameAr : toStationNameEn;

  bool get isActive => status == 'active';
  bool get isCompleted => status == 'completed';
  bool get isPlanned => status == 'planned';
}
