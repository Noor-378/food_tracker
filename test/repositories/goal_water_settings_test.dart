import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/data/local/data_change_notifier.dart';
import 'package:food_tracker/data/models/nutrition_goal.dart';
import 'package:food_tracker/data/repositories/app_settings_repository.dart';
import 'package:food_tracker/data/repositories/water_repository.dart';

import '../helpers/test_environment.dart';

void main() {
  late TestEnvironment environment;
  late List<DataChange> changes;

  setUp(() async {
    environment = await TestEnvironment.create();
    changes = [];
    final subscription = environment.notifier.changes.listen(changes.add);
    addTearDown(subscription.cancel);
  });

  group('GoalRepository', () {
    test('has no goal until one is saved', () async {
      expect(await environment.goals.goalFor(testToday), isNull);
      expect(await environment.goals.history(), isEmpty);
    });

    test('a new goal applies from its day forward and never rewrites past days', () async {
      await environment.goals.saveFrom(const NutritionGoal(effectiveFromDayKey: 20261201, calories: 2200, protein: 100));
      await environment.goals.saveFrom(const NutritionGoal(effectiveFromDayKey: 20261210, calories: 1800));

      expect(await environment.goals.goalFor(20261130), isNull);
      expect((await environment.goals.goalFor(20261205))!.calories, 2200);
      expect((await environment.goals.goalFor(20261205))!.protein, 100);
      expect((await environment.goals.goalFor(20261210))!.calories, 1800);
      expect((await environment.goals.goalFor(20261210))!.protein, isNull);
      expect((await environment.goals.goalFor(20270301))!.calories, 1800);
      expect((await environment.goals.history()).map((goal) => goal.effectiveFromDayKey), [20261201, 20261210]);
      await pumpEventQueue();
      expect(changes, [DataChange.goals, DataChange.goals]);
    });

    test('saving twice on the same day replaces that day only', () async {
      await environment.goals.saveFrom(const NutritionGoal(effectiveFromDayKey: 20261201, calories: 2200));
      await environment.goals.saveFrom(const NutritionGoal(effectiveFromDayKey: testToday, calories: 2000, fat: 70));
      await environment.goals.saveFrom(const NutritionGoal(effectiveFromDayKey: testToday, calories: 1900));

      final history = await environment.goals.history();
      expect(history, hasLength(2));
      expect(history.first.calories, 2200);
      expect(history.last, const NutritionGoal(effectiveFromDayKey: testToday, calories: 1900));
    });

    test('history resolves the same goals as the timeline helper', () async {
      for (final day in [20261101, 20261115, 20261201]) {
        await environment.goals.saveFrom(NutritionGoal(effectiveFromDayKey: day, calories: day % 100 * 100.0));
      }
      final history = await environment.goals.history();
      for (final day in [20261031, 20261101, 20261114, 20261115, 20261130, 20261201, 20261231]) {
        expect(await environment.goals.goalFor(day), GoalTimeline.goalFor(day, history), reason: '$day');
      }
    });
  });

  group('WaterRepository', () {
    test('sums the day and ignores other days', () async {
      await environment.water.add(250, at: DateTime(2026, 12, 11, 8));
      await environment.water.add(500, at: DateTime(2026, 12, 11, 22, 30));
      await environment.water.add(300, at: DateTime(2026, 12, 10, 23, 59));
      expect(await environment.water.totalForDay(testToday), 750);
      expect(await environment.water.totalForDay(20261210), 300);
      expect(await environment.water.totalForDay(20261209), 0);
      await pumpEventQueue();
      expect(changes, everyElement(DataChange.water));
    });

    test('rejects amounts outside the allowed range', () async {
      expect(() => environment.water.add(0), throwsArgumentError);
      expect(() => environment.water.add(-10), throwsArgumentError);
      expect(() => environment.water.add(WaterRepository.maxSingleAmountMl + 1), throwsArgumentError);
      await environment.water.add(WaterRepository.maxSingleAmountMl, at: testNow);
      expect(await environment.water.totalForDay(testToday), WaterRepository.maxSingleAmountMl);
    });

    test('delete removes one log and reports whether it existed', () async {
      final id = await environment.water.add(250, at: testNow);
      await environment.water.add(500, at: testNow);
      await pumpEventQueue();
      changes.clear();
      expect(await environment.water.delete(id), isTrue);
      expect(await environment.water.delete(id), isFalse);
      expect(await environment.water.totalForDay(testToday), 500);
      await pumpEventQueue();
      expect(changes, [DataChange.water]);
    });
  });

  group('AppSettingsRepository', () {
    test('stores, overwrites and reads values', () async {
      expect(await environment.appSettings.getValue('x'), isNull);
      await environment.appSettings.setValue('x', '1');
      await environment.appSettings.setValue('x', '2');
      expect(await environment.appSettings.getValue('x'), '2');
      await pumpEventQueue();
      expect(changes, [DataChange.settings, DataChange.settings]);
    });

    test('water goal defaults and ignores invalid stored values', () async {
      expect(await environment.appSettings.waterGoalMl(), AppSettingsRepository.defaultWaterGoalMl);
      await environment.appSettings.setWaterGoalMl(2500);
      expect(await environment.appSettings.waterGoalMl(), 2500);
      await environment.appSettings.setValue(AppSettingsRepository.waterGoalKey, 'abc');
      expect(await environment.appSettings.waterGoalMl(), AppSettingsRepository.defaultWaterGoalMl);
      await environment.appSettings.setValue(AppSettingsRepository.waterGoalKey, '-5');
      expect(await environment.appSettings.waterGoalMl(), AppSettingsRepository.defaultWaterGoalMl);
      expect(() => environment.appSettings.setWaterGoalMl(0), throwsArgumentError);
    });
  });
}
