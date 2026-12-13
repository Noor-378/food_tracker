import '../../app/core/utils/date_range.dart';
import '../../app/core/utils/day_key.dart';
import '../models/health.dart';
import '../models/meal_plan.dart';
import '../models/nutrients.dart';
import '../models/statistics.dart';
import '../models/steps.dart';
import '../models/body_tracking.dart';
import '../models/weekly_report.dart';
import 'app_settings_repository.dart';
import 'goal_repository.dart';
import 'health_repositories.dart';
import 'meal_plan_repository.dart';
import 'measurement_repository.dart';
import 'statistics_repository.dart';
import 'steps_repository.dart';
import 'water_repository.dart';
import 'weight_repository.dart';

class WeeklyReportRepository {
  WeeklyReportRepository({
    required this._statistics,
    required this._goals,
    required this._water,
    required this._steps,
    required this._weight,
    required this._profile,
    required this._measurements,
    required this._fasting,
    required this._journal,
    required this._plans,
    required this._settings,
  });

  static const int topFoodsLimit = 5;
  static const int weightLookbackDays = 365;

  final StatisticsRepository _statistics;
  final GoalRepository _goals;
  final WaterRepository _water;
  final StepsRepository _steps;
  final WeightRepository _weight;
  final ProfileRepository _profile;
  final MeasurementRepository _measurements;
  final FastingRepository _fasting;
  final JournalRepository _journal;
  final MealPlanRepository _plans;
  final AppSettingsRepository _settings;

  Future<WeeklyReport> forWeek(DayRange week, {required int todayKey}) async {
    final previous = ReportWeek.shift(week, -1);
    final start = week.startDayKey;
    final end = week.endDayKey;
    final (days, goals, meals, top, water, previousWater, stepDays, stepSettings) = await (
      _statistics.dailyNutrition(previous.startDayKey, end),
      _goals.history(),
      _statistics.mealBreakdown(start, end),
      _statistics.topFoods(start, end, limit: topFoodsLimit),
      _water.dailyTotals(start, end),
      _water.dailyTotals(previous.startDayKey, previous.endDayKey),
      _steps.dailyTotals(previous.startDayKey, end),
      _steps.settings(),
    ).wait;
    final (weights, before, profile, weightUnit, lengthUnit, waterGoal) = await (
      _weight.dailyLatest(start, end),
      _weight.dailyLatest(DayKey.addDays(start, -weightLookbackDays), DayKey.addDays(start, -1)),
      _profile.get(),
      _settings.weightUnit(),
      _settings.lengthUnit(),
      _settings.waterGoalMl(),
    ).wait;
    final (measurements, fasts, previousFasts, journal, plans) = await (
      _measurements.compare(DayKey.addDays(start, -1), end),
      _fasting.completedBetween(DayKey.startOfDayLocal(start), DayKey.endOfDayLocalExclusive(end)),
      _fasting.completedBetween(
        DayKey.startOfDayLocal(previous.startDayKey),
        DayKey.endOfDayLocalExclusive(previous.endDayKey),
      ),
      _journal.range(start, end),
      _plans.overviewForRange(start, end),
    ).wait;
    final active = week.contains(todayKey) ? await _fasting.active() : null;
    return WeeklyReport(
      range: week,
      todayKey: todayKey,
      nutrition: PeriodComparison(
        current: PeriodStats.calculate(range: week, days: days, goals: goals),
        previous: PeriodStats.calculate(range: previous, days: days, goals: goals),
      ),
      meals: meals,
      topFoods: top,
      water: WaterStats.fromTotals(water, rangeDays: week.lengthInDays, goalMl: waterGoal),
      previousWaterTotal: previousWater.fold<double>(0, (sum, day) => sum + day.value).round(),
      steps: StepsStats(
        totals: [for (final day in stepDays) if (day.dayKey >= start) day],
        rangeDays: week.lengthInDays,
        goal: stepSettings.goal,
      ),
      previousStepsTotal: StepsStats(
        totals: [for (final day in stepDays) if (day.dayKey < start) day],
        rangeDays: previous.lengthInDays,
        goal: stepSettings.goal,
      ).total,
      stepsEnabled: stepSettings.enabled,
      weight: WeeklyWeight(
        points: weights,
        before: before.isEmpty ? null : before.last.value,
        targetKg: profile.targetWeightKg,
      ),
      weightUnit: weightUnit,
      measurements: measurements,
      lengthUnit: lengthUnit,
      fasting: FastingSummary(sessions: fasts),
      previousFasting: FastingSummary(sessions: previousFasts),
      activeFast: active,
      journal: JournalTrends(entries: journal, rangeDays: week.lengthInDays),
      plan: WeeklyPlan([for (final day in week.days) plans[day] ?? PlanDayOverview.empty(day)]),
    );
  }

  Future<List<WeekOverview>> recentWeeks({required int todayKey, int count = 4}) async {
    final thisWeek = ReportWeek.containing(todayKey);
    final first = ReportWeek.shift(thisWeek, -(count - 1));
    final (days, goals) = await (
      _statistics.dailyNutrition(first.startDayKey, thisWeek.endDayKey),
      _goals.history(),
    ).wait;
    return [
      for (var index = 0; index < count; index++)
        () {
          final week = ReportWeek.shift(thisWeek, -index);
          final stats = PeriodStats.calculate(range: week, days: days, goals: goals);
          return WeekOverview(
            range: week,
            trackedDays: stats.trackedDays,
            averageCalories: stats.average(NutrientKey.calories).average,
          );
        }(),
    ];
  }
}
