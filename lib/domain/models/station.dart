/// A physical station in the transit network.
class Station {
  final int id;
  final String nameEn;
  final String? nameAr;
  final double latitude;
  final double longitude;
  final bool isInterchange;

  const Station({
    required this.id,
    required this.nameEn,
    this.nameAr,
    required this.latitude,
    required this.longitude,
    this.isInterchange = false,
  });

  factory Station.fromMap(Map<String, dynamic> map) => Station(
        id: map['id'] as int,
        nameEn: map['name_en'] as String,
        nameAr: map['name_ar'] as String?,
        latitude: (map['latitude'] as num).toDouble(),
        longitude: (map['longitude'] as num).toDouble(),
        isInterchange: (map['is_interchange'] as int? ?? 0) == 1,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name_en': nameEn,
        'name_ar': nameAr,
        'latitude': latitude,
        'longitude': longitude,
        'is_interchange': isInterchange ? 1 : 0,
      };

  String localizedName(String locale) =>
      locale.startsWith('ar') ? (nameAr ?? nameEn) : nameEn;
}
