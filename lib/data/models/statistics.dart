import '../../app/core/constants/app_enums.dart';
import '../../app/core/utils/date_range.dart';
import '../../app/core/utils/day_key.dart';
import 'body_tracking.dart';
import 'nutrients.dart';
import 'nutrition_goal.dart';
import 'nutrition_summary.dart';

class DayNutrition {
  const DayNutrition({required this.dayKey, required this.entryCount, required this.totals});

  final int dayKey;
  final int entryCount;
  final Map<NutrientKey, NutrientTotal> totals;

  bool get isTracked => entryCount > 0;

  NutrientTotal operator [](NutrientKey key) =>
      totals[key] ?? NutrientTotal(sum: 0, knownCount: 0, entryCount: entryCount);
}

enum DayGoalStatus {
  notTracked,
  noGoal,
  incomplete,
  achieved,
  missed;

  String get labelKey => 'goal_status_$name';
}

abstract final class GoalRule {
  static const double tolerance = 0.10;

  static DayGoalStatus status(DayNutrition? day, NutritionGoal? goal) {
    if (day == null || !day.isTracked) return DayGoalStatus.notTracked;
    final target = goal?.calories;
    if (target == null || target <= 0) return DayGoalStatus.noGoal;
    final calories = day[NutrientKey.calories];
    if (!calories.isComplete) return DayGoalStatus.incomplete;
    return (calories.sum - target).abs() <= target * tolerance ? DayGoalStatus.achieved : DayGoalStatus.missed;
  }
}

class NutrientAverage {
  const NutrientAverage({
    required this.key,
    required this.average,
    required this.completeDays,
    required this.incompleteDays,
  });

  final NutrientKey key;
  final double? average;
  final int completeDays;
  final int incompleteDays;
}

class PeriodStats {
  const PeriodStats._({
    required this.range,
    required this.days,
    required this.trackedDays,
    required this.entryCount,
    required this.averages,
    required this.statuses,
    required this.missingCalorieEntries,
    required this.endGoal,
  });

  factory PeriodStats.calculate({
    required DayRange range,
    required List<DayNutrition> days,
    required List<NutritionGoal> goals,
  }) {
    final inRange = days.where((day) => range.contains(day.dayKey) && day.isTracked).toList()
      ..sort((a, b) => a.dayKey.compareTo(b.dayKey));
    final averages = <NutrientKey, NutrientAverage>{};
    for (final key in NutritionGoal.trackedNutrients) {
      var sum = 0.0;
      var complete = 0;
      var incomplete = 0;
      for (final day in inRange) {
        final total = day[key];
        if (total.isComplete) {
          sum += total.sum;
          complete++;
        } else {
          incomplete++;
        }
      }
      averages[key] = NutrientAverage(
        key: key,
        average: complete == 0 ? null : (sum / complete * 10).roundToDouble() / 10,
        completeDays: complete,
        incompleteDays: incomplete,
      );
    }
    return PeriodStats._(
      range: range,
      days: inRange,
      trackedDays: inRange.length,
      entryCount: inRange.fold(0, (total, day) => total + day.entryCount),
      averages: averages,
      statuses: {for (final day in inRange) day.dayKey: GoalRule.status(day, GoalTimeline.goalFor(day.dayKey, goals))},
      missingCalorieEntries: inRange.fold(0, (total, day) => total + day[NutrientKey.calories].missingCount),
      endGoal: GoalTimeline.goalFor(range.endDayKey, goals),
    );
  }

  final DayRange range;
  final List<DayNutrition> days;
  final int trackedDays;
  final int entryCount;
  final Map<NutrientKey, NutrientAverage> averages;
  final Map<int, DayGoalStatus> statuses;
  final int missingCalorieEntries;
  final NutritionGoal? endGoal;

  int get totalDays => range.lengthInDays;

  bool get isEmpty => trackedDays == 0;

  NutrientAverage average(NutrientKey key) =>
      averages[key] ?? NutrientAverage(key: key, average: null, completeDays: 0, incompleteDays: trackedDays);

  int countStatus(DayGoalStatus status) => statuses.values.where((value) => value == status).length;

  int get achievedDays => countStatus(DayGoalStatus.achieved);

  int get goalEvaluatedDays => countStatus(DayGoalStatus.achieved) + countStatus(DayGoalStatus.missed);

  bool get hasCalorieGoal => statuses.values.any((status) => status != DayGoalStatus.noGoal);

  int get incompleteCalorieDays => average(NutrientKey.calories).incompleteDays;

  List<DailyValue> dailyKnown(NutrientKey key) => [
        for (final day in days)
          if (day[key].hasData) DailyValue(day.dayKey, (day[key].sum * 10).roundToDouble() / 10),
      ];
}

class PeriodComparison {
  const PeriodComparison({required this.current, required this.previous});

  final PeriodStats current;
  final PeriodStats previous;

