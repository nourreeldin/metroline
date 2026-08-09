/// A transit transportation system (e.g., Cairo Metro, Cairo LRT, East Nile Monorail).
class TransitSystem {
  final int id;
  final String nameEn;
  final String nameAr;
  final String type; // 'Metro', 'LRT', 'Monorail'
  final String status; // 'Operational', 'Trial', 'Under Construction'

  const TransitSystem({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.type,
    required this.status,
  });

  factory TransitSystem.fromMap(Map<String, dynamic> map) => TransitSystem(
        id: map['id'] as int,
        nameEn: map['name_en'] as String,
        nameAr: map['name_ar'] as String,
        type: map['type'] as String,
        status: map['status'] as String,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name_en': nameEn,
        'name_ar': nameAr,
        'type': type,
        'status': status,
      };

  String localizedName(String locale) =>
      locale.startsWith('ar') ? nameAr : nameEn;
}
