import '../../app/core/constants/app_enums.dart';
import '../../app/core/utils/date_range.dart';
import '../../app/core/utils/day_key.dart';
import 'body_tracking.dart';
import 'health.dart';
import 'meal_plan.dart';
import 'nutrients.dart';
import 'statistics.dart';
import 'steps.dart';

abstract final class ReportWeek {
  static const int firstWeekday = DateTime.saturday;

  static DayRange containing(int dayKey) => DayRange.thisWeek(now: DayKey.toDate(dayKey), firstWeekday: firstWeekday);

  static DayRange shift(DayRange week, int weeks) => containing(DayKey.addDays(week.startDayKey, weeks * 7));
}

class WeeklyWeight {
  const WeeklyWeight({required this.points, this.before, this.targetKg});

  static const WeeklyWeight empty = WeeklyWeight(points: []);

  final List<DailyValue> points;
  final double? before;
  final double? targetKg;

  bool get hasData => points.isNotEmpty;

  int get entries => points.length;

  double? get start => before ?? (points.isEmpty ? null : points.first.value);

  double? get end => points.isEmpty ? null : points.last.value;

  double? get change {
    final from = start;
    final to = end;
    if (from == null || to == null) return null;
    if (before == null && points.length < 2) return null;
    return _round(to - from);
  }

  double? get lowest => points.isEmpty ? null : points.map((point) => point.value).reduce((a, b) => a < b ? a : b);

  double? get highest => points.isEmpty ? null : points.map((point) => point.value).reduce((a, b) => a > b ? a : b);

  double? get toTarget {
    final target = targetKg;
    final current = end;
    if (target == null || current == null) return null;
    return _round(target - current);
  }

  static double _round(double value) => (value * 100).roundToDouble() / 100;
}

class WeeklyPlan {
  const WeeklyPlan(this.days);

  static const WeeklyPlan empty = WeeklyPlan([]);

  final List<PlanDayOverview> days;

  int get itemCount => days.fold(0, (sum, day) => sum + day.itemCount);

  int get consumedCount => days.fold(0, (sum, day) => sum + day.consumedCount);

  int get plannedDays => days.where((day) => !day.isEmpty).length;

  bool get hasData => itemCount > 0;

  int? get adherencePercent => itemCount == 0 ? null : (consumedCount * 100 / itemCount).round();
}

class WeekDayRow {
  const WeekDayRow({
    required this.dayKey,
    required this.calories,
    required this.entryCount,
    required this.waterMl,
    required this.steps,
    required this.weightKg,
    required this.fastingHours,
    required this.status,
  });

  final int dayKey;
  final double? calories;
  final int entryCount;
  final int waterMl;
  final int steps;
  final double? weightKg;
  final double fastingHours;
  final DayGoalStatus status;

  bool get isEmpty => entryCount == 0 && waterMl == 0 && steps == 0 && weightKg == null && fastingHours == 0;
}

class WeekOverview {
  const WeekOverview({required this.range, required this.trackedDays, required this.averageCalories});

  final DayRange range;
  final int trackedDays;
  final double? averageCalories;
}

class WeeklyReport {
  const WeeklyReport({
    required this.range,
    required this.todayKey,
    required this.nutrition,
    required this.meals,
    required this.topFoods,
    required this.water,
    required this.previousWaterTotal,
    required this.steps,
    required this.previousStepsTotal,
    required this.stepsEnabled,
    required this.weight,
    required this.weightUnit,
    required this.measurements,
    required this.lengthUnit,
    required this.fasting,
    required this.previousFasting,
    required this.activeFast,
    required this.journal,
    required this.plan,
  });

  final DayRange range;
  final int todayKey;
  final PeriodComparison nutrition;
  final MealBreakdownSummary meals;
  final List<TopFood> topFoods;
  final WaterStats water;
  final int previousWaterTotal;
  final StepsStats steps;
  final int previousStepsTotal;
  final bool stepsEnabled;
  final WeeklyWeight weight;
  final WeightUnit weightUnit;
  final List<MeasurementComparison> measurements;
  final LengthUnit lengthUnit;
  final FastingSummary fasting;
  final FastingSummary previousFasting;
  final FastingSession? activeFast;
  final JournalTrends journal;
  final WeeklyPlan plan;

