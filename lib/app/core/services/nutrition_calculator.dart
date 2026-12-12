import '../../../data/models/nutrients.dart';
import '../../../data/models/nutrition_reference.dart';
import '../constants/app_enums.dart';

abstract final class NutritionCalculator {
  static double? portionFactor({
    required NutritionReference reference,
    double? quantity,
    NutritionUnit? unit,
  }) {
    if (quantity == null) return 1;
    if (quantity <= 0 || quantity.isNaN || quantity.isInfinite) return null;
    final referenceUnit = reference.unit;
    if (referenceUnit == null) return 1;
    final referenceAmount = reference.effectiveAmount!;
    if (referenceAmount <= 0) return null;
    final consumedUnit = unit ?? referenceUnit;
    if (consumedUnit == referenceUnit) return quantity / referenceAmount;
    final servingSize = reference.servingSize;
    if (servingSize == null || servingSize <= 0) return null;
    if (referenceUnit != NutritionUnit.serving && consumedUnit == NutritionUnit.serving) {
      return quantity * servingSize / referenceAmount;
    }
    if (referenceUnit == NutritionUnit.serving && consumedUnit == NutritionUnit.gram) {
      return quantity / servingSize / referenceAmount;
    }
    return null;
  }

  static Nutrients consumedTotals({
    required NutritionReference reference,
    required Nutrients perReference,
    double? quantity,
    NutritionUnit? unit,
  }) {
    final factor = portionFactor(reference: reference, quantity: quantity, unit: unit);
    if (factor == null) return Nutrients.empty;
    return perReference.scale(factor);
  }

  static List<NutritionUnit> compatibleUnits(NutritionReference reference) {
    final referenceUnit = reference.unit;
    if (referenceUnit == null) return NutritionUnit.values;
    final hasServingSize = (reference.servingSize ?? 0) > 0;
    return switch (referenceUnit) {
      NutritionUnit.gram => [NutritionUnit.gram, if (hasServingSize) NutritionUnit.serving],
      NutritionUnit.milliliter => [NutritionUnit.milliliter, if (hasServingSize) NutritionUnit.serving],
      NutritionUnit.serving => [NutritionUnit.serving, if (hasServingSize) NutritionUnit.gram],
    };
  }

  static bool isUnitCompatible(NutritionReference reference, NutritionUnit? unit) =>
      unit == null || compatibleUnits(reference).contains(unit);

  static double? percentOf(double? consumed, double? target) {
    if (consumed == null || target == null || target <= 0) return null;
    return consumed / target * 100;
  }
}
