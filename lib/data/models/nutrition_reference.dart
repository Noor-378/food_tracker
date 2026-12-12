import '../../app/core/constants/app_enums.dart';

class NutritionReference {
  const NutritionReference({this.amount, this.unit, this.servingSize});

  static const NutritionReference wholePortion = NutritionReference();

  final double? amount;
  final NutritionUnit? unit;
  final double? servingSize;

  bool get hasBasis => unit != null;

  double? get effectiveAmount {
    final referenceUnit = unit;
    if (referenceUnit == null) return null;
    return amount ?? defaultAmountFor(referenceUnit);
  }

  static double defaultAmountFor(NutritionUnit unit) => unit == NutritionUnit.serving ? 1 : 100;

  @override
  bool operator ==(Object other) =>
      other is NutritionReference &&
      other.amount == amount &&
      other.unit == unit &&
      other.servingSize == servingSize;

  @override
  int get hashCode => Object.hash(amount, unit, servingSize);
}
