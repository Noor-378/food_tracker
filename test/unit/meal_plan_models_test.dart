import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/data/models/food_template.dart';
import 'package:food_tracker/data/models/meal_plan.dart';
import 'package:food_tracker/data/models/nutrients.dart';
import 'package:food_tracker/data/models/nutrition_reference.dart';
import 'package:food_tracker/data/models/nutrition_summary.dart';

const FoodTemplate yogurt = FoodTemplate(
  id: 7,
  title: 'Yogurt',
  reference: NutritionReference(amount: 100, unit: NutritionUnit.gram, servingSize: 150),
  perReference: Nutrients(calories: 60, protein: 10, fat: null),
  defaultQuantity: 200,
  defaultUnit: NutritionUnit.gram,
);

void main() {
  group('MealPlanItem.fromTemplate', () {
    test('snapshots the template and uses its default portion', () {
      final item = MealPlanItem.fromTemplate(yogurt, dayKey: 20261212, mealType: MealType.breakfast);
      expect(item.templateId, 7);
      expect(item.title, 'Yogurt');
      expect(item.plannedQuantity, 200);
      expect(item.plannedUnit, NutritionUnit.gram);
      expect(item.totals.calories, 120);
      expect(item.totals.protein, 20);
      expect(item.totals.fat, isNull);
      expect(item.isPlanned, isTrue);
      expect(item.reference, yogurt.reference);
    });

    test('converts servings through the serving size', () {
      final item = MealPlanItem.fromTemplate(
        yogurt,
        dayKey: 20261212,
        mealType: MealType.snack,
        quantity: 2,
        unit: NutritionUnit.serving,
      );
      expect(item.totals.calories, 180);
    });

    test('without any quantity counts one reference amount', () {
      const plain = FoodTemplate(
        title: 'Soup',
        reference: NutritionReference(amount: 1, unit: NutritionUnit.serving),
        perReference: Nutrients(calories: 250),
      );
      final item = MealPlanItem.fromTemplate(plain, dayKey: 20261212, mealType: MealType.lunch);
      expect(item.plannedQuantity, isNull);
      expect(item.plannedUnit, isNull);
      expect(item.totals.calories, 250);
    });

    test('an incompatible unit leaves nutrition unknown instead of zero', () {
      const noServing = FoodTemplate(
        title: 'Rice',
        reference: NutritionReference(amount: 100, unit: NutritionUnit.gram),
        perReference: Nutrients(calories: 130),
      );
      final item = MealPlanItem.fromTemplate(
        noServing,
        dayKey: 20261212,
        mealType: MealType.dinner,
        quantity: 1,
        unit: NutritionUnit.serving,
      );
      expect(item.totals.calories, isNull);
    });
  });

  group('MealPlanItem', () {
    final item = MealPlanItem.fromTemplate(yogurt, dayKey: 20261212, mealType: MealType.breakfast);

    test('withPortion recalculates from the snapshot', () {
      final changed = item.withPortion(quantity: 50, unit: NutritionUnit.gram, mealType: MealType.snack);
      expect(changed.totals.calories, 30);
      expect(changed.mealType, MealType.snack);
      expect(changed.templateId, 7);
      final cleared = item.withPortion(quantity: null, unit: NutritionUnit.gram);
      expect(cleared.plannedUnit, isNull);
      expect(cleared.totals.calories, 60);
    });

    test('copyForDay creates a fresh planned item on the target day', () {
      const consumed = MealPlanItem(
        id: 3,
        dayKey: 20261210,
        mealType: MealType.lunch,
        title: 'Salad',
        totals: Nutrients(calories: 200),
        status: MealPlanItemStatus.consumed,
        consumedEntryId: 12,
        sortOrder: 4,
      );
      final copy = consumed.copyForDay(20261220);
      expect(copy.id, isNull);
      expect(copy.dayKey, 20261220);
      expect(copy.isPlanned, isTrue);
      expect(copy.consumedEntryId, isNull);
      expect(copy.totals.calories, 200);
      expect(copy.sortOrder, 4);
    });

    test('a consumed item without an entry reports the missing entry', () {
      const missing = MealPlanItem(
        dayKey: 20261210,
        mealType: MealType.lunch,
        title: 'Salad',
        status: MealPlanItemStatus.consumed,
      );
      expect(missing.isConsumed, isTrue);
      expect(missing.isEntryMissing, isTrue);
      expect(item.isEntryMissing, isFalse);
    });
  });

  group('PlanConsumption', () {
    final now = DateTime(2026, 12, 11, 13, 30);

    test('today logs at the current time', () {
      expect(PlanConsumption.consumedAtFor(dayKey: 20261211, mealType: MealType.dinner, now: now), now);
    });

    test('a past day logs at the meal default hour on that day', () {
      expect(
        PlanConsumption.consumedAtFor(dayKey: 20261209, mealType: MealType.dinner, now: now),
        DateTime(2026, 12, 9, 19),
      );
      expect(
        PlanConsumption.consumedAtFor(dayKey: 20261209, mealType: MealType.breakfast, now: now),
        DateTime(2026, 12, 9, 8),
      );
    });

    test('a future day cannot be logged', () {
      expect(PlanConsumption.consumedAtFor(dayKey: 20261212, mealType: MealType.lunch, now: now), isNull);
    });

    test('meal default hours are in daily order', () {
      expect(MealType.breakfast.defaultHour, lessThan(MealType.lunch.defaultHour));
      expect(MealType.lunch.defaultHour, lessThan(MealType.snack.defaultHour));
      expect(MealType.snack.defaultHour, lessThan(MealType.dinner.defaultHour));
    });
  });

  test('PlanDayOverview counts consumed items and empty days', () {
    const overview = PlanDayOverview(
      dayKey: 20261211,
      itemCount: 5,
      plannedCount: 2,
      calories: NutrientTotal(sum: 900, knownCount: 4, entryCount: 5),
    );
    expect(overview.consumedCount, 3);
    expect(overview.isEmpty, isFalse);
    const empty = PlanDayOverview.empty(20261211);
    expect(empty.isEmpty, isTrue);
    expect(empty.calories.value, isNull);
  });
}
