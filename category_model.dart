class CategoryModel {
  final String id;
  final String nameEn;
  final String nameAr;
  final int iconCode;

  const CategoryModel({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    this.iconCode = 0xe148, // Icons.folder_rounded
  });

  String localizedName(bool isArabic) {
    if (isArabic) {
      return nameAr.trim().isNotEmpty ? nameAr : nameEn;
    }
    return nameEn.trim().isNotEmpty ? nameEn : nameAr;
  }

  CategoryModel copyWith({
    String? id,
    String? nameEn,
    String? nameAr,
    int? iconCode,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      nameEn: nameEn ?? this.nameEn,
      nameAr: nameAr ?? this.nameAr,
      iconCode: iconCode ?? this.iconCode,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nameEn': nameEn,
      'nameAr': nameAr,
      'iconCode': iconCode,
    };
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id']?.toString() ?? '',
      nameEn: map['nameEn']?.toString() ?? '',
      nameAr: map['nameAr']?.toString() ?? '',
      iconCode: map['iconCode'] is int
          ? map['iconCode'] as int
          : int.tryParse(map['iconCode']?.toString() ?? '') ?? 0xe148,
    );
  }
}
