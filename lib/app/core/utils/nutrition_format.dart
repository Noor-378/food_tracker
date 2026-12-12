import 'package:get/get.dart';

import '../../../data/models/nutrients.dart';
import '../../../data/models/nutrition_reference.dart';
import '../constants/app_enums.dart';
import 'app_formatters.dart';

abstract final class NutritionFormat {
  static String value(NutrientKey key, double? amount) {
    if (amount == null) return 'value_missing'.tr;
    final decimals = key == NutrientKey.calories ? 0 : 1;
    return '${AppFormatters.number(amount, maxDecimals: decimals)} ${key.unitKey.tr}';
  }

  static String calories(double? amount) => value(NutrientKey.calories, amount);

  static String quantity(double amount, NutritionUnit unit) =>
      '${AppFormatters.number(amount, maxDecimals: 2)} ${unit.labelKey.tr}';

  static String referenceBasis(NutritionReference reference) {
    final unit = reference.unit;
    if (unit == null) return 'reference_whole_portion'.tr;
    return 'reference_per'.trParams({'amount': quantity(reference.effectiveAmount!, unit)});
  }

  static String mealTypeLabel(MealType? mealType) =>
      mealType == null ? 'meal_type_none'.tr : mealType.labelKey.tr;
}
