/// Zone-based fare tier for a transit system.
///
/// Matches the `fares` table: a fare applies when the number of stations
/// travelled is at most [maxStations].
class Fare {
  final int id;
  final int systemId;
  final int maxStations;
  final double priceEgp;

  const Fare({
    required this.id,
    required this.systemId,
    required this.maxStations,
    required this.priceEgp,
  });

  factory Fare.fromMap(Map<String, dynamic> map) => Fare(
        id: map['id'] as int,
        systemId: map['system_id'] as int,
        maxStations: map['max_stations'] as int,
        priceEgp: (map['price_egp'] as num).toDouble(),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'system_id': systemId,
        'max_stations': maxStations,
        'price_egp': priceEgp,
      };
}
