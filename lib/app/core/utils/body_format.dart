import 'package:get/get.dart';

import '../constants/app_enums.dart';
import '../services/unit_converter.dart';
import 'app_formatters.dart';

enum ChartRange {
  week(7),
  month(30),
  quarter(90),
  year(365);

  const ChartRange(this.days);

  final int days;

  String get labelKey => 'range_$name';
}

abstract final class BodyFormat {
  static String weight(double? kilograms, WeightUnit unit) {
    if (kilograms == null) return 'value_missing'.tr;
    return '${AppFormatters.number(UnitConverter.kilogramsTo(kilograms, unit), maxDecimals: 1)} ${unit.labelKey.tr}';
  }

  static String weightChange(double? kilograms, WeightUnit unit) {
    if (kilograms == null) return '—';
    final converted = UnitConverter.round(UnitConverter.kilogramsTo(kilograms, unit));
    final sign = converted > 0 ? '+' : '';
    return '$sign${AppFormatters.number(converted, maxDecimals: 1)} ${unit.labelKey.tr}';
  }

  static String length(double? centimeters, LengthUnit unit) {
    if (centimeters == null) return 'value_missing'.tr;
    return '${AppFormatters.number(UnitConverter.centimetersTo(centimeters, unit), maxDecimals: 1)} ${unit.labelKey.tr}';
  }

  static String lengthChange(double? centimeters, LengthUnit unit) {
    if (centimeters == null) return '—';
    final converted = UnitConverter.round(UnitConverter.centimetersTo(centimeters, unit));
    final sign = converted > 0 ? '+' : '';
    return '$sign${AppFormatters.number(converted, maxDecimals: 1)} ${unit.labelKey.tr}';
  }

  static String editableNumber(double value) {
    final rounded = UnitConverter.round(value);
    return rounded == rounded.roundToDouble() ? '${rounded.toInt()}' : '$rounded';
  }
}