  double? delta(NutrientKey key) {
    final now = current.average(key).average;
    final before = previous.average(key).average;
    if (now == null || before == null) return null;
    return ((now - before) * 10).roundToDouble() / 10;
  }

  int get trackedDaysDelta => current.trackedDays - previous.trackedDays;
}

class MealBreakdown {
  const MealBreakdown({required this.mealType, required this.entryCount, required this.calories});

  final MealType? mealType;
  final int entryCount;
  final NutrientTotal calories;
}

class MealBreakdownSummary {
  const MealBreakdownSummary(this.meals);

  final List<MealBreakdown> meals;

  double get knownCalories => meals.fold(0, (total, meal) => total + meal.calories.sum);

  double? share(MealBreakdown meal) {
    final total = knownCalories;
    if (total <= 0 || !meal.calories.hasData) return null;
    return meal.calories.sum / total;
  }

  bool get hasMissing => meals.any((meal) => meal.calories.missingCount > 0);
}

class TopFood {
  const TopFood({required this.title, required this.count, required this.calories});

  final String title;
  final int count;
  final NutrientTotal calories;
}

enum StreakDayState { done, frozen, pending, missed }

class StreakSummary {
  const StreakSummary({
    required this.current,
    required this.longest,
    this.lastTrackedDay,
    this.today,
    this.trackedDays = const {},
    this.frozenDays = const {},
    this.freezeAvailable = false,
    this.runLengths = const {},
  });

  static const StreakSummary none = StreakSummary(current: 0, longest: 0);

  final int current;
  final int longest;
  final int? lastTrackedDay;
  final int? today;
  final Set<int> trackedDays;
  final Set<int> frozenDays;
  final bool freezeAvailable;
  final Map<int, int> runLengths;

  int? firstDayReaching(int length) {
    int? first;
    for (final entry in runLengths.entries) {
      if (entry.value >= length && (first == null || entry.key < first)) first = entry.key;
    }
    return first;
  }

  bool get doneToday => today != null && trackedDays.contains(today);

  bool get atRisk => current > 0 && !doneToday;

  int? get freezeUsedThisWeek {
    final day = today;
    if (day == null) return null;
    final week = StreakCalculator.weekOf(day);
    final used = frozenDays.where(week.contains).toList()..sort();
    return used.isEmpty ? null : used.last;
  }

  StreakDayState stateOf(int dayKey) {
    if (trackedDays.contains(dayKey)) return StreakDayState.done;
    if (frozenDays.contains(dayKey)) return StreakDayState.frozen;
    if (dayKey == today) return StreakDayState.pending;
    return StreakDayState.missed;
  }

  List<int> lastDays(int count) {
    final day = today;
    if (day == null) return const [];
    return [for (var index = count - 1; index >= 0; index--) DayKey.addDays(day, -index)];
  }
}

abstract final class StreakCalculator {
  static const int defaultFreezesPerWeek = 1;
  static const int weekStart = DateTime.saturday;

  static DayRange weekOf(int dayKey) => DayRange.thisWeek(now: DayKey.toDate(dayKey), firstWeekday: weekStart);

  static StreakSummary compute(
    Iterable<int> trackedDays, {
    required int today,
    int freezesPerWeek = defaultFreezesPerWeek,
  }) {
    final days = trackedDays.where((day) => day <= today).toSet().toList()..sort();
    if (days.isEmpty) return StreakSummary(current: 0, longest: 0, today: today, freezeAvailable: freezesPerWeek > 0);
    final used = <int, int>{};
    final frozen = <int>{};
    bool freeze(int dayKey) {
      final week = weekOf(dayKey).startDayKey;
      final count = used[week] ?? 0;
      if (count >= freezesPerWeek) return false;
      used[week] = count + 1;
      frozen.add(dayKey);
      return true;
    }

    final runs = <int, int>{};
    var longest = 0;
    var run = 0;
    int? previous;
    for (final day in days) {
      if (previous != null && DayKey.addDays(previous, 1) == day) {
        run++;
      } else if (previous != null && DayKey.addDays(previous, 2) == day && freeze(DayKey.addDays(previous, 1))) {
        run++;
      } else {
        run = 1;
      }
      runs[day] = run;
      if (run > longest) longest = run;
      previous = day;
    }
    final tracked = days.toSet();
    final yesterday = DayKey.addDays(today, -1);
    final beforeYesterday = DayKey.addDays(today, -2);
    var current = 0;
    if (tracked.contains(today)) {
      current = runs[today]!;
    } else if (tracked.contains(yesterday)) {
      current = runs[yesterday]!;
    } else if (tracked.contains(beforeYesterday) && freeze(yesterday)) {
      current = runs[beforeYesterday]!;
    }
    return StreakSummary(
      current: current,
      longest: longest,
      lastTrackedDay: days.last,
      today: today,
      trackedDays: tracked,
      frozenDays: frozen,
      freezeAvailable: (used[weekOf(today).startDayKey] ?? 0) < freezesPerWeek,
      runLengths: runs,
    );
  }
}