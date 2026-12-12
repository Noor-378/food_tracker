import '../constants/app_enums.dart';

abstract final class UnitConverter {
  static const double poundsPerKilogram = 2.2046226218;
  static const double centimetersPerInch = 2.54;

  static double kilogramsTo(double kilograms, WeightUnit unit) => switch (unit) {
        WeightUnit.kilogram => kilograms,
        WeightUnit.pound => kilograms * poundsPerKilogram,
      };

  static double toKilograms(double value, WeightUnit unit) => switch (unit) {
        WeightUnit.kilogram => value,
        WeightUnit.pound => value / poundsPerKilogram,
      };

  static double centimetersTo(double centimeters, LengthUnit unit) => switch (unit) {
        LengthUnit.centimeter => centimeters,
        LengthUnit.inch => centimeters / centimetersPerInch,
      };

  static double toCentimeters(double value, LengthUnit unit) => switch (unit) {
        LengthUnit.centimeter => value,
        LengthUnit.inch => value * centimetersPerInch,
      };

  static double round(double value, {int decimals = 1}) {
    final factor = switch (decimals) {
      0 => 1,
      1 => 10,
      2 => 100,
      _ => 1000,
    };
    return (value * factor).roundToDouble() / factor;
  }
}

class BmiResult {
  const BmiResult(this.value, this.category);

  final double value;
  final BmiCategory category;
}

abstract final class BodyMetrics {
  static const double minHeightCm = 50;
  static const double maxHeightCm = 272;
  static const double minWeightKg = 2;
  static const double maxWeightKg = 635;

  static BmiResult? bmi({double? weightKg, double? heightCm}) {
    if (weightKg == null || heightCm == null || weightKg <= 0 || heightCm <= 0) return null;
    final meters = heightCm / 100;
    final value = UnitConverter.round(weightKg / (meters * meters));
    return BmiResult(value, categoryFor(value));
  }

  static BmiCategory categoryFor(double bmi) {
    if (bmi < 18.5) return BmiCategory.underweight;
    if (bmi < 25) return BmiCategory.normal;
    if (bmi < 30) return BmiCategory.overweight;
    return BmiCategory.obese;
  }
}
