class FoodCategory {
  const FoodCategory({
    this.id,
    required this.nameEn,
    required this.nameAr,
    this.iconKey,
    this.colorValue,
    this.sortOrder = 0,
    this.isDefault = false,
  });

  final int? id;
  final String nameEn;
  final String nameAr;
  final String? iconKey;
  final int? colorValue;
  final int sortOrder;
  final bool isDefault;

  String localizedName(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;

  FoodCategory copyWith({
    int? id,
    String? nameEn,
    String? nameAr,
    String? iconKey,
    int? colorValue,
    int? sortOrder,
  }) =>
      FoodCategory(
        id: id ?? this.id,
        nameEn: nameEn ?? this.nameEn,
        nameAr: nameAr ?? this.nameAr,
        iconKey: iconKey ?? this.iconKey,
        colorValue: colorValue ?? this.colorValue,
        sortOrder: sortOrder ?? this.sortOrder,
        isDefault: isDefault,
      );

  @override
  bool operator ==(Object other) =>
      other is FoodCategory &&
      other.id == id &&
      other.nameEn == nameEn &&
      other.nameAr == nameAr &&
      other.iconKey == iconKey &&
      other.colorValue == colorValue &&
      other.sortOrder == sortOrder &&
      other.isDefault == isDefault;

  @override
  int get hashCode => Object.hash(id, nameEn, nameAr, iconKey, colorValue, sortOrder, isDefault);
}
