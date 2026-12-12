import '../../app/core/constants/app_enums.dart';
import '../../app/core/services/nutrition_calculator.dart';
import '../../app/core/utils/day_key.dart';
import 'food_template.dart';
import 'nutrients.dart';
import 'nutrition_reference.dart';
import 'nutrition_summary.dart';

class MealPlanItem {
  const MealPlanItem({
    this.id,
    required this.dayKey,
    this.templateId,
    required this.mealType,
    required this.title,
    this.plannedQuantity,
    this.plannedUnit,
    this.reference = NutritionReference.wholePortion,
    this.perReference = Nutrients.empty,
    this.totals = Nutrients.empty,
    this.status = MealPlanItemStatus.planned,
    this.consumedEntryId,
    this.sortOrder = 0,
  });

  factory MealPlanItem.fromTemplate(
    FoodTemplate template, {
    required int dayKey,
    required MealType mealType,
    double? quantity,
    NutritionUnit? unit,
  }) {
    final plannedQuantity = quantity ?? template.defaultQuantity;
    final plannedUnit = plannedQuantity == null ? null : (unit ?? template.defaultUnit ?? template.reference.unit);
    return MealPlanItem(
      dayKey: dayKey,
      templateId: template.id,
      mealType: mealType,
      title: template.title,
      plannedQuantity: plannedQuantity,
      plannedUnit: plannedUnit,
      reference: template.reference,
      perReference: template.perReference,
      totals: NutritionCalculator.consumedTotals(
        reference: template.reference,
        perReference: template.perReference,
        quantity: plannedQuantity,
        unit: plannedUnit,
      ),
    );
  }

  final int? id;
  final int dayKey;
  final int? templateId;
  final MealType mealType;
  final String title;
  final double? plannedQuantity;
  final NutritionUnit? plannedUnit;
  final NutritionReference reference;
  final Nutrients perReference;
  final Nutrients totals;
  final MealPlanItemStatus status;
  final int? consumedEntryId;
  final int sortOrder;

  bool get isPlanned => status == MealPlanItemStatus.planned;

  bool get isConsumed => status == MealPlanItemStatus.consumed;

  bool get isEntryMissing => isConsumed && consumedEntryId == null;

  MealPlanItem withPortion({double? quantity, NutritionUnit? unit, MealType? mealType}) => MealPlanItem(
        id: id,
        dayKey: dayKey,
        templateId: templateId,
        mealType: mealType ?? this.mealType,
        title: title,
        plannedQuantity: quantity,
        plannedUnit: quantity == null ? null : unit,
        reference: reference,
        perReference: perReference,
        totals: NutritionCalculator.consumedTotals(
          reference: reference,
          perReference: perReference,
          quantity: quantity,
          unit: unit,
        ),
        status: status,
        consumedEntryId: consumedEntryId,
        sortOrder: sortOrder,
      );

  MealPlanItem copyForDay(int targetDayKey) => MealPlanItem(
        dayKey: targetDayKey,
        templateId: templateId,
        mealType: mealType,
        title: title,
        plannedQuantity: plannedQuantity,
        plannedUnit: plannedUnit,
        reference: reference,
        perReference: perReference,
        totals: totals,
        sortOrder: sortOrder,
      );
}

class PlanDayOverview {
  const PlanDayOverview({
    required this.dayKey,
    required this.itemCount,
    required this.plannedCount,
    required this.calories,
  });

  const PlanDayOverview.empty(this.dayKey)
      : itemCount = 0,
        plannedCount = 0,
        calories = NutrientTotal.none;

  final int dayKey;
  final int itemCount;
  final int plannedCount;
  final NutrientTotal calories;

  int get consumedCount => itemCount - plannedCount;

  bool get isEmpty => itemCount == 0;
}

abstract final class PlanConsumption {
  static DateTime? consumedAtFor({required int dayKey, required MealType mealType, required DateTime now}) {
    final today = DayKey.fromDate(now);
    if (dayKey > today) return null;
    if (dayKey == today) return now;
    final day = DayKey.toDate(dayKey);
    return DateTime(day.year, day.month, day.day, mealType.defaultHour);
  }
}
