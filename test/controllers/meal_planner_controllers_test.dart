import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/core/services/app_logger.dart';
import 'package:food_tracker/data/models/food_template.dart';
import 'package:food_tracker/data/models/goal_progress.dart';
import 'package:food_tracker/data/models/meal_plan.dart';
import 'package:food_tracker/data/models/nutrients.dart';
import 'package:food_tracker/data/models/nutrition_goal.dart';
import 'package:food_tracker/data/repositories/meal_plan_repository.dart';
import 'package:food_tracker/modules/dashboard/dashboard_controller.dart';
import 'package:food_tracker/modules/meal_planner/meal_planner_controller.dart';
import 'package:food_tracker/modules/meal_planner/plan_item_args.dart';
import 'package:food_tracker/modules/meal_planner/plan_item_controller.dart';
import 'package:get/get.dart';

import '../helpers/test_app.dart';
import '../helpers/test_environment.dart';

class _FailingPlans extends Fake implements MealPlanRepository {
  @override
  Future<List<MealPlanItem>> itemsForDay(int dayKey) => Future.error(StateError('db locked'));

  @override
  Future<Map<int, PlanDayOverview>> overviewForRange(int startDayKey, int endDayKey) =>
      Future.error(StateError('db locked'));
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

  Future<FoodTemplate> savedTemplate({String title = 'Greek yogurt'}) async {
    final id = await environment.templates.save(sampleTemplate(title: title));
    return (await environment.templates.getById(id))!;
  }

  Future<int> plan(int dayKey, {MealType mealType = MealType.breakfast, FoodTemplate? template}) async =>
      environment.plans.addItem(
        MealPlanItem.fromTemplate(template ?? await savedTemplate(), dayKey: dayKey, mealType: mealType),
      );

  group('MealPlannerController', () {
    Future<MealPlannerController> createController({int? initialDayKey, MealPlanRepository? plans}) async {
      final controller = MealPlannerController(
        plans: plans ?? environment.plans,
        goals: environment.goals,
        notifier: environment.notifier,
        initialDayKey: initialDayKey,
        clock: () => testNow,
      );
      controller.onInit();
      await pumpEventQueue();
      addTearDown(controller.onClose);
      return controller;
    }

    test('opens today in a Saturday-first week with every meal listed', () async {
      final controller = await createController();
      expect(controller.selectedDayKey, testToday);
      expect(controller.week.startDayKey, 20261205);
      expect(controller.week.endDayKey, 20261211);
      expect(controller.weekDays, hasLength(7));
      expect(controller.groups.map((group) => group.mealType), MealType.values);
      expect(controller.isFutureDay, isFalse);
      expect(controller.isLoading, isFalse);
    });

    test('opens an initial day when given one', () async {
      final controller = await createController(initialDayKey: 20261215);
      expect(controller.selectedDayKey, 20261215);
      expect(controller.week.startDayKey, 20261212);
      expect(controller.isFutureDay, isTrue);
    });

    test('compares planned totals with the goal for that day', () async {
      await environment.goals.saveFrom(const NutritionGoal(effectiveFromDayKey: 20261201, calories: 1000));
      final template = await savedTemplate();
      await plan(testToday, template: template);
      await plan(testToday, template: template, mealType: MealType.dinner);
      final controller = await createController();
      final calories = controller.progress[NutrientKey.calories];
      expect(controller.plannedSummary[NutrientKey.calories].sum, 180);
      expect(calories.target, 1000);
      expect(calories.remaining, 820);
      expect(controller.groups.firstWhere((group) => group.mealType == MealType.dinner).items, hasLength(1));
      expect(controller.weekOverview[testToday]!.itemCount, 2);
    });

    test('selecting a day in the same week reloads only that day', () async {
      final controller = await createController();
      var weekUpdates = 0;
      controller.addListenerId(MealPlannerController.weekId, () => weekUpdates++);
      await plan(20261209);
      await pumpEventQueue();
      weekUpdates = 0;

      controller.selectDay(20261209);
      await pumpEventQueue();
      expect(controller.items, hasLength(1));
      expect(weekUpdates, 1);
    });

    test('changing week moves the selection by seven days and reloads the overview', () async {
      await plan(20261218);
      final controller = await createController();
      controller.changeWeek(1);
      await pumpEventQueue();
      expect(controller.selectedDayKey, 20261218);
      expect(controller.week.startDayKey, 20261212);
      expect(controller.weekOverview.keys, [20261218]);
      controller.goToToday();
      await pumpEventQueue();
      expect(controller.selectedDayKey, testToday);
    });

    test('logging today creates a diary entry and the plan reloads', () async {
      final id = await plan(testToday);
      final controller = await createController();
      expect(await controller.logItem(controller.items.single), isTrue);
      await pumpEventQueue();
      expect(controller.items.single.id, id);
      expect(controller.items.single.isConsumed, isTrue);
      expect(controller.plannedCount, 0);
      final entries = await environment.entries.entriesForDay(testToday);
      expect(entries.single.consumedAt, testNow);
      expect(controller.busyItems, isEmpty);
    });

    test('a future day cannot be logged', () async {
      await plan(20261213);
      final controller = await createController(initialDayKey: 20261213);
      expect(await controller.logItem(controller.items.single), isFalse);
      expect(await environment.entries.entriesForDay(20261213), isEmpty);
    });

    test('logging an item already logged elsewhere refreshes instead of duplicating', () async {
      final id = await plan(testToday);
      final controller = await createController();
      final stale = controller.items.single;
      await environment.plans.markConsumed(id, consumedAt: testNow);
      expect(await controller.logItem(stale), isFalse);
      expect((await environment.entries.entriesForDay(testToday)), hasLength(1));
    });

    test('marking as not eaten removes the entry', () async {
      await plan(testToday);
      final controller = await createController();
      await controller.logItem(controller.items.single);
      await pumpEventQueue();
      expect(await controller.revertItem(controller.items.single, confirm: false), isTrue);
      await pumpEventQueue();
      expect(controller.items.single.isPlanned, isTrue);
      expect(await environment.entries.entriesForDay(testToday), isEmpty);
      expect(await controller.revertItem(controller.items.single, confirm: false), isFalse);
    });

    test('delete and undo restore the item', () async {
      await plan(testToday);
      final controller = await createController();
      final deleted = await controller.deleteItem(controller.items.single);
      await pumpEventQueue();
      expect(controller.items, isEmpty);
      await controller.undoDelete(deleted!);
      await pumpEventQueue();
      expect(controller.items, hasLength(1));
    });

    test('copies the selected day to another day', () async {
      await plan(testToday);
      final controller = await createController();
      expect(await controller.copyDayTo(20261212), 1);
      expect(await controller.copyDayTo(testToday), 0);
      expect(await environment.plans.itemsForDay(20261212), hasLength(1));
    });

    test('reloads when goals change', () async {
      final controller = await createController();
      expect(controller.progress[NutrientKey.calories].status, GoalStatus.noTarget);
      await environment.goals.saveFrom(const NutritionGoal(effectiveFromDayKey: testToday, calories: 2000));
      await pumpEventQueue();
      expect(controller.progress[NutrientKey.calories].target, 2000);
    });

    test('deleting the logged entry from the diary shows the entry as missing', () async {
      final id = await plan(testToday);
      final controller = await createController();
      final entryId = await environment.plans.markConsumed(id, consumedAt: testNow);
      await environment.entries.delete(entryId);
      await pumpEventQueue();
      expect(controller.items.single.isEntryMissing, isTrue);
    });

    test('load failures are logged and shown', () async {
      final controller = await createController(plans: _FailingPlans());
      expect(controller.errorKey, 'error_database');
      expect(logs.where((log) => log.contains('Controller: MealPlannerController')), hasLength(2));
    });
  });

