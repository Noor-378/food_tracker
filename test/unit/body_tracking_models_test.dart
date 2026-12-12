import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/core/services/unit_converter.dart';
import 'package:food_tracker/app/core/utils/body_format.dart';
import 'package:food_tracker/app/localization/app_translations.dart';
import 'package:food_tracker/data/models/body_tracking.dart';
import 'package:get/get.dart';

WeightLog weight(int id, double kilograms, DateTime at) => WeightLog.at(id: id, weightKg: kilograms, loggedAt: at);

void main() {
  setUpAll(() {
    Get.addTranslations(AppTranslations().keys);
    Get.locale = const Locale('en', 'US');
  });

  group('UnitConverter', () {
    test('converts weight both ways', () {
      expect(UnitConverter.kilogramsTo(10, WeightUnit.kilogram), 10);
      expect(UnitConverter.kilogramsTo(1, WeightUnit.pound), closeTo(2.2046, 0.0001));
      expect(UnitConverter.toKilograms(220.46226218, WeightUnit.pound), closeTo(100, 0.000001));
      expect(UnitConverter.toKilograms(80, WeightUnit.kilogram), 80);
    });

    test('converts length both ways', () {
      expect(UnitConverter.centimetersTo(2.54, LengthUnit.inch), closeTo(1, 0.000001));
      expect(UnitConverter.toCentimeters(10, LengthUnit.inch), closeTo(25.4, 0.000001));
      expect(UnitConverter.centimetersTo(90, LengthUnit.centimeter), 90);
      expect(UnitConverter.toCentimeters(90, LengthUnit.centimeter), 90);
    });

    test('round trips stay stable after rounding', () {
      for (final value in [45.5, 72.3, 118.9]) {
        final pounds = UnitConverter.kilogramsTo(value, WeightUnit.pound);
        expect(UnitConverter.round(UnitConverter.toKilograms(pounds, WeightUnit.pound)), value);
      }
    });

    test('rounds to the requested decimals', () {
      expect(UnitConverter.round(1.26), 1.3);
      expect(UnitConverter.round(1.26, decimals: 0), 1);
      expect(UnitConverter.round(1.256, decimals: 2), 1.26);
      expect(UnitConverter.round(1.2345, decimals: 3), 1.235);
    });
  });

  group('BodyMetrics', () {
    test('calculates BMI from kilograms and centimeters', () {
      final result = BodyMetrics.bmi(weightKg: 70, heightCm: 175)!;
      expect(result.value, 22.9);
      expect(result.category, BmiCategory.normal);
    });

    test('BMI is unknown without both values', () {
      expect(BodyMetrics.bmi(weightKg: 70), isNull);
      expect(BodyMetrics.bmi(heightCm: 175), isNull);
      expect(BodyMetrics.bmi(weightKg: 0, heightCm: 175), isNull);
    });

    test('category boundaries', () {
      expect(BodyMetrics.categoryFor(18.4), BmiCategory.underweight);
      expect(BodyMetrics.categoryFor(18.5), BmiCategory.normal);
      expect(BodyMetrics.categoryFor(24.9), BmiCategory.normal);
      expect(BodyMetrics.categoryFor(25), BmiCategory.overweight);
      expect(BodyMetrics.categoryFor(29.9), BmiCategory.overweight);
      expect(BodyMetrics.categoryFor(30), BmiCategory.obese);
    });
  });

  group('WeightSummary', () {
    final first = weight(1, 90, DateTime(2026, 10, 1));
    final previous = weight(2, 85.4, DateTime(2026, 12, 1));
    final latest = weight(3, 84.9, DateTime(2026, 12, 10));

    test('reports changes and the distance to the target', () {
      final summary = WeightSummary(latest: latest, previous: previous, first: first, targetWeightKg: 80);
      expect(summary.changeFromPrevious, -0.5);
      expect(summary.changeFromFirst, -5.1);
      expect(summary.remainingToTarget, -4.9);
    });

    test('a single log has no changes', () {
      final summary = WeightSummary(latest: latest, first: latest);
      expect(summary.changeFromPrevious, isNull);
      expect(summary.changeFromFirst, isNull);
      expect(summary.remainingToTarget, isNull);
    });

    test('day key comes from the logged time', () {
      expect(latest.dayKey, 20261210);
    });
  });

  group('WaterStats', () {
    test('averages only tracked days and counts reached days', () {
      final stats = WaterStats.fromTotals(
        const [DailyValue(20261209, 1500), DailyValue(20261210, 2500), DailyValue(20261211, 2000)],
        rangeDays: 7,
        goalMl: 2000,
      );
      expect(stats.trackedDays, 3);
      expect(stats.averageMl, 2000);
      expect(stats.daysReached, 2);
    });

    test('no data means no average rather than zero', () {
      final stats = WaterStats.fromTotals(const [], rangeDays: 7, goalMl: 2000);
      expect(stats.averageMl, isNull);
      expect(stats.trackedDays, 0);
      expect(WaterStats.fromTotals(const [DailyValue(1, 900)], rangeDays: 7, goalMl: null).daysReached, 0);
    });
  });

  group('Measurements', () {
    BodyMeasurement measurement(double value, DateTime at, {MeasurementType type = MeasurementType.waist, String? name}) =>
        BodyMeasurement.at(type: type, customName: name, valueCm: value, measuredAt: at);

    test('series identity ignores names for built-in types', () {
      expect(const MeasurementSeries(MeasurementType.waist, 'x'), const MeasurementSeries(MeasurementType.waist));
      expect(
        const MeasurementSeries(MeasurementType.custom, 'Wrist') == const MeasurementSeries(MeasurementType.custom, 'Ankle'),
        isFalse,
      );
      expect(const MeasurementSeries(MeasurementType.custom, 'Wrist').id, 'custom:Wrist');
      expect(measurement(80, DateTime(2026), name: 'ignored').series.customName, isNull);
    });

    test('latest change and comparisons', () {
      final latest = MeasurementLatest(
        latest: measurement(82.5, DateTime(2026, 12, 10)),
        previous: measurement(85, DateTime(2026, 11, 10)),
      );
      expect(latest.change, -2.5);
      expect(MeasurementLatest(latest: measurement(82.5, DateTime(2026, 12, 10))).change, isNull);

      final comparison = MeasurementComparison(
        series: const MeasurementSeries(MeasurementType.waist),
        first: measurement(90, DateTime(2026, 1, 1)),
        second: measurement(84.4, DateTime(2026, 12, 1)),
      );
      expect(comparison.difference, -5.6);
      expect(
        MeasurementComparison(series: const MeasurementSeries(MeasurementType.waist), second: measurement(84, DateTime(2026))).difference,
        isNull,
      );
    });
  });

  group('BodyFormat', () {
    test('formats weights and lengths in the chosen unit', () {
      expect(BodyFormat.weight(80, WeightUnit.kilogram), '80 kg');
      expect(BodyFormat.weight(80, WeightUnit.pound), '176.4 lb');
      expect(BodyFormat.weight(null, WeightUnit.kilogram), 'Not recorded');
      expect(BodyFormat.length(25.4, LengthUnit.inch), '10 in');
      expect(BodyFormat.length(null, LengthUnit.inch), 'Not recorded');
    });

    test('signs changes and shows missing changes as a dash', () {
      expect(BodyFormat.weightChange(1.5, WeightUnit.kilogram), '+1.5 kg');
      expect(BodyFormat.weightChange(-1.5, WeightUnit.kilogram), '-1.5 kg');
      expect(BodyFormat.weightChange(0, WeightUnit.kilogram), '0 kg');
      expect(BodyFormat.weightChange(null, WeightUnit.kilogram), '—');
      expect(BodyFormat.lengthChange(-2.54, LengthUnit.inch), '-1 in');
      expect(BodyFormat.lengthChange(null, LengthUnit.inch), '—');
    });

    test('editable numbers drop trailing zeros', () {
      expect(BodyFormat.editableNumber(80), '80');
      expect(BodyFormat.editableNumber(80.25), '80.3');
    });

    test('chart ranges have day counts and labels', () {
      expect(ChartRange.values.map((range) => range.days), [7, 30, 90, 365]);
      expect(ChartRange.week.labelKey, 'range_week');
    });
  });
}
