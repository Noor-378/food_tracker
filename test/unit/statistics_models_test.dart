import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/core/utils/date_range.dart';
import 'package:food_tracker/data/models/body_tracking.dart';
import 'package:food_tracker/data/models/nutrients.dart';
import 'package:food_tracker/data/models/nutrition_goal.dart';
import 'package:food_tracker/data/models/nutrition_summary.dart';
import 'package:food_tracker/data/models/statistics.dart';

DayNutrition day(int dayKey, {int entries = 1, double calories = 0, int? knownCalories, double protein = 0, int? knownProtein}) =>
    DayNutrition(
      dayKey: dayKey,
      entryCount: entries,
      totals: {
        NutrientKey.calories: NutrientTotal(sum: calories, knownCount: knownCalories ?? entries, entryCount: entries),
        NutrientKey.protein: NutrientTotal(sum: protein, knownCount: knownProtein ?? entries, entryCount: entries),
      },
    );

void main() {
  group('GoalRule', () {
    const goal = NutritionGoal(effectiveFromDayKey: 20260101, calories: 2000);

    test('classifies each kind of day', () {
      expect(GoalRule.status(null, goal), DayGoalStatus.notTracked);
      expect(GoalRule.status(day(20261201, entries: 0), goal), DayGoalStatus.notTracked);
      expect(GoalRule.status(day(20261201, calories: 2000), null), DayGoalStatus.noGoal);
      expect(GoalRule.status(day(20261201, calories: 2000), const NutritionGoal(effectiveFromDayKey: 1, protein: 90)), DayGoalStatus.noGoal);
      expect(GoalRule.status(day(20261201, entries: 2, calories: 2000, knownCalories: 1), goal), DayGoalStatus.incomplete);
      expect(GoalRule.status(day(20261201, calories: 2200), goal), DayGoalStatus.achieved);
      expect(GoalRule.status(day(20261201, calories: 1800), goal), DayGoalStatus.achieved);
      expect(GoalRule.status(day(20261201, calories: 2201), goal), DayGoalStatus.missed);
      expect(GoalRule.status(day(20261201, calories: 1799), goal), DayGoalStatus.missed);
      expect(DayGoalStatus.achieved.labelKey, 'goal_status_achieved');
    });

    test('a day without a calories entry defaults to unknown, not zero', () {
      const empty = DayNutrition(dayKey: 20261201, entryCount: 2, totals: {});
      expect(empty[NutrientKey.calories].hasData, isFalse);
      expect(empty[NutrientKey.calories].missingCount, 2);
      expect(GoalRule.status(empty, goal), DayGoalStatus.incomplete);
    });
  });

  group('PeriodStats', () {
    final range = DayRange(20261205, 20261211);
    final goals = [
      const NutritionGoal(effectiveFromDayKey: 20261101, calories: 2000),
      const NutritionGoal(effectiveFromDayKey: 20261209, calories: 1500),
    ];

    test('averages only complete days and reports what is missing', () {
      final stats = PeriodStats.calculate(
        range: range,
        goals: goals,
        days: [
          day(20261204, calories: 9999),
          day(20261205, entries: 2, calories: 2100, protein: 100),
          day(20261206, entries: 3, calories: 900, knownCalories: 2, protein: 50, knownProtein: 3),
          day(20261209, calories: 1500, protein: 61),
          day(20261210, entries: 0),
        ],
      );
      expect(stats.totalDays, 7);
      expect(stats.trackedDays, 3);
      expect(stats.entryCount, 6);
      final calories = stats.average(NutrientKey.calories);
      expect(calories.average, 1800);
      expect(calories.completeDays, 2);
      expect(calories.incompleteDays, 1);
      expect(stats.average(NutrientKey.protein).average, 70.3);
      expect(stats.average(NutrientKey.fat).average, isNull);
      expect(stats.incompleteCalorieDays, 1);
      expect(stats.missingCalorieEntries, 1);
      expect(stats.statuses, {
        20261205: DayGoalStatus.achieved,
        20261206: DayGoalStatus.incomplete,
        20261209: DayGoalStatus.achieved,
      });
      expect(stats.achievedDays, 2);
      expect(stats.goalEvaluatedDays, 2);
      expect(stats.hasCalorieGoal, isTrue);
      expect(stats.endGoal!.calories, 1500);
      expect(stats.dailyKnown(NutrientKey.calories), const [
        DailyValue(20261205, 2100),
        DailyValue(20261206, 900),
        DailyValue(20261209, 1500),
      ]);
    });

    test('an empty period has no averages', () {
      final stats = PeriodStats.calculate(range: range, goals: const [], days: const []);
      expect(stats.isEmpty, isTrue);
      expect(stats.average(NutrientKey.calories).average, isNull);
      expect(stats.hasCalorieGoal, isFalse);
      expect(stats.endGoal, isNull);
      expect(stats.average(NutrientKey.sugar).average, isNull);
    });

    test('without a calorie goal no day is judged', () {
      final stats = PeriodStats.calculate(range: range, goals: const [], days: [day(20261205, calories: 1000)]);
      expect(stats.hasCalorieGoal, isFalse);
      expect(stats.goalEvaluatedDays, 0);
      expect(stats.countStatus(DayGoalStatus.noGoal), 1);
    });
  });

  group('PeriodComparison', () {
    test('changes need complete data in both periods', () {
      final current = PeriodStats.calculate(
        range: DayRange(20261205, 20261211),
        goals: const [],
        days: [day(20261205, calories: 2000, protein: 80), day(20261206, calories: 1000, knownCalories: 0)],
      );
      final previous = PeriodStats.calculate(
        range: DayRange(20261128, 20261204),
        goals: const [],
        days: [day(20261130, calories: 1750.4, protein: 0, knownProtein: 0)],
      );
      final comparison = PeriodComparison(current: current, previous: previous);
      expect(comparison.delta(NutrientKey.calories), 249.6);
      expect(comparison.delta(NutrientKey.protein), isNull);
      expect(comparison.trackedDaysDelta, 1);
    });
  });

  group('MealBreakdownSummary', () {
    test('shares use known calories only', () {
      const summary = MealBreakdownSummary([
        MealBreakdown(mealType: MealType.breakfast, entryCount: 2, calories: NutrientTotal(sum: 300, knownCount: 2, entryCount: 2)),
        MealBreakdown(mealType: MealType.lunch, entryCount: 2, calories: NutrientTotal(sum: 900, knownCount: 1, entryCount: 2)),
        MealBreakdown(mealType: null, entryCount: 1, calories: NutrientTotal(sum: 0, knownCount: 0, entryCount: 1)),
      ]);
      expect(summary.knownCalories, 1200);
      expect(summary.share(summary.meals[0]), 0.25);
      expect(summary.share(summary.meals[1]), 0.75);
      expect(summary.share(summary.meals[2]), isNull);
      expect(summary.hasMissing, isTrue);
      expect(const MealBreakdownSummary([]).share(summary.meals[0]), isNull);
    });
  });

  group('StreakCalculator', () {
    test('no tracked days means no streaks', () {
      final streak = StreakCalculator.compute(const [], today: 20261211);
      expect(streak.current, 0);
      expect(streak.longest, 0);
      expect(streak.lastTrackedDay, isNull);
    });

    test('the current streak ends today when today is tracked', () {
      final streak = StreakCalculator.compute([20261209, 20261210, 20261211, 20261211], today: 20261211);
      expect(streak.current, 3);
      expect(streak.longest, 3);
      expect(streak.lastTrackedDay, 20261211);
    });

    test('the current streak still counts while today has no entry yet', () {
      expect(StreakCalculator.compute([20261208, 20261209, 20261210], today: 20261211).current, 3);
      expect(StreakCalculator.compute([20261207, 20261208], today: 20261211).current, 0);
      expect(StreakCalculator.compute([20261208, 20261209], today: 20261211, freezesPerWeek: 0).current, 0);
    });

    test('the longest streak crosses month and year ends and ignores future days', () {
      final streak = StreakCalculator.compute(
        [20251230, 20251231, 20260101, 20260102, 20260301, 20261211, 20261212, 20261213],
        today: 20261211,
      );
      expect(streak.longest, 4);
      expect(streak.current, 1);
      expect(streak.lastTrackedDay, 20261211);
    });
  });

  group('Streak freeze', () {
    test('one missed day is covered by the weekly freeze', () {
      final streak = StreakCalculator.compute([20261207, 20261208, 20261210, 20261211], today: 20261211);
      expect(streak.current, 4);
      expect(streak.longest, 4);
      expect(streak.frozenDays, {20261209});
      expect(streak.freezeAvailable, isFalse);
      expect(streak.freezeUsedThisWeek, 20261209);
      expect(streak.stateOf(20261209), StreakDayState.frozen);
      expect(streak.stateOf(20261210), StreakDayState.done);
    });

    test('a second missed day in the same week breaks the streak', () {
      final streak = StreakCalculator.compute([20261205, 20261207, 20261209, 20261210, 20261211], today: 20261211);
      expect(streak.frozenDays, {20261206});
      expect(streak.current, 3);
      expect(streak.longest, 3);
    });

    test('each new week brings a new freeze', () {
      final streak = StreakCalculator.compute(
        [20261201, 20261203, 20261204, 20261205, 20261207, 20261208],
        today: 20261208,
      );
      expect(streak.frozenDays, {20261202, 20261206});
      expect(streak.current, 6);
      expect(streak.freezeAvailable, isFalse);
    });

    test('two missed days in a row break the streak', () {
      final streak = StreakCalculator.compute([20261205, 20261206, 20261209, 20261210], today: 20261210);
      expect(streak.frozenDays, isEmpty);
      expect(streak.current, 2);
      expect(streak.longest, 2);
      expect(streak.freezeAvailable, isTrue);
    });

    test('a missed yesterday keeps the streak alive while the freeze is unused', () {
      final streak = StreakCalculator.compute([20261208, 20261209], today: 20261211);
      expect(streak.current, 2);
      expect(streak.atRisk, isTrue);
      expect(streak.doneToday, isFalse);
      expect(streak.frozenDays, {20261210});
      expect(streak.stateOf(20261211), StreakDayState.pending);
      expect(streak.lastDays(3), [20261209, 20261210, 20261211]);
      final used = StreakCalculator.compute([20261206, 20261208, 20261209], today: 20261211);
      expect(used.current, 0);
    });

    test('a logged today is not at risk and an empty history keeps the freeze', () {
      final streak = StreakCalculator.compute([20261210, 20261211], today: 20261211);
      expect(streak.atRisk, isFalse);
      expect(streak.freezeAvailable, isTrue);
      final empty = StreakCalculator.compute(const [], today: 20261211);
      expect(empty.freezeAvailable, isTrue);
      expect(empty.lastDays(7), hasLength(7));
      expect(StreakSummary.none.lastDays(7), isEmpty);
    });
  });
}
