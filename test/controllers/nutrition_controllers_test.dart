import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/core/services/app_logger.dart';
import 'package:food_tracker/data/models/food_entry.dart';
import 'package:food_tracker/data/models/goal_progress.dart';
import 'package:food_tracker/data/models/nutrients.dart';
import 'package:food_tracker/data/models/nutrition_goal.dart';
import 'package:food_tracker/data/repositories/food_entry_repository.dart';
import 'package:food_tracker/data/repositories/goal_repository.dart';
import 'package:food_tracker/modules/dashboard/dashboard_controller.dart';
import 'package:food_tracker/modules/home/home_controller.dart';
import 'package:food_tracker/modules/nutrition/goals_controller.dart';
import 'package:get/get.dart';

import '../helpers/test_app.dart';
import '../helpers/test_environment.dart';

class _FailingEntries extends Fake implements FoodEntryRepository {
  @override
  Future<List<FoodEntry>> entriesForDay(int dayKey) => Future.error(StateError('db locked'));
}

class _FailingGoals extends Fake implements GoalRepository {
  @override
  Future<NutritionGoal?> goalFor(int dayKey) => Future.error(StateError('db locked'));

  @override
  Future<List<NutritionGoal>> history() => Future.error(StateError('db locked'));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late TestEnvironment environment;
  late List<String> logs;
  late LogSink originalSink;

  setUp(() async {
    resetGetX();
    environment = await TestEnvironment.create();
    logs = [];
    originalSink = AppLogger.sink;
    AppLogger.sink = logs.add;
  });

  tearDown(() {
    AppLogger.sink = originalSink;
    Get.reset();
  });

  group('GoalsController', () {
    Future<GoalsController> createController({GoalRepository? goals, DateTime Function()? clock}) async {
      final controller = GoalsController(goals ?? environment.goals, environment.appSettings, clock: clock ?? () => testNow);
      controller.onInit();
      await pumpEventQueue();
      addTearDown(controller.onClose);
      return controller;
    }

    test('loads empty fields and the default water goal', () async {
      final controller = await createController();
      expect(controller.isLoading, isFalse);
      expect(controller.targetControllers[NutrientKey.calories]!.text, isEmpty);
      expect(controller.waterController.text, '2000');
      expect(controller.history, isEmpty);
    });

    test('loads the goal active today, formatting whole numbers without decimals', () async {
      await environment.goals.saveFrom(const NutritionGoal(effectiveFromDayKey: 20261201, calories: 2000, protein: 92.5));
      await environment.goals.saveFrom(const NutritionGoal(effectiveFromDayKey: 20261220, calories: 1500));
      await environment.appSettings.setWaterGoalMl(2750);
      final controller = await createController();
      expect(controller.targetControllers[NutrientKey.calories]!.text, '2000');
      expect(controller.targetControllers[NutrientKey.protein]!.text, '92.5');
      expect(controller.targetControllers[NutrientKey.fat]!.text, isEmpty);
      expect(controller.waterController.text, '2750');
      expect(controller.history.map((goal) => goal.effectiveFromDayKey), [20261220, 20261201]);
    });

    test('validates targets and the water goal', () async {
      final controller = await createController();
      expect(controller.validateTarget(NutrientKey.calories, ''), isNull);
      expect(controller.validateTarget(NutrientKey.calories, '0'), isNotNull);
      expect(controller.validateTarget(NutrientKey.calories, 'abc'), isNotNull);
      expect(controller.validateTarget(NutrientKey.calories, '٢٠٠٠'), isNull);
      expect(controller.validateWater(''), isNotNull);
      expect(controller.validateWater('100'), 'validation_water_goal_min');
      expect(controller.validateWater('250'), isNull);
      expect(controller.validateWater('10001'), isNotNull);
    });

    test('saving from today keeps earlier goals and stores the water goal', () async {
      await environment.goals.saveFrom(const NutritionGoal(effectiveFromDayKey: 20261201, calories: 2200));
      final controller = await createController();
      controller.targetControllers[NutrientKey.calories]!.text = '1800';
      controller.targetControllers[NutrientKey.protein]!.text = '';
      controller.waterController.text = '3000';
      expect(await controller.save(), isTrue);

      expect((await environment.goals.goalFor(20261205))!.calories, 2200);
      expect((await environment.goals.goalFor(testToday))!.calories, 1800);
      expect((await environment.goals.goalFor(testToday))!.protein, isNull);
      expect(await environment.appSettings.waterGoalMl(), 3000);
      expect(controller.history, hasLength(2));
      expect(controller.isSaving, isFalse);
    });

    test('invalid input is not saved and shows errors', () async {
      final controller = await createController();
      var bodyUpdates = 0;
      controller.addListenerId(GoalsController.bodyId, () => bodyUpdates++);
      controller.targetControllers[NutrientKey.fat]!.text = '-1';
      expect(await controller.save(), isFalse);
      expect(controller.showErrors, isTrue);
      expect(bodyUpdates, 1);
      expect(await environment.goals.history(), isEmpty);
    });

    test('load failures are logged and shown as an error state', () async {
      final controller = await createController(goals: _FailingGoals());
      expect(controller.errorKey, 'error_database');
      expect(controller.isLoading, isFalse);
      expect(logs.single, contains('Controller: GoalsController'));
      expect(logs.single, contains('Function: load'));
    });
  });