  PeriodStats get current => nutrition.current;

  PeriodStats get previous => nutrition.previous;

  bool get isCurrentWeek => range.contains(todayKey);

  bool get isPast => range.endDayKey < todayKey;

  int get elapsedDays {
    if (todayKey < range.startDayKey) return 0;
    if (todayKey > range.endDayKey) return range.lengthInDays;
    return DayKey.daysBetween(range.startDayKey, todayKey) + 1;
  }

  int get waterTotal => water.totals.fold<double>(0, (sum, day) => sum + day.value).round();

  double get fastingHours => _hours(fasting);

  double get previousFastingHours => _hours(previousFasting);

  static double _hours(FastingSummary summary) =>
      (summary.dailyHours().fold<double>(0, (sum, day) => sum + day.value) * 10).roundToDouble() / 10;

  int? get waterChange => waterTotal == 0 && previousWaterTotal == 0 ? null : waterTotal - previousWaterTotal;

  int? get stepsChange => steps.total == 0 && previousStepsTotal == 0 ? null : steps.total - previousStepsTotal;

  Map<NutrientKey, double?> get macroCaloriesShare {
    double? kcal(NutrientKey key, double factor) {
      final average = current.average(key).average;
      return average == null ? null : average * factor;
    }

    final parts = {
      NutrientKey.protein: kcal(NutrientKey.protein, 4),
      NutrientKey.carbs: kcal(NutrientKey.carbs, 4),
      NutrientKey.fat: kcal(NutrientKey.fat, 9),
    };
    if (parts.values.any((value) => value == null)) return {for (final key in parts.keys) key: null};
    final total = parts.values.fold<double>(0, (sum, value) => sum + value!);
    if (total <= 0) return {for (final key in parts.keys) key: null};
    return {for (final entry in parts.entries) entry.key: entry.value! / total};
  }

  List<MeasurementComparison> get changedMeasurements =>
      measurements.where((item) => item.second != null && range.contains(item.second!.dayKey)).toList(growable: false);

  bool get hasNutrition => !current.isEmpty;

  bool get isEmpty =>
      !hasNutrition &&
      water.trackedDays == 0 &&
      !steps.hasData &&
      !weight.hasData &&
      fasting.count == 0 &&
      activeFast == null &&
      journal.loggedDays == 0 &&
      !plan.hasData &&
      changedMeasurements.isEmpty;

  List<WeekDayRow> get dayRows {
    final nutritionByDay = {for (final day in current.days) day.dayKey: day};
    final waterByDay = {for (final day in water.totals) day.dayKey: day.value.round()};
    final stepsByDay = {for (final day in steps.totals) day.dayKey: day.value.round()};
    final weightByDay = {for (final point in weight.points) point.dayKey: point.value};
    final fastingByDay = {for (final day in fasting.dailyHours()) day.dayKey: day.value};
    return [
      for (final dayKey in range.days)
        WeekDayRow(
          dayKey: dayKey,
          calories: nutritionByDay[dayKey]?[NutrientKey.calories].hasData == true
              ? nutritionByDay[dayKey]![NutrientKey.calories].sum
              : null,
          entryCount: nutritionByDay[dayKey]?.entryCount ?? 0,
          waterMl: waterByDay[dayKey] ?? 0,
          steps: stepsByDay[dayKey] ?? 0,
          weightKg: weightByDay[dayKey],
          fastingHours: fastingByDay[dayKey] ?? 0,
          status: current.statuses[dayKey] ?? DayGoalStatus.notTracked,
        ),
    ];
  }

  WeekDayRow? get bestCalorieDay => _calorieDay(highest: true);

  WeekDayRow? get lowestCalorieDay => _calorieDay(highest: false);

  WeekDayRow? _calorieDay({required bool highest}) {
    WeekDayRow? pick;
    for (final row in dayRows) {
      final calories = row.calories;
      if (calories == null) continue;
      final current = pick?.calories;
      if (current == null || (highest ? calories > current : calories < current)) pick = row;
    }
    return pick;
  }

  double? get totalCalories {
    final days = current.days.where((day) => day[NutrientKey.calories].hasData).toList();
    if (days.isEmpty) return null;
    return days.fold<double>(0, (sum, day) => sum + day[NutrientKey.calories].sum);
  }
}
