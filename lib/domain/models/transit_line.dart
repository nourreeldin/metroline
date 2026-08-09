/// A specific line within a transit system (e.g., Metro Line 3, Admin Capital LRT).
class TransitLine {
  final int id;
  final int systemId;
  final String nameEn;
  final String nameAr;
  final String colorHex;
  final String status;
  final double? totalLengthKm;

  const TransitLine({
    required this.id,
    required this.systemId,
    required this.nameEn,
    required this.nameAr,
    required this.colorHex,
    required this.status,
    this.totalLengthKm,
  });

  factory TransitLine.fromMap(Map<String, dynamic> map) => TransitLine(
        id: map['id'] as int,
        systemId: map['system_id'] as int,
        nameEn: map['name_en'] as String,
        nameAr: map['name_ar'] as String,
        colorHex: map['color_hex'] as String,
        status: map['status'] as String,
        totalLengthKm: (map['total_length_km'] as num?)?.toDouble(),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'system_id': systemId,
        'name_en': nameEn,
        'name_ar': nameAr,
        'color_hex': colorHex,
        'status': status,
        'total_length_km': totalLengthKm,
      };

  String localizedName(String locale) =>
      locale.startsWith('ar') ? nameAr : nameEn;
}