  group('DashboardController', () {
    late DateTime now;

    Future<DashboardController> createController({FoodEntryRepository? entries}) async {
      final controller = DashboardController(
        entries: entries ?? environment.entries,
        goals: environment.goals,
        water: environment.water,
        settings: environment.appSettings,
        plans: environment.plans,
        weight: environment.weight,
        fasting: environment.fasting,
        notifier: environment.notifier,
        clock: () => now,
      );
      controller.onInit();
      await pumpEventQueue();
      addTearDown(controller.onClose);
      return controller;
    }

    setUp(() {
      now = testNow;
      environment.waterClock = () => now;
    });

    test('summarises today against the goal and never counts unknown values as zero', () async {
      await environment.goals.saveFrom(const NutritionGoal(effectiveFromDayKey: 20261201, calories: 2000, protein: 100));
      await environment.entries.add(sampleEntry(title: 'Eggs', calories: 300, protein: 20, at: DateTime(2026, 12, 11, 8)));
      await environment.entries.add(sampleEntry(title: 'Mystery', calories: null, protein: null, mealType: MealType.lunch, at: DateTime(2026, 12, 11, 12)));
      await environment.entries.add(sampleEntry(title: 'Yesterday', calories: 900, at: DateTime(2026, 12, 10, 12)));

      final controller = await createController();

      expect(controller.isLoading, isFalse);
      expect(controller.dayKey, testToday);
      expect(controller.entries.map((entry) => entry.title), ['Eggs', 'Mystery']);
      final calories = controller.progress[NutrientKey.calories];
      expect(calories.status, GoalStatus.inProgress);
      expect(calories.consumed, 300);
      expect(calories.remaining, 1700);
      expect(calories.isIncomplete, isTrue);
      expect(controller.progress[NutrientKey.fat].status, GoalStatus.noTarget);
      expect(controller.water.goalMl, 2000);
      expect(controller.water.totalMl, 0);
    });

    test('meal overview lists every meal in order with counts and totals', () async {
      await environment.entries.add(sampleEntry(mealType: MealType.dinner, calories: 500));
      await environment.entries.add(sampleEntry(mealType: MealType.breakfast, calories: 200));
      await environment.entries.add(sampleEntry(mealType: MealType.breakfast, calories: 100));
      await environment.entries.add(sampleEntry(mealType: null, calories: 50));
      final controller = await createController();
      expect(controller.meals.map((meal) => meal.mealType), MealType.values);
      final breakfast = controller.meals.firstWhere((meal) => meal.mealType == MealType.breakfast);
      expect(breakfast.entryCount, 2);
      expect(breakfast.summary[NutrientKey.calories].sum, 300);
      expect(controller.meals.firstWhere((meal) => meal.mealType == MealType.lunch).entryCount, 0);
      expect(controller.summary[NutrientKey.calories].sum, 850);
    });

    test('recent entries are newest first and limited', () async {
      for (var hour = 6; hour < 13; hour++) {
        await environment.entries.add(sampleEntry(title: 'At $hour', at: DateTime(2026, 12, 11, hour)));
      }
      final controller = await createController();
      expect(controller.recentEntries.map((entry) => entry.title), ['At 12', 'At 11', 'At 10', 'At 9', 'At 8']);
    });

    test('adding water updates only the water section and can be undone', () async {
      final controller = await createController();
      var waterUpdates = 0;
      var nutritionUpdates = 0;
      controller.addListenerId(DashboardController.waterId, () => waterUpdates++);
      controller.addListenerId(DashboardController.nutritionId, () => nutritionUpdates++);

      expect(await controller.addWater(250), isTrue);
      await pumpEventQueue();
      expect(controller.water.totalMl, 250);
      expect(controller.isAddingWater, isFalse);
      expect(waterUpdates, greaterThanOrEqualTo(2));
      expect(nutritionUpdates, 0);

      final id = (await environment.database.select(environment.database.waterLogs).getSingle()).id;
      await controller.undoWater(id);
      await pumpEventQueue();
      expect(controller.water.totalMl, 0);
    });

    test('rejects invalid water amounts without saving', () async {
      final controller = await createController();
      expect(await controller.addWater(0), isFalse);
      expect(await controller.addWater(6000), isFalse);
      expect(await environment.water.totalForDay(testToday), 0);
    });

    test('reloads nutrition when entries or goals change', () async {
      final controller = await createController();
      var mealUpdates = 0;
      controller.addListenerId(DashboardController.mealsId, () => mealUpdates++);
      await environment.entries.add(sampleEntry(calories: 400));
      await pumpEventQueue();
      expect(controller.summary[NutrientKey.calories].sum, 400);
      expect(controller.progress.hasGoal, isFalse);

      await environment.goals.saveFrom(const NutritionGoal(effectiveFromDayKey: testToday, calories: 1600));
      await pumpEventQueue();
      expect(controller.progress[NutrientKey.calories].remaining, 1200);
      expect(mealUpdates, 2);
    });

    test('reloads water when the water goal changes', () async {
      final controller = await createController();
      await environment.appSettings.setWaterGoalMl(3000);
      await pumpEventQueue();
      expect(controller.water.goalMl, 3000);
    });

    test('moves to the new day when the app resumes after midnight', () async {
      await environment.entries.add(sampleEntry(calories: 400));
      final controller = await createController();
      expect(controller.entries, hasLength(1));

      controller.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await pumpEventQueue();
      expect(controller.dayKey, testToday);

      now = DateTime(2026, 12, 12, 0, 5);
      controller.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await pumpEventQueue();
      expect(controller.dayKey, 20261212);
      expect(controller.entries, isEmpty);
      expect(controller.progress[NutrientKey.calories].status, GoalStatus.noTarget);
    });

    test('a data change after midnight also rolls the day over', () async {
      final controller = await createController();
      now = DateTime(2026, 12, 12, 7);
      await controller.addWater(500);
      await pumpEventQueue();
      expect(controller.dayKey, 20261212);
      expect(controller.water.totalMl, 500);
    });

    test('load failures are logged and shown without breaking water', () async {
      await environment.water.add(300);
      final controller = await createController(entries: _FailingEntries());
      expect(controller.errorKey, 'error_database');
      expect(controller.isLoading, isFalse);
      expect(controller.water.totalMl, 300);
      expect(logs.single, contains('Controller: DashboardController'));
      expect(logs.single, contains('Function: loadNutrition'));
    });

    test('see all switches the home tab to the diary', () async {
      final home = Get.put(HomeController());
      final controller = await createController();
      controller.openDiary();
      expect(home.currentIndex, DashboardController.diaryTabIndex);
    });
  });
}
