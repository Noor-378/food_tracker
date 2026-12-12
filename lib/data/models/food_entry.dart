import '../../app/core/constants/app_enums.dart';
import '../../app/core/utils/day_key.dart';
import 'nutrients.dart';
import 'nutrition_reference.dart';

class FoodEntry {
  FoodEntry({
    this.id,
    required this.title,
    this.description,
    this.imagePath,
    this.categoryId,
    this.templateId,
    this.mealType,
    required this.consumedAt,
    int? dayKey,
    this.reference = NutritionReference.wholePortion,
    this.perReference = Nutrients.empty,
    this.consumedQuantity,
    this.consumedUnit,
    this.portionDescription,
    this.totals = Nutrients.empty,
    this.notes,
    this.createdAt,
    this.updatedAt,
  }) : dayKey = dayKey ?? DayKey.fromDate(consumedAt);

  final int? id;
  final String title;
  final String? description;
  final String? imagePath;
  final int? categoryId;
  final int? templateId;
  final MealType? mealType;
  final DateTime consumedAt;
  final int dayKey;
  final NutritionReference reference;
  final Nutrients perReference;
  final double? consumedQuantity;
  final NutritionUnit? consumedUnit;
  final String? portionDescription;
  final Nutrients totals;
  final String? notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  FoodEntry copyWith({
    int? id,
    DateTime? consumedAt,
    int? templateId,
    int? categoryId,
    MealType? mealType,
  }) {
    final newConsumedAt = consumedAt ?? this.consumedAt;
    return FoodEntry(
      id: id ?? this.id,
      title: title,
      description: description,
      imagePath: imagePath,
      categoryId: categoryId ?? this.categoryId,
      templateId: templateId ?? this.templateId,
      mealType: mealType ?? this.mealType,
      consumedAt: newConsumedAt,
      dayKey: consumedAt == null ? dayKey : DayKey.fromDate(newConsumedAt),
      reference: reference,
      perReference: perReference,
      consumedQuantity: consumedQuantity,
      consumedUnit: consumedUnit,
      portionDescription: portionDescription,
      totals: totals,
      notes: notes,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  FoodEntry withoutId() => FoodEntry(
        title: title,
        description: description,
        imagePath: imagePath,
        categoryId: categoryId,
        templateId: templateId,
        mealType: mealType,
        consumedAt: consumedAt,
        dayKey: dayKey,
        reference: reference,
        perReference: perReference,
        consumedQuantity: consumedQuantity,
        consumedUnit: consumedUnit,
        portionDescription: portionDescription,
        totals: totals,
        notes: notes,
      );
}
