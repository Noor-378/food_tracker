class DefaultCategory {
  const DefaultCategory({
    required this.iconKey,
    required this.nameEn,
    required this.nameAr,
    required this.colorValue,
  });

  final String iconKey;
  final String nameEn;
  final String nameAr;
  final int colorValue;
}

abstract final class DefaultCategories {
  static const List<DefaultCategory> all = [
    DefaultCategory(iconKey: 'fast_food', nameEn: 'Fast Food', nameAr: 'وجبات سريعة', colorValue: 0xFFE57373),
    DefaultCategory(iconKey: 'homemade', nameEn: 'Homemade', nameAr: 'طبخ منزلي', colorValue: 0xFF81C784),
    DefaultCategory(iconKey: 'sweets', nameEn: 'Sweets', nameAr: 'حلويات', colorValue: 0xFFF06292),
    DefaultCategory(iconKey: 'fruits', nameEn: 'Fruits', nameAr: 'فواكه', colorValue: 0xFFFFB74D),
    DefaultCategory(iconKey: 'vegetables', nameEn: 'Vegetables', nameAr: 'خضروات', colorValue: 0xFF4DB6AC),
    DefaultCategory(iconKey: 'drinks', nameEn: 'Drinks', nameAr: 'مشروبات', colorValue: 0xFF64B5F6),
    DefaultCategory(iconKey: 'snacks', nameEn: 'Snacks', nameAr: 'وجبات خفيفة', colorValue: 0xFFBA68C8),
    DefaultCategory(iconKey: 'other', nameEn: 'Other', nameAr: 'أخرى', colorValue: 0xFF90A4AE),
  ];
}