  group('PlanItemController', () {
    Future<PlanItemController> createController(PlanItemArgs args) async {
      final controller = PlanItemController(
        args: args,
        plans: environment.plans,
        templates: environment.templates,
        debounce: Duration.zero,
      );
      controller.onInit();
      await pumpEventQueue();
      addTearDown(controller.onClose);
      return controller;
    }

    test('lists saved foods and filters them by search', () async {
      await savedTemplate(title: 'Greek yogurt');
      await savedTemplate(title: 'Lentil soup');
      final controller = await createController(const PlanItemArgs.create(dayKey: 20261212, mealType: MealType.lunch));
      expect(controller.templates, hasLength(2));
      expect(controller.hasDraft, isFalse);
      controller.onQueryChanged('lentil');
      await pumpEventQueue(times: 20);
      expect(controller.templates.map((template) => template.title), ['Lentil soup']);
    });

    test('choosing a food builds a draft with its default portion and a live preview', () async {
      final template = await savedTemplate();
      final controller = await createController(const PlanItemArgs.create(dayKey: 20261212, mealType: MealType.lunch));
      var previewUpdates = 0;
      controller.addListenerId(PlanItemController.previewId, () => previewUpdates++);
      await controller.selectTemplate(template);
      expect(controller.quantityController.text, '150');
      expect(controller.unit, NutritionUnit.gram);
      expect(controller.preview!.totals.calories, 90);
      controller.quantityController.text = '300';
      expect(previewUpdates, greaterThan(0));
      expect(controller.preview!.totals.calories, 180);
      expect(controller.availableUnits, [NutritionUnit.gram]);
    });

    test('saves a new planned item on the requested day and meal', () async {
      final template = await savedTemplate();
      final controller = await createController(const PlanItemArgs.create(dayKey: 20261212, mealType: MealType.lunch));
      await controller.selectTemplate(template);
      controller.setMealType(MealType.dinner);
      controller.quantityController.text = '200';
      expect(await controller.save(), isTrue);
      final item = (await environment.plans.itemsForDay(20261212)).single;
      expect(item.mealType, MealType.dinner);
      expect(item.plannedQuantity, 200);
      expect(item.totals.calories, 120);
    });

    test('an invalid amount is not saved', () async {
      final template = await savedTemplate();
      final controller = await createController(const PlanItemArgs.create(dayKey: 20261212, mealType: MealType.lunch));
      expect(await controller.save(), isFalse);
      await controller.selectTemplate(template);
      controller.quantityController.text = '-3';
      expect(await controller.save(), isFalse);
      expect(controller.showErrors, isTrue);
      expect(await environment.plans.itemsForDay(20261212), isEmpty);
    });

    test('an empty amount plans one reference amount', () async {
      final template = await savedTemplate();
      final controller = await createController(const PlanItemArgs.create(dayKey: 20261212, mealType: MealType.lunch));
      await controller.selectTemplate(template);
      controller.quantityController.text = '';
      expect(await controller.save(), isTrue);
      final item = (await environment.plans.itemsForDay(20261212)).single;
      expect(item.plannedQuantity, isNull);
      expect(item.totals.calories, 60);
    });

    test('clearing the selection goes back to the list', () async {
      final template = await savedTemplate();
      final controller = await createController(const PlanItemArgs.create(dayKey: 20261212, mealType: MealType.lunch));
      await controller.selectTemplate(template);
      controller.clearSelection();
      expect(controller.hasDraft, isFalse);
    });

    test('editing loads the item and saves a new portion', () async {
      final id = await plan(20261212);
      final controller = await createController(PlanItemArgs.edit(id));
      expect(controller.hasDraft, isTrue);
      expect(controller.quantityController.text, '150');
      controller.clearSelection();
      expect(controller.hasDraft, isTrue);
      controller.quantityController.text = '50';
      controller.setMealType(MealType.snack);
      expect(await controller.save(), isTrue);
      final item = (await environment.plans.getItem(id))!;
      expect(item.totals.calories, 30);
      expect(item.mealType, MealType.snack);
    });

    test('a logged or missing item cannot be edited', () async {
      final id = await plan(testToday);
      await environment.plans.markConsumed(id, consumedAt: testNow);
      final logged = await createController(PlanItemArgs.edit(id));
      expect(logged.errorKey, 'planner_already_logged');
      final missing = await createController(const PlanItemArgs.edit(999));
      expect(missing.errorKey, 'planner_item_missing');
    });

    test('an item logged while editing is not overwritten', () async {
      final id = await plan(testToday);
      final controller = await createController(PlanItemArgs.edit(id));
      await environment.plans.markConsumed(id, consumedAt: testNow);
      controller.quantityController.text = '10';
      expect(await controller.save(), isFalse);
      expect((await environment.plans.getItem(id))!.plannedQuantity, 150);
    });
  });

