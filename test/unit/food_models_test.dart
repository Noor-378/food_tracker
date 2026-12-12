import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/data/local/food_mappers.dart';
import 'package:food_tracker/data/models/food_category.dart';
import 'package:food_tracker/data/models/food_entry.dart';
import 'package:food_tracker/data/models/food_template.dart';
import 'package:food_tracker/data/models/nutrients.dart';
import 'package:food_tracker/data/models/nutrition_reference.dart';
import 'package:food_tracker/data/models/nutrition_summary.dart';

void main() {
  group('Nutrients', () {
    test('defaults to every value unknown', () {
      expect(Nutrients.empty.isEmpty, isTrue);
      expect(Nutrients.empty.knownCount, 0);
      for (final key in NutrientKey.values) {
        expect(Nutrients.empty[key], isNull);
      }
    });

    test('indexing returns each field', () {
      const nutrients = Nutrients(calories: 1, protein: 2, carbs: 3, fat: 4, fiber: 5, sugar: 6, sodium: 7, cholesterol: 8);
      expect(NutrientKey.values.map((key) => nutrients[key]), [1, 2, 3, 4, 5, 6, 7, 8]);
      expect(Nutrients.fromMap({for (final key in NutrientKey.values) key: nutrients[key]}), nutrients);
    });

    test('scaling keeps unknown values unknown and zero as zero', () {
      final scaled = const Nutrients(calories: 100, fat: 0).scale(2.5);
      expect(scaled.calories, 250);
      expect(scaled.fat, 0);
      expect(scaled.protein, isNull);
      expect(scaled.knownCount, 2);
    });

    test('equality compares all values', () {
      expect(const Nutrients(calories: 1), const Nutrients(calories: 1));
      expect(const Nutrients(calories: 1), isNot(const Nutrients(calories: 1, protein: 0)));
      expect(const Nutrients(calories: 1).hashCode, const Nutrients(calories: 1).hashCode);
    });
  });

  group('NutritionSummary', () {
    test('sums known values and counts how many were known', () {
      final summary = NutritionSummary.fromNutrients(const [
        Nutrients(calories: 100, protein: 10),
        Nutrients(calories: 250),
        Nutrients(),
      ]);
      expect(summary.entryCount, 3);
      expect(summary[NutrientKey.calories].sum, 350);
      expect(summary[NutrientKey.calories].knownCount, 2);
      expect(summary[NutrientKey.calories].missingCount, 1);
      expect(summary[NutrientKey.calories].isComplete, isFalse);
      expect(summary[NutrientKey.protein].value, 10);
    });

    test('a nutrient never recorded has no value rather than zero', () {
      final summary = NutritionSummary.fromNutrients(const [Nutrients(calories: 100)]);
      expect(summary[NutrientKey.fiber].hasData, isFalse);
      expect(summary[NutrientKey.fiber].value, isNull);
    });

    test('a recorded zero is complete data', () {
      final summary = NutritionSummary.fromNutrients(const [Nutrients(fat: 0), Nutrients(fat: 0)]);
      expect(summary[NutrientKey.fat].value, 0);
      expect(summary[NutrientKey.fat].isComplete, isTrue);
    });

    test('empty input produces an empty summary', () {
      final summary = NutritionSummary.fromNutrients(const []);
      expect(summary.isEmpty, isTrue);
      expect(summary[NutrientKey.calories].isComplete, isFalse);
      expect(NutritionSummary.empty[NutrientKey.calories], same(NutrientTotal.none));
    });
  });

  group('NutritionReference', () {
    test('effective amount defaults depend on the unit', () {
      expect(NutritionReference.wholePortion.effectiveAmount, isNull);
      expect(const NutritionReference(unit: NutritionUnit.gram).effectiveAmount, 100);
      expect(const NutritionReference(unit: NutritionUnit.serving).effectiveAmount, 1);
      expect(const NutritionReference(amount: 30, unit: NutritionUnit.gram).effectiveAmount, 30);
      expect(NutritionReference.wholePortion.hasBasis, isFalse);
    });
  });

  group('FoodEntry', () {
    test('derives the day key from the local consumption time', () {
      final entry = FoodEntry(title: 'Tea', consumedAt: DateTime(2026, 3, 1, 23, 59));
      expect(entry.dayKey, 20260301);
      expect(entry.totals.isEmpty, isTrue);
      expect(entry.reference.hasBasis, isFalse);
    });

    test('copyWith with a new time recalculates the day key', () {
      final entry = FoodEntry(id: 3, title: 'Tea', consumedAt: DateTime(2026, 3, 1, 8));
      final moved = entry.copyWith(consumedAt: DateTime(2026, 3, 5, 9));
      expect(moved.dayKey, 20260305);
      expect(moved.id, 3);
      expect(entry.copyWith(templateId: 9).dayKey, 20260301);
    });

    test('withoutId drops identity and timestamps but keeps content', () {
      final entry = FoodEntry(
        id: 5,
        title: 'Soup',
        consumedAt: DateTime(2026, 1, 1),
        totals: const Nutrients(calories: 90),
        createdAt: DateTime(2026, 1, 1),
      );
      final copy = entry.withoutId();
      expect(copy.id, isNull);
      expect(copy.createdAt, isNull);
      expect(copy.title, 'Soup');
      expect(copy.totals, entry.totals);
    });
  });

  group('FoodCategory and FoodTemplate', () {
    test('category names follow the language', () {
      const category = FoodCategory(nameEn: 'Fruits', nameAr: 'فواكه');
      expect(category.localizedName('ar'), 'فواكه');
      expect(category.localizedName('en'), 'Fruits');
      expect(category.copyWith(nameEn: 'Fruit').nameEn, 'Fruit');
      expect(category, const FoodCategory(nameEn: 'Fruits', nameAr: 'فواكه'));
    });

    test('templateFromEntry copies content without ids', () {
      final entry = FoodEntry(
        id: 4,
        title: 'Rice',
        consumedAt: DateTime(2026, 1, 1),
        reference: const NutritionReference(unit: NutritionUnit.gram),
        perReference: const Nutrients(calories: 130),
        consumedQuantity: 200,
        consumedUnit: NutritionUnit.gram,
        mealType: MealType.lunch,
      );
      final template = templateFromEntry(entry, isFavorite: true);
      expect(template.id, isNull);
      expect(template.isFavorite, isTrue);
      expect(template.defaultQuantity, 200);
      expect(template.perReference.calories, 130);
      expect(template.mealType, MealType.lunch);
    });

    test('template copyWith updates favorite and ingredients', () {
      const template = FoodTemplate(title: 'Salad');
      final updated = template.copyWith(
        isFavorite: true,
        ingredients: const [TemplateIngredient(name: 'Lettuce')],
      );
      expect(updated.isFavorite, isTrue);
      expect(updated.ingredients.single, const TemplateIngredient(name: 'Lettuce'));
    });
  });

  group('mapper helpers', () {
    test('LIKE patterns escape wildcards', () {
      expect(escapeLikePattern('50%_off'), r'50\%\_off');
      expect(escapeLikePattern(r'a\b'), r'a\\b');
    });

    test('epoch conversion round trips through UTC', () {
      final local = DateTime(2026, 6, 15, 10, 30);
      expect(fromEpochMillis(toEpochMillis(local)), local);
      expect(fromNullableEpochMillis(null), isNull);
    });
  });
}
