import '../../app/core/constants/app_enums.dart';
import '../../app/core/utils/day_key.dart';

class WaterLog {
  const WaterLog({required this.id, required this.amountMl, required this.loggedAt, required this.dayKey});

  final int id;
  final int amountMl;
  final DateTime loggedAt;
  final int dayKey;
}

class DailyValue {
  const DailyValue(this.dayKey, this.value);

  final int dayKey;
  final double value;

  @override
  bool operator ==(Object other) => other is DailyValue && other.dayKey == dayKey && other.value == value;

  @override
  int get hashCode => Object.hash(dayKey, value);

  @override
  String toString() => 'DailyValue($dayKey, $value)';
}

class WaterStats {
  const WaterStats({
    required this.totals,
    required this.rangeDays,
    required this.goalMl,
  });

  factory WaterStats.fromTotals(List<DailyValue> totals, {required int rangeDays, required int? goalMl}) =>
      WaterStats(totals: totals, rangeDays: rangeDays, goalMl: goalMl);

  final List<DailyValue> totals;
  final int rangeDays;
  final int? goalMl;

  int get trackedDays => totals.where((day) => day.value > 0).length;

  double? get averageMl {
    final tracked = totals.where((day) => day.value > 0).toList();
    if (tracked.isEmpty) return null;
    return tracked.fold<double>(0, (sum, day) => sum + day.value) / tracked.length;
  }

  int get daysReached {
    final goal = goalMl;
    if (goal == null || goal <= 0) return 0;
    return totals.where((day) => day.value >= goal).length;
  }
}

class WeightLog {
  const WeightLog({this.id, required this.weightKg, required this.loggedAt, required this.dayKey, this.notes});

  WeightLog.at({this.id, required this.weightKg, required this.loggedAt, this.notes})
      : dayKey = DayKey.fromDate(loggedAt);

  final int? id;
  final double weightKg;
  final DateTime loggedAt;
  final int dayKey;
  final String? notes;
}

class WeightSummary {
  const WeightSummary({this.latest, this.previous, this.first, this.targetWeightKg});

  final WeightLog? latest;
  final WeightLog? previous;
  final WeightLog? first;
  final double? targetWeightKg;

  double? get changeFromPrevious => _difference(latest, previous);

  double? get changeFromFirst => _difference(latest, first);

  double? get remainingToTarget {
    final current = latest;
    final target = targetWeightKg;
    if (current == null || target == null) return null;
    return _round(target - current.weightKg);
  }

  static double? _difference(WeightLog? a, WeightLog? b) {
    if (a == null || b == null || a.id == b.id) return null;
    return _round(a.weightKg - b.weightKg);
  }

  static double _round(double value) => (value * 100).roundToDouble() / 100;
}

class UserProfile {
  const UserProfile({this.heightCm, this.targetWeightKg});

  static const UserProfile empty = UserProfile();

  final double? heightCm;
  final double? targetWeightKg;
}

class MeasurementSeries {
  const MeasurementSeries(this.type, [this.customName]);

  final MeasurementType type;
  final String? customName;

  String get id => type == MeasurementType.custom ? 'custom:${customName ?? ''}' : type.name;

  @override
  bool operator ==(Object other) =>
      other is MeasurementSeries && other.type == type && (type != MeasurementType.custom || other.customName == customName);

  @override
  int get hashCode => type == MeasurementType.custom ? Object.hash(type, customName) : type.hashCode;
}

class BodyMeasurement {
  const BodyMeasurement({
    this.id,
    required this.type,
    this.customName,
    required this.valueCm,
    required this.measuredAt,
    required this.dayKey,
    this.notes,
  });

  BodyMeasurement.at({
    this.id,
    required this.type,
    this.customName,
    required this.valueCm,
    required this.measuredAt,
    this.notes,
  }) : dayKey = DayKey.fromDate(measuredAt);

  final int? id;
  final MeasurementType type;
  final String? customName;
  final double valueCm;
  final DateTime measuredAt;
  final int dayKey;
  final String? notes;

  MeasurementSeries get series => MeasurementSeries(type, type == MeasurementType.custom ? customName : null);
}

class MeasurementLatest {
  const MeasurementLatest({required this.latest, this.previous});

  final BodyMeasurement latest;
  final BodyMeasurement? previous;

  double? get change => previous == null ? null : ((latest.valueCm - previous!.valueCm) * 100).roundToDouble() / 100;
}

class MeasurementComparison {
  const MeasurementComparison({required this.series, this.first, this.second});

  final MeasurementSeries series;
  final BodyMeasurement? first;
  final BodyMeasurement? second;

  double? get difference {
    final a = first;
    final b = second;
    if (a == null || b == null) return null;
    return ((b.valueCm - a.valueCm) * 100).roundToDouble() / 100;
  }
}