  group('DashboardController plan', () {
    Future<DashboardController> createController() async {
      final controller = DashboardController(
        entries: environment.entries,
        goals: environment.goals,
        water: environment.water,
        settings: environment.appSettings,
        plans: environment.plans,
        weight: environment.weight,
        fasting: environment.fasting,
        notifier: environment.notifier,
        clock: () => testNow,
      );
      controller.onInit();
      await pumpEventQueue();
      addTearDown(controller.onClose);
      return controller;
    }

    test('shows only items still planned for today', () async {
      final template = await savedTemplate();
      final logged = await plan(testToday, template: template);
      await plan(testToday, template: template, mealType: MealType.dinner);
      await plan(20261212, template: template);
      await environment.plans.markConsumed(logged, consumedAt: testNow);
      final controller = await createController();
      expect(controller.plannedItems.map((item) => item.mealType), [MealType.dinner]);
      expect(controller.summary[NutrientKey.calories].sum, 90);
    });

    test('logging from the dashboard counts it as eaten and removes it from the plan card', () async {
      final id = await plan(testToday);
      final controller = await createController();
      expect(controller.summary.isEmpty, isTrue);
      expect(await controller.logPlanItem(id), isTrue);
      await pumpEventQueue();
      expect(controller.plannedItems, isEmpty);
      expect(controller.summary[NutrientKey.calories].sum, 90);
      expect(await controller.logPlanItem(id), isFalse);
      expect(await environment.entries.entriesForDay(testToday), hasLength(1));
    });

    test('plan changes reload the card', () async {
      final controller = await createController();
      var planUpdates = 0;
      controller.addListenerId(DashboardController.planId, () => planUpdates++);
      await plan(testToday);
      await pumpEventQueue();
      expect(controller.plannedItems, hasLength(1));
      expect(planUpdates, 1);
    });
  });
}
