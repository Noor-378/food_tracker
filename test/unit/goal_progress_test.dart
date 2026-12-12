import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/data/models/goal_progress.dart';
import 'package:food_tracker/data/models/nutrients.dart';
import 'package:food_tracker/data/models/nutrition_goal.dart';
import 'package:food_tracker/data/models/nutrition_summary.dart';

NutrientProgress calories(NutrientTotal total, double? target) =>
    NutrientProgress.calculate(nutrient: NutrientKey.calories, total: total, target: target);

void main() {
  group('NutritionGoal', () {
    test('reads tracked nutrients and ignores untracked ones', () {
      const goal = NutritionGoal(effectiveFromDayKey: 20261201, calories: 2000, protein: 120, fiber: 30);
      expect(goal[NutrientKey.calories], 2000);
      expect(goal[NutrientKey.carbs], isNull);
      expect(goal[NutrientKey.sugar], isNull);
      expect(goal.hasAnyTarget, isTrue);
      expect(const NutritionGoal(effectiveFromDayKey: 20261201).hasAnyTarget, isFalse);
    });

    test('equality compares the day and every tracked target', () {
      const a = NutritionGoal(effectiveFromDayKey: 20261201, calories: 2000);
      expect(a, const NutritionGoal(effectiveFromDayKey: 20261201, calories: 2000));
      expect(a.hashCode, const NutritionGoal(effectiveFromDayKey: 20261201, calories: 2000).hashCode);
      expect(a == const NutritionGoal(effectiveFromDayKey: 20261202, calories: 2000), isFalse);
      expect(a == const NutritionGoal(effectiveFromDayKey: 20261201, calories: 1800), isFalse);
    });

    test('timeline picks the latest goal that started on or before the day', () {
      const goals = [
        NutritionGoal(effectiveFromDayKey: 20261101, calories: 2200),
        NutritionGoal(effectiveFromDayKey: 20261201, calories: 2000),
        NutritionGoal(effectiveFromDayKey: 20261210, calories: 1800),
      ];
      expect(GoalTimeline.goalFor(20261031, goals), isNull);
      expect(GoalTimeline.goalFor(20261101, goals)!.calories, 2200);
      expect(GoalTimeline.goalFor(20261209, goals)!.calories, 2000);
      expect(GoalTimeline.goalFor(20261210, goals)!.calories, 1800);
      expect(GoalTimeline.goalFor(20270101, goals)!.calories, 1800);
      expect(GoalTimeline.goalFor(20261201, const []), isNull);
    });
  });

  group('NutrientProgress', () {
    test('no target keeps the consumed value but no percent or remaining', () {
      final progress = calories(const NutrientTotal(sum: 500, knownCount: 1, entryCount: 2), null);
      expect(progress.status, GoalStatus.noTarget);
      expect(progress.consumed, 500);
      expect(progress.remaining, isNull);
      expect(progress.percent, isNull);
      expect(progress.isIncomplete, isTrue);
      expect(progress.progressFraction, 0);
    });

    test('zero or negative targets count as no target', () {
      expect(calories(const NutrientTotal(sum: 100, knownCount: 1, entryCount: 1), 0).status, GoalStatus.noTarget);
      expect(calories(const NutrientTotal(sum: 100, knownCount: 1, entryCount: 1), -5).status, GoalStatus.noTarget);
    });

    test('a day with no entries has not started and the full target remains', () {
      final progress = calories(NutrientTotal.none, 2000);
      expect(progress.status, GoalStatus.notStarted);
      expect(progress.consumed, 0);
      expect(progress.remaining, 2000);
      expect(progress.percent, 0);
      expect(progress.isIncomplete, isFalse);
    });

    test('entries without any known value are unknown, never zero', () {
      final progress = calories(const NutrientTotal(sum: 0, knownCount: 0, entryCount: 3), 2000);
      expect(progress.status, GoalStatus.unknown);
      expect(progress.consumed, isNull);
      expect(progress.remaining, isNull);
      expect(progress.percent, isNull);
      expect(progress.isIncomplete, isTrue);
      expect(progress.isOver, isFalse);
    });

    test('in progress reports remaining and percent and flags partial data', () {
      final progress = calories(const NutrientTotal(sum: 500, knownCount: 2, entryCount: 3), 2000);
      expect(progress.status, GoalStatus.inProgress);
      expect(progress.consumed, 500);
      expect(progress.remaining, 1500);
      expect(progress.percent, 25);
      expect(progress.progressFraction, 0.25);
      expect(progress.isIncomplete, isTrue);
    });

    test('reaching or passing the target is reached and over is negative remaining', () {
      final exact = calories(const NutrientTotal(sum: 2000, knownCount: 1, entryCount: 1), 2000);
      expect(exact.status, GoalStatus.reached);
      expect(exact.isOver, isFalse);
      final over = calories(const NutrientTotal(sum: 2500.254, knownCount: 1, entryCount: 1), 2000);
      expect(over.status, GoalStatus.reached);
      expect(over.remaining, -500.25);
      expect(over.isOver, isTrue);
      expect(over.progressFraction, 1);
      expect(over.isIncomplete, isFalse);
    });
  });

  group('DailyGoalProgress', () {
    test('calculates every tracked nutrient from the summary', () {
      final summary = NutritionSummary.fromNutrients(const [
        Nutrients(calories: 400, protein: 20),
        Nutrients(calories: 600),
      ]);
      const goal = NutritionGoal(effectiveFromDayKey: 20261201, calories: 2000, protein: 100);
      final progress = DailyGoalProgress.calculate(summary, goal);
      expect(progress.items.keys, NutritionGoal.trackedNutrients);
      expect(progress[NutrientKey.calories].consumed, 1000);
      expect(progress[NutrientKey.calories].isIncomplete, isFalse);
      expect(progress[NutrientKey.protein].isIncomplete, isTrue);
      expect(progress[NutrientKey.carbs].status, GoalStatus.noTarget);
      expect(progress[NutrientKey.carbs].consumed, isNull);
      expect(progress.hasGoal, isTrue);
    });

    test('has no goal when none exists or it is empty', () {
      expect(DailyGoalProgress.calculate(NutritionSummary.empty, null).hasGoal, isFalse);
      expect(
        DailyGoalProgress.calculate(NutritionSummary.empty, const NutritionGoal(effectiveFromDayKey: 1)).hasGoal,
        isFalse,
      );
      expect(DailyGoalProgress.calculate(NutritionSummary.empty, null)[NutrientKey.fat].status, GoalStatus.noTarget);
    });
  });

  group('WaterProgress', () {
    test('reports remaining, percent and reached state', () {
      const progress = WaterProgress(totalMl: 500, goalMl: 2000);
      expect(progress.remainingMl, 1500);
      expect(progress.percent, 25);
      expect(progress.progressFraction, 0.25);
      expect(progress.isReached, isFalse);
      const done = WaterProgress(totalMl: 2500, goalMl: 2000);
      expect(done.isReached, isTrue);
      expect(done.remainingMl, -500);
      expect(done.progressFraction, 1);
    });

    test('without a goal there is no percent or remaining', () {
      const progress = WaterProgress(totalMl: 500, goalMl: null);
      expect(progress.remainingMl, isNull);
      expect(progress.percent, isNull);
      expect(progress.progressFraction, 0);
      expect(progress.isReached, isFalse);
      expect(const WaterProgress(totalMl: 500, goalMl: 0).percent, isNull);
    });
  });
}
