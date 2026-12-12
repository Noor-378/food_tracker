import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/core/services/app_logger.dart';
import 'package:food_tracker/app/core/utils/body_format.dart';
import 'package:food_tracker/data/models/body_tracking.dart';
import 'package:food_tracker/data/repositories/weight_repository.dart';
import 'package:food_tracker/modules/body/measurements_controller.dart';
import 'package:food_tracker/modules/body/units_controller.dart';
import 'package:food_tracker/modules/body/water_controller.dart';
import 'package:food_tracker/modules/body/weight_controller.dart';
import 'package:food_tracker/modules/dashboard/dashboard_controller.dart';
import 'package:get/get.dart';

import '../helpers/test_app.dart';
import '../helpers/test_environment.dart';

class _FailingWeight extends Fake implements WeightRepository {
  @override
  Future<WeightSummary> summary({double? targetWeightKg}) => Future.error(StateError('db locked'));

  @override
  Future<List<WeightLog>> recent({int limit = 50, int offset = 0}) => Future.error(StateError('db locked'));

  @override
  Future<List<DailyValue>> dailyLatest(int startDayKey, int endDayKey) => Future.error(StateError('db locked'));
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

  Future<T> started<T extends GetxController>(T controller) async {
    controller.onInit();
    await pumpEventQueue();
    addTearDown(() async {
      await pumpEventQueue();
      controller.onClose();
    });
    return controller;
  }

  group('WaterController', () {
    Future<WaterController> create() => started(
          WaterController(
            water: environment.water,
            settings: environment.appSettings,
            notifier: environment.notifier,
            clock: () => testNow,
          ),
        );

    test('loads today and the last week', () async {
      await environment.water.add(250, at: DateTime(2026, 12, 11, 8));
      await environment.water.add(2000, at: DateTime(2026, 12, 9, 8));
      await environment.water.add(900, at: DateTime(2026, 11, 1, 8));
      final controller = await create();
      expect(controller.logs, hasLength(1));
      expect(controller.progress.totalMl, 250);
      expect(controller.progress.goalMl, 2000);
      expect(controller.rangeStart, 20261205);
      expect(controller.stats.trackedDays, 2);
      expect(controller.stats.daysReached, 1);
      expect(controller.stats.averageMl, 1125);
    });

    test('changing the range reloads only the history section', () async {
      await environment.water.add(900, at: DateTime(2026, 11, 20, 8));
      final controller = await create();
      var todayUpdates = 0;
      controller.addListenerId(WaterController.todayId, () => todayUpdates++);
      controller.setRange(ChartRange.month);
      await pumpEventQueue();
      expect(controller.rangeStart, 20261112);
      expect(controller.stats.trackedDays, 1);
      expect(todayUpdates, 0);
      controller.setRange(ChartRange.month);
    });

    test('adds, deletes and restores water', () async {
      final controller = await create();
      expect(await controller.addWater(330), isTrue);
      await pumpEventQueue();
      expect(controller.progress.totalMl, 330);
      final log = controller.logs.single;
      expect(await controller.deleteLog(log), isTrue);
      await pumpEventQueue();
      expect(controller.logs, isEmpty);
      await controller.undoDelete(log);
      await pumpEventQueue();
      expect(controller.progress.totalMl, 330);
      expect(await controller.addWater(0), isFalse);
      expect(await controller.addWater(5001), isFalse);
    });

    test('reloads when the water goal changes', () async {
      final controller = await create();
      await environment.appSettings.setWaterGoalMl(3000);
      await pumpEventQueue();
      expect(controller.progress.goalMl, 3000);
      expect(controller.stats.goalMl, 3000);
    });
  });

  group('WeightController', () {
    Future<WeightController> create({WeightRepository? weight, int pageSize = 50}) => started(
          WeightController(
            weight: weight ?? environment.weight,
            profile: environment.profile,
            settings: environment.appSettings,
            notifier: environment.notifier,
            clock: () => testNow,
            pageSize: pageSize,
          ),
        );

    test('loads the summary, chart, list and BMI', () async {
      await environment.profile.save(const UserProfile(heightCm: 180, targetWeightKg: 75));
      await environment.weight.add(WeightLog.at(weightKg: 84, loggedAt: DateTime(2026, 11, 1, 7)));
      await environment.weight.add(WeightLog.at(weightKg: 81, loggedAt: DateTime(2026, 12, 10, 7)));
      final controller = await create();
      expect(controller.summary.latest!.weightKg, 81);
      expect(controller.summary.changeFromPrevious, -3);
      expect(controller.summary.remainingToTarget, -6);
      expect(controller.logs, hasLength(2));
      expect(controller.chartPoints, hasLength(2));
      expect(controller.bmi!.value, 25);
      expect(controller.bmi!.category, BmiCategory.overweight);
    });

    test('BMI needs a height', () async {
      await environment.weight.add(WeightLog.at(weightKg: 81, loggedAt: testNow));
      final controller = await create();
      expect(controller.bmi, isNull);
    });

    test('saves in the chosen unit and stores kilograms', () async {
      await environment.appSettings.setWeightUnit(WeightUnit.pound);
      final controller = await create();
      expect(controller.unit, WeightUnit.pound);
      expect(await controller.saveLog(WeightInput(value: '176.4', at: testNow)), isTrue);
      final stored = (await environment.weight.recent()).single;
      expect(stored.weightKg, closeTo(80.01, 0.01));
      expect(controller.displayWeight(stored.weightKg), 176.4);
    });

    test('validates weight, height and dates', () async {
      final controller = await create();
      expect(controller.validateWeight(''), isNotNull);
      expect(controller.validateWeight('1'), 'validation_weight_range');
      expect(controller.validateWeight('80'), isNull);
      expect(controller.validateOptionalWeight(''), isNull);
      expect(controller.validateHeight(''), isNull);
      expect(controller.validateHeight('20'), 'validation_height_range');
      expect(controller.validateHeight('175'), isNull);
      expect(controller.validateDate(testNow.add(const Duration(hours: 1))), 'validation_future_date');
      expect(controller.validateDate(testNow), isNull);
      expect(await controller.saveLog(WeightInput(value: '80', at: testNow.add(const Duration(days: 1)))), isFalse);
      expect(await environment.weight.recent(), isEmpty);
    });

    test('edits, deletes and restores a log', () async {
      final controller = await create();
      await controller.saveLog(WeightInput(value: '80', at: testNow));
      await pumpEventQueue();
      final log = controller.logs.single;
      await controller.saveLog(WeightInput(id: log.id, value: '79.5', at: log.loggedAt, notes: 'after run'));
      await pumpEventQueue();
      expect(controller.logs.single.weightKg, 79.5);
      expect(controller.logs.single.notes, 'after run');
      final deleted = await controller.deleteLog(controller.logs.single);
      await pumpEventQueue();
      expect(controller.logs, isEmpty);
      await controller.undoDelete(deleted!);
      await pumpEventQueue();
      expect(controller.logs, hasLength(1));
    });

    test('profile is saved in display units and shown back', () async {
      await environment.appSettings.setLengthUnit(LengthUnit.inch);
      await environment.appSettings.setWeightUnit(WeightUnit.pound);
      final controller = await create();
      expect(await controller.saveProfile(height: '70', target: '165'), isTrue);
      await pumpEventQueue();
      final profile = await environment.profile.get();
      expect(profile.heightCm, closeTo(177.8, 0.01));
      expect(profile.targetWeightKg, closeTo(74.84, 0.01));
      expect(controller.editableHeight(), '70');
      expect(controller.editableTarget(), '165');
      expect(await controller.saveProfile(height: '5', target: ''), isFalse);
    });

    test('pages the log list', () async {
      for (var day = 1; day <= 5; day++) {
        await environment.weight.add(WeightLog.at(weightKg: 80 + day.toDouble(), loggedAt: DateTime(2026, 12, day)));
      }
      final controller = await create(pageSize: 2);
      expect(controller.logs, hasLength(2));
      expect(controller.hasMore, isTrue);
      await controller.loadMore();
      await controller.loadMore();
      expect(controller.logs, hasLength(5));
      expect(controller.hasMore, isFalse);
    });

    test('changing the range reloads the chart', () async {
      await environment.weight.add(WeightLog.at(weightKg: 82, loggedAt: DateTime(2026, 6, 1)));
      final controller = await create();
      expect(controller.chartPoints, isEmpty);
      controller.setRange(ChartRange.year);
      await pumpEventQueue();
      expect(controller.chartPoints, hasLength(1));
    });

    test('changing units reloads the screen', () async {
      final controller = await create();
      await environment.appSettings.setWeightUnit(WeightUnit.pound);
      await pumpEventQueue();
      expect(controller.unit, WeightUnit.pound);
    });

    test('load failures are logged', () async {
      final controller = await create(weight: _FailingWeight());
      expect(controller.errorKey, 'error_database');
      expect(logs.first, contains('Controller: WeightController'));
    });
  });

  group('Measurements controllers', () {
    Future<MeasurementsController> createList() => started(
          MeasurementsController(
            measurements: environment.measurements,
            settings: environment.appSettings,
            notifier: environment.notifier,
            clock: () => testNow,
          ),
        );

    test('saves built-in and custom measurements in the chosen unit', () async {
      await environment.appSettings.setLengthUnit(LengthUnit.inch);
      final controller = await createList();
      expect(controller.lengthUnit, LengthUnit.inch);
      expect(
        await controller.saveMeasurement(MeasurementInput(type: MeasurementType.waist, value: '32', at: testNow)),
        isTrue,
      );
      expect(
        await controller.saveMeasurement(
          MeasurementInput(type: MeasurementType.custom, customName: ' Wrist ', value: '7', at: testNow),
        ),
        isTrue,
      );
      await pumpEventQueue();
      expect(controller.latest, hasLength(2));
      expect(controller.latest.first.latest.valueCm, closeTo(81.28, 0.001));
      expect(controller.customNames, ['Wrist']);
    });

    test('validates the value, custom name and date', () async {
      final controller = await createList();
      expect(controller.validateValue(''), isNotNull);
      expect(controller.validateValue('600'), isNotNull);
      expect(controller.validateValue('80'), isNull);
      expect(controller.validateCustomName(MeasurementType.custom, ''), isNotNull);
      expect(controller.validateCustomName(MeasurementType.waist, ''), isNull);
      expect(controller.validateDate(testNow.add(const Duration(minutes: 1))), isNotNull);
      expect(
        await controller.saveMeasurement(MeasurementInput(type: MeasurementType.custom, value: '7', at: testNow)),
        isFalse,
      );
      expect(controller.latest, isEmpty);
    });

    test('history shows one series with chart points per day', () async {
      await environment.measurements.add(
        BodyMeasurement.at(type: MeasurementType.waist, valueCm: 90, measuredAt: DateTime(2026, 12, 1, 8)),
      );
      await environment.measurements.add(
        BodyMeasurement.at(type: MeasurementType.waist, valueCm: 89, measuredAt: DateTime(2026, 12, 1, 20)),
      );
      await environment.measurements.add(
        BodyMeasurement.at(type: MeasurementType.waist, valueCm: 88, measuredAt: DateTime(2026, 12, 8, 8)),
      );
      await environment.measurements.add(
        BodyMeasurement.at(type: MeasurementType.hips, valueCm: 100, measuredAt: DateTime(2026, 12, 8, 8)),
      );
      final controller = await started(
        MeasurementHistoryController(
          series: const MeasurementSeries(MeasurementType.waist),
          measurements: environment.measurements,
          settings: environment.appSettings,
          notifier: environment.notifier,
          clock: () => testNow,
        ),
      );
      expect(controller.history, hasLength(3));
      expect(controller.chartPoints, const [DailyValue(20261201, 89), DailyValue(20261208, 88)]);
      expect(controller.chartStart, 20261201);
      expect(controller.chartEnd, 20261208);

      final deleted = await controller.deleteMeasurement(controller.history.first);
      await pumpEventQueue();
      expect(controller.history, hasLength(2));
      await controller.undoDelete(deleted!);
      await pumpEventQueue();
      expect(controller.history, hasLength(3));
    });

    test('compare defaults to the last 30 days and supports changing and swapping dates', () async {
      await environment.measurements.add(
        BodyMeasurement.at(type: MeasurementType.waist, valueCm: 90, measuredAt: DateTime(2026, 11, 1)),
      );
      await environment.measurements.add(
        BodyMeasurement.at(type: MeasurementType.waist, valueCm: 87, measuredAt: DateTime(2026, 12, 5)),
      );
      final controller = await started(
        MeasurementCompareController(
          measurements: environment.measurements,
          settings: environment.appSettings,
          clock: () => testNow,
        ),
      );
      expect(controller.firstDayKey, 20261111);
      expect(controller.secondDayKey, testToday);
      expect(controller.rows.single.difference, -3);
      controller.swap();
      await pumpEventQueue();
      expect(controller.rows.single.difference, 3);
      controller.setFirstDay(20261020);
      await pumpEventQueue();
      expect(controller.rows.single.first, isNull);
      controller.setSecondDay(20991231);
      expect(controller.secondDayKey, 20261111);
    });
  });

  group('UnitsController', () {
    test('loads and changes the units', () async {
      await environment.appSettings.setLengthUnit(LengthUnit.inch);
      final controller = await started(UnitsController(environment.appSettings));
      expect(controller.lengthUnit, LengthUnit.inch);
      expect(controller.weightUnit, WeightUnit.kilogram);
      await controller.changeWeightUnit(WeightUnit.pound);
      await controller.changeLengthUnit(LengthUnit.centimeter);
      expect(await environment.appSettings.weightUnit(), WeightUnit.pound);
      expect(await environment.appSettings.lengthUnit(), LengthUnit.centimeter);
    });
  });

  group('DashboardController weight', () {
    test('shows the latest weight and reloads on new logs and unit changes', () async {
      final controller = await started(
        DashboardController(
          entries: environment.entries,
          goals: environment.goals,
          water: environment.water,
          settings: environment.appSettings,
          plans: environment.plans,
          weight: environment.weight,
          fasting: environment.fasting,
          notifier: environment.notifier,
          clock: () => testNow,
        ),
      );
      expect(controller.weightSummary.latest, isNull);
      var weightUpdates = 0;
      controller.addListenerId(DashboardController.weightId, () => weightUpdates++);
      await environment.weight.add(WeightLog.at(weightKg: 80, loggedAt: DateTime(2026, 12, 1)));
      await environment.weight.add(WeightLog.at(weightKg: 79, loggedAt: DateTime(2026, 12, 11)));
      await pumpEventQueue();
      expect(controller.weightSummary.latest!.weightKg, 79);
      expect(controller.weightSummary.changeFromPrevious, -1);
      expect(weightUpdates, greaterThanOrEqualTo(1));
      await environment.appSettings.setWeightUnit(WeightUnit.pound);
      await pumpEventQueue();
      expect(controller.weightUnit, WeightUnit.pound);
    });
  });
}
