import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/core/services/app_logger.dart';
import 'package:food_tracker/app/core/utils/body_format.dart';
import 'package:food_tracker/data/models/nutrients.dart';
import 'package:food_tracker/data/models/nutrition_goal.dart';
import 'package:food_tracker/data/models/statistics.dart';
import 'package:food_tracker/data/repositories/statistics_repository.dart';
import 'package:food_tracker/modules/statistics/calendar_controller.dart';
import 'package:food_tracker/modules/statistics/statistics_controller.dart';
import 'package:get/get.dart';

import '../helpers/test_app.dart';
import '../helpers/test_environment.dart';

class _FailingStatistics extends Fake implements StatisticsRepository {
  @override
  Future<List<DayNutrition>> dailyNutrition(int startDayKey, int endDayKey) => Future.error(StateError('db locked'));

  @override
  Future<MealBreakdownSummary> mealBreakdown(int startDayKey, int endDayKey) async => const MealBreakdownSummary([]);

  @override
  Future<List<TopFood>> topFoods(int startDayKey, int endDayKey, {int limit = 5}) async => const [];

  @override
  Future<List<int>> trackedDays({required int upTo}) async => const [];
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
    await environment.goals.saveFrom(const NutritionGoal(effectiveFromDayKey: 20261101, calories: 2000));
    await environment.entries.add(sampleEntry(title: 'Lunch', at: DateTime(2026, 12, 10, 13), calories: 2000));
    await environment.entries.add(sampleEntry(title: 'Lunch', at: DateTime(2026, 12, 3, 13), calories: 1500));
    await environment.entries.add(sampleEntry(title: 'Snack', mealType: null, at: DateTime(2026, 12, 9, 16), calories: null));
  });

  tearDown(() {
    AppLogger.sink = originalSink;
    Get.reset();
  });

  Future<T> started<T extends GetxController>(T controller) async {
    controller.onInit();
    await pumpEventQueue();
    addTearDown(() async {
      await pumpEventQueue();
      controller.onClose();
    });
    return controller;
  }

  group('StatisticsController', () {
    Future<StatisticsController> create({StatisticsRepository? statistics}) => started(
          StatisticsController(
            statistics: statistics ?? environment.statistics,
            goals: environment.goals,
            steps: environment.steps,
            notifier: environment.notifier,
            clock: () => testNow,
          ),
        );

    test('loads the week with comparison, meals, top foods and streak', () async {
      final controller = await create();
      expect(controller.isLoading, isFalse);
      expect(controller.errorKey, isNull);
      final current = controller.current!;
      expect(current.range.startDayKey, 20261205);
      expect(current.trackedDays, 2);
      expect(current.average(NutrientKey.calories).average, 2000);
      expect(current.incompleteCalorieDays, 1);
      expect(current.statuses[20261210], DayGoalStatus.achieved);
      expect(current.statuses[20261209], DayGoalStatus.incomplete);
      expect(controller.comparison!.previous.trackedDays, 1);
      expect(controller.comparison!.delta(NutrientKey.calories), 500);
      expect(controller.meals.meals.map((meal) => meal.mealType), [MealType.breakfast, null]);
      expect(controller.topFoods.map((food) => food.title), ['Lunch', 'Snack']);
      expect(controller.streak.current, 2);
      expect(controller.streak.longest, 2);
      expect(logs, isEmpty);
    });

    test('switches range and ignores unsupported ones', () async {
      final controller = await create();
      var rangeUpdates = 0;
      controller.addListenerId(StatisticsController.rangeId, () => rangeUpdates++);
      controller.setRange(ChartRange.week);
      controller.setRange(ChartRange.year);
      expect(rangeUpdates, 0);
      controller.setRange(ChartRange.month);
      await pumpEventQueue();
      expect(rangeUpdates, 1);
      expect(controller.range, ChartRange.month);
      expect(controller.current!.totalDays, 30);
      expect(controller.current!.trackedDays, 3);
      expect(controller.comparison!.previous.trackedDays, 0);
    });

    test('reloads when entries change', () async {
      final controller = await create();
      await environment.entries.add(sampleEntry(title: 'Dinner', at: DateTime(2026, 12, 11, 19), calories: 300));
      await pumpEventQueue();
      expect(controller.current!.trackedDays, 3);
      expect(controller.streak.current, 3);
    });

    test('logs and shows an error when loading fails', () async {
      final controller = await create(statistics: _FailingStatistics());
      expect(controller.isLoading, isFalse);
      expect(controller.errorKey, 'error_database');
      expect(controller.current, isNull);
      expect(logs.single, contains('[ERROR]'));
      expect(logs.single, contains('StatisticsController'));
    });
  });

  group('CalendarController', () {
    Future<CalendarController> create({StatisticsRepository? statistics, int firstWeekday = DateTime.saturday}) => started(
          CalendarController(
            statistics: statistics ?? environment.statistics,
            goals: environment.goals,
            water: environment.water,
            notifier: environment.notifier,
            clock: () => testNow,
            firstWeekday: firstWeekday,
          ),
        );

    test('builds a Saturday first month grid', () async {
      final controller = await create();
      expect(controller.month, DateTime(2026, 12));
      expect(controller.selectedDay, testToday);
      expect(controller.weekdayOrder, [6, 7, 1, 2, 3, 4, 5]);
      final cells = controller.cells;
      expect(cells, hasLength(35));
      expect(cells.take(3), everyElement(isNull));
      expect(cells[3], 20261201);
      expect(cells[33], 20261231);
      expect(cells.last, isNull);
    });

    test('a Monday first grid shifts the leading blanks', () async {
      final controller = await create(firstWeekday: DateTime.monday);
      expect(controller.weekdayOrder, [1, 2, 3, 4, 5, 6, 7]);
      expect(controller.cells.first, isNull);
      expect(controller.cells[1], 20261201);
    });

    test('loads statuses, water and the selected day', () async {
      await environment.water.add(250, at: DateTime(2026, 12, 10, 9));
      await environment.water.add(500, at: DateTime(2026, 12, 10, 12));
      final controller = await create();
      expect(controller.statusFor(20261210), DayGoalStatus.achieved);
      expect(controller.statusFor(20261209), DayGoalStatus.incomplete);
      expect(controller.statusFor(20261203), DayGoalStatus.missed);
      expect(controller.statusFor(20261201), DayGoalStatus.notTracked);
      expect(controller.selectedNutrition, isNull);
      expect(controller.selectedStatus, DayGoalStatus.notTracked);
      controller.select(20261210);
      expect(controller.selectedDay, 20261210);
      expect(controller.selectedNutrition!.entryCount, 1);
      expect(controller.selectedWater, 750);
      expect(controller.selectedGoal!.calories, 2000);
      expect(controller.streak.current, 2);
    });

    test('moves between months without passing the current one', () async {
      final controller = await create();
      expect(controller.canGoNext, isFalse);
      controller.nextMonth();
      expect(controller.month, DateTime(2026, 12));
      controller.previousMonth();
      await pumpEventQueue();
      expect(controller.month, DateTime(2026, 11));
      expect(controller.selectedDay, 20261101);
      expect(controller.canGoNext, isTrue);
      expect(controller.days, isEmpty);
      controller.select(20261210);
      expect(controller.selectedDay, 20261101);
      controller.select(20261115);
      expect(controller.selectedDay, 20261115);
      controller.goToToday();
      await pumpEventQueue();
      expect(controller.month, DateTime(2026, 12));
      expect(controller.selectedDay, testToday);
      expect(controller.statusFor(20261210), DayGoalStatus.achieved);
      controller.select(20261201);
      controller.goToToday();
      expect(controller.selectedDay, testToday);
      controller.previousMonth();
      controller.nextMonth();
      expect(controller.month, DateTime(2026, 12));
      expect(controller.selectedDay, testToday);
    });

    test('crosses the year boundary', () async {
      final controller = await create();
      for (var index = 0; index < 12; index++) {
        controller.previousMonth();
      }
      await pumpEventQueue();
      expect(controller.month, DateTime(2025, 12));
      controller.nextMonth();
      expect(controller.month, DateTime(2026));
      expect(controller.monthStart, 20260101);
      expect(controller.monthEnd, 20260131);
    });

    test('reloads when water or entries change', () async {
      final controller = await create();
      await environment.water.add(300, at: DateTime(2026, 12, 11, 9));
      await environment.entries.add(sampleEntry(at: DateTime(2026, 12, 11, 9), calories: 1900));
      await pumpEventQueue();
      expect(controller.selectedWater, 300);
      expect(controller.selectedStatus, DayGoalStatus.achieved);
      expect(controller.streak.current, 3);
    });

    test('logs and shows an error when loading fails', () async {
      final controller = await create(statistics: _FailingStatistics());
      expect(controller.errorKey, 'error_database');
      expect(controller.isLoading, isFalse);
      expect(logs.single, contains('CalendarController'));
    });
  });
}
