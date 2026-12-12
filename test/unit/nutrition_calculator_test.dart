import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/core/services/nutrition_calculator.dart';
import 'package:food_tracker/data/models/nutrients.dart';
import 'package:food_tracker/data/models/nutrition_reference.dart';

void main() {
  const per100g = NutritionReference(amount: 100, unit: NutritionUnit.gram);
  const per100gWithServing = NutritionReference(amount: 100, unit: NutritionUnit.gram, servingSize: 40);
  const perServing = NutritionReference(unit: NutritionUnit.serving);
  const perServingWithGrams = NutritionReference(amount: 1, unit: NutritionUnit.serving, servingSize: 250);
  const per100ml = NutritionReference(unit: NutritionUnit.milliliter);

  group('portionFactor', () {
    test('no quantity means one reference portion', () {
      expect(NutritionCalculator.portionFactor(reference: per100g), 1);
      expect(NutritionCalculator.portionFactor(reference: NutritionReference.wholePortion), 1);
    });

    test('values without a basis describe the whole portion', () {
      expect(
        NutritionCalculator.portionFactor(reference: NutritionReference.wholePortion, quantity: 3),
        1,
      );
    });

    test('scales by grams against a per 100 g basis', () {
      expect(NutritionCalculator.portionFactor(reference: per100g, quantity: 150), 1.5);
      expect(NutritionCalculator.portionFactor(reference: per100g, quantity: 50, unit: NutritionUnit.gram), 0.5);
    });

    test('supports a custom reference amount instead of assuming 100 g', () {
      const per30g = NutritionReference(amount: 30, unit: NutritionUnit.gram);
      expect(NutritionCalculator.portionFactor(reference: per30g, quantity: 45), 1.5);
    });

    test('defaults the reference amount to 100 for g and ml and 1 for servings', () {
      expect(NutritionCalculator.portionFactor(reference: per100ml, quantity: 250), 2.5);
      expect(NutritionCalculator.portionFactor(reference: perServing, quantity: 2), 2);
    });

    test('converts servings to grams when a serving size is known', () {
      expect(
        NutritionCalculator.portionFactor(reference: per100gWithServing, quantity: 2, unit: NutritionUnit.serving),
        0.8,
      );
    });

    test('converts grams to servings when a serving size is known', () {
      expect(
        NutritionCalculator.portionFactor(reference: perServingWithGrams, quantity: 125, unit: NutritionUnit.gram),
        0.5,
      );
    });

    test('returns null when units cannot be converted', () {
      expect(NutritionCalculator.portionFactor(reference: per100g, quantity: 2, unit: NutritionUnit.serving), isNull);
      expect(
        NutritionCalculator.portionFactor(reference: per100ml, quantity: 200, unit: NutritionUnit.gram),
        isNull,
      );
      expect(
        NutritionCalculator.portionFactor(reference: perServing, quantity: 100, unit: NutritionUnit.gram),
        isNull,
      );
    });

    test('returns null for invalid quantities or reference amounts', () {
      expect(NutritionCalculator.portionFactor(reference: per100g, quantity: 0), isNull);
      expect(NutritionCalculator.portionFactor(reference: per100g, quantity: -5), isNull);
      expect(NutritionCalculator.portionFactor(reference: per100g, quantity: double.nan), isNull);
      const zeroReference = NutritionReference(amount: 0, unit: NutritionUnit.gram);
      expect(NutritionCalculator.portionFactor(reference: zeroReference, quantity: 10), isNull);
    });
  });

  group('consumedTotals', () {
    test('scales known values and keeps unknown values unknown', () {
      final totals = NutritionCalculator.consumedTotals(
        reference: per100g,
        perReference: const Nutrients(calories: 200, protein: 10, fat: 0),
        quantity: 150,
      );
      expect(totals.calories, 300);
      expect(totals.protein, 15);
      expect(totals.fat, 0);
      expect(totals.carbs, isNull);
      expect(totals.sodium, isNull);
    });

    test('incompatible units produce no values instead of invented ones', () {
      final totals = NutritionCalculator.consumedTotals(
        reference: per100g,
        perReference: const Nutrients(calories: 200),
        quantity: 2,
        unit: NutritionUnit.serving,
      );
      expect(totals.isEmpty, isTrue);
    });

    test('rounds to two decimals', () {
      final totals = NutritionCalculator.consumedTotals(
        reference: per100g,
        perReference: const Nutrients(protein: 3.333),
        quantity: 33,
      );
      expect(totals.protein, 1.1);
    });
  });

  group('compatibleUnits', () {
    test('without a basis every unit is allowed', () {
      expect(NutritionCalculator.compatibleUnits(NutritionReference.wholePortion), NutritionUnit.values);
    });

    test('a serving size unlocks the matching conversion', () {
      expect(NutritionCalculator.compatibleUnits(per100g), [NutritionUnit.gram]);
      expect(
        NutritionCalculator.compatibleUnits(per100gWithServing),
        [NutritionUnit.gram, NutritionUnit.serving],
      );
      expect(NutritionCalculator.compatibleUnits(perServing), [NutritionUnit.serving]);
      expect(
        NutritionCalculator.compatibleUnits(perServingWithGrams),
        [NutritionUnit.serving, NutritionUnit.gram],
      );
      expect(NutritionCalculator.compatibleUnits(per100ml), [NutritionUnit.milliliter]);
    });

    test('isUnitCompatible treats a missing unit as compatible', () {
      expect(NutritionCalculator.isUnitCompatible(per100g, null), isTrue);
      expect(NutritionCalculator.isUnitCompatible(per100g, NutritionUnit.milliliter), isFalse);
    });
  });

  group('percentOf', () {
    test('calculates achievement against a positive target', () {
      expect(NutritionCalculator.percentOf(1500, 2000), 75);
      expect(NutritionCalculator.percentOf(2500, 2000), 125);
    });

    test('returns null instead of dividing by zero or guessing', () {
      expect(NutritionCalculator.percentOf(100, 0), isNull);
      expect(NutritionCalculator.percentOf(100, null), isNull);
      expect(NutritionCalculator.percentOf(null, 2000), isNull);
    });
  });
}
