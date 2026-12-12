import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/core/utils/day_key.dart';
import 'package:food_tracker/data/local/data_change_notifier.dart';
import 'package:food_tracker/data/models/body_tracking.dart';
import 'package:food_tracker/data/repositories/app_settings_repository.dart';

import '../helpers/test_database.dart';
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

  group('WaterRepository history', () {
    test('lists the day newest first and totals each day', () async {
      await environment.water.add(250, at: DateTime(2026, 12, 11, 8));
      await environment.water.add(500, at: DateTime(2026, 12, 11, 12));
      await environment.water.add(300, at: DateTime(2026, 12, 9, 9));
      await environment.water.add(400, at: DateTime(2026, 11, 30, 9));
      final logs = await environment.water.logsForDay(testToday);
      expect(logs.map((log) => log.amountMl), [500, 250]);
      expect(logs.first.loggedAt, DateTime(2026, 12, 11, 12));
      expect(await environment.water.dailyTotals(20261205, testToday), const [
        DailyValue(20261209, 300),
        DailyValue(20261211, 750),
      ]);
    });

    test('restore brings back a deleted log with its time', () async {
      final id = await environment.water.add(250, at: DateTime(2026, 12, 11, 8));
      final log = (await environment.water.logsForDay(testToday)).single;
      await environment.water.delete(id);
      await environment.water.restore(log);
      final restored = (await environment.water.logsForDay(testToday)).single;
      expect(restored.id, id);
      expect(restored.loggedAt, DateTime(2026, 12, 11, 8));
    });
  });

  group('AppSettingsRepository units', () {
    test('default to metric and remember changes', () async {
      expect(await environment.appSettings.weightUnit(), WeightUnit.kilogram);
      expect(await environment.appSettings.lengthUnit(), LengthUnit.centimeter);
      await environment.appSettings.setWeightUnit(WeightUnit.pound);
      await environment.appSettings.setLengthUnit(LengthUnit.inch);
      expect(await environment.appSettings.weightUnit(), WeightUnit.pound);
      expect(await environment.appSettings.lengthUnit(), LengthUnit.inch);
    });

    test('unknown stored values fall back to metric', () async {
      await environment.appSettings.setValue(AppSettingsRepository.weightUnitKey, 'stone');
      await environment.appSettings.setValue(AppSettingsRepository.lengthUnitKey, '');
      expect(await environment.appSettings.weightUnit(), WeightUnit.kilogram);
      expect(await environment.appSettings.lengthUnit(), LengthUnit.centimeter);
    });
  });

  group('WeightRepository', () {
    Future<int> log(double kilograms, DateTime at, {String? notes}) =>
        environment.weight.add(WeightLog.at(weightKg: kilograms, loggedAt: at, notes: notes));

    test('stores logs rounded and trims notes', () async {
      final id = await log(80.123, DateTime(2026, 12, 11, 7), notes: '  morning  ');
      final stored = (await environment.weight.recent()).single;
      expect(stored.id, id);
      expect(stored.weightKg, 80.12);
      expect(stored.dayKey, testToday);
      expect(stored.notes, 'morning');
      await pumpEventQueue();
      expect(changes, [DataChange.weight]);
    });

    test('rejects unrealistic weights', () async {
      expect(() => log(1, testNow), throwsArgumentError);
      expect(() => log(700, testNow), throwsArgumentError);
      expect(await environment.weight.recent(), isEmpty);
    });

    test('summary has latest, previous and first entries', () async {
      await log(90, DateTime(2026, 10, 1));
      await log(86, DateTime(2026, 12, 1));
      await log(85, DateTime(2026, 12, 10));
      final summary = await environment.weight.summary(targetWeightKg: 80);
      expect(summary.latest!.weightKg, 85);
      expect(summary.previous!.weightKg, 86);
      expect(summary.first!.weightKg, 90);
      expect(summary.changeFromFirst, -5);
      expect(summary.remainingToTarget, -5);
      final empty = await (await TestEnvironment.create()).weight.summary();
      expect(empty.latest, isNull);
    });

    test('pages newest first', () async {
      for (var day = 1; day <= 5; day++) {
        await log(80 + day.toDouble(), DateTime(2026, 12, day));
      }
      final first = await environment.weight.recent(limit: 2);
      final second = await environment.weight.recent(limit: 2, offset: 2);
      expect(first.map((item) => item.weightKg), [85, 84]);
      expect(second.map((item) => item.weightKg), [83, 82]);
    });

    test('daily chart uses the last log of each day', () async {
      await log(81, DateTime(2026, 12, 10, 7));
      await log(80.5, DateTime(2026, 12, 10, 21));
      await log(80, DateTime(2026, 12, 11, 7));
      await log(70, DateTime(2026, 11, 1, 7));
      expect(await environment.weight.dailyLatest(20261201, testToday), const [
        DailyValue(20261210, 80.5),
        DailyValue(20261211, 80),
      ]);
    });

    test('update, delete and restore', () async {
      final id = await log(80, DateTime(2026, 12, 10, 7));
      await environment.weight.update(WeightLog.at(id: id, weightKg: 79, loggedAt: DateTime(2026, 12, 11, 7)));
      var stored = (await environment.weight.recent()).single;
      expect(stored.weightKg, 79);
      expect(stored.dayKey, testToday);
      final deleted = (await environment.weight.delete(id))!;
      expect(await environment.weight.recent(), isEmpty);
      expect(await environment.weight.delete(id), isNull);
      await environment.weight.restore(deleted);
      stored = (await environment.weight.recent()).single;
      expect(stored.id, id);
      expect(
        () => environment.weight.update(WeightLog.at(id: 999, weightKg: 70, loggedAt: testNow)),
        throwsStateError,
      );
    });

    test('a year of daily weights stays fast', () async {
      await environment.database.transaction(() async {
        for (var day = 0; day < 3 * 365; day++) {
          final date = DayKey.toDate(DayKey.addDays(20240101, day));
          await log(80 + (day % 10) / 10, DateTime(date.year, date.month, date.day, 7));
          await log(80 + (day % 10) / 10, DateTime(date.year, date.month, date.day, 20));
        }
      });
      final stopwatch = Stopwatch()..start();
      final points = await environment.weight.dailyLatest(20250101, 20251231);
      final summary = await environment.weight.summary();
      stopwatch.stop();
      expect(points, hasLength(365));
      expect(summary.latest, isNotNull);
      expect(stopwatch.elapsedMilliseconds, lessThan(300));
    });
  });

  group('ProfileRepository', () {
    test('is empty until saved and keeps one row', () async {
      expect((await environment.profile.get()).heightCm, isNull);
      await environment.profile.save(const UserProfile(heightCm: 175, targetWeightKg: 72));
      await environment.profile.save(const UserProfile(heightCm: 176));
      final profile = await environment.profile.get();
      expect(profile.heightCm, 176);
      expect(profile.targetWeightKg, isNull);
      expect(await environment.database.select(environment.database.userNutritionProfile).get(), hasLength(1));
    });

    test('rejects unrealistic values', () async {
      expect(() => environment.profile.save(const UserProfile(heightCm: 20)), throwsArgumentError);
      expect(() => environment.profile.save(const UserProfile(targetWeightKg: 1000)), throwsArgumentError);
    });
  });

  group('MeasurementRepository', () {
    Future<int> measure(
      double value,
      DateTime at, {
      MeasurementType type = MeasurementType.waist,
      String? name,
    }) =>
        environment.measurements.add(
          BodyMeasurement.at(type: type, customName: name, valueCm: value, measuredAt: at),
        );

    test('custom measurements need a name', () async {
      expect(() => measure(20, testNow, type: MeasurementType.custom), throwsArgumentError);
      expect(() => measure(20, testNow, type: MeasurementType.custom, name: '   '), throwsArgumentError);
      expect(() => measure(0, testNow), throwsArgumentError);
      await measure(20, testNow, type: MeasurementType.custom, name: ' Wrist ');
      expect(await environment.measurements.customNames(), ['Wrist']);
    });

    test('the database also refuses a custom measurement without a name', () async {
      await expectLater(
        environment.database.customStatement(
          "INSERT INTO body_measurements (measured_at, day_key, type_key, value_cm, created_at, updated_at) "
          "VALUES (0, 20261211, 'custom', 20, 0, 0)",
        ),
        throwsConstraintViolation,
      );
    });

    test('latest per series includes the previous value for change', () async {
      await measure(90, DateTime(2026, 10, 1));
      await measure(88, DateTime(2026, 11, 1));
      await measure(86.5, DateTime(2026, 12, 1));
      await measure(100, DateTime(2026, 12, 1), type: MeasurementType.hips);
      await measure(17, DateTime(2026, 12, 1), type: MeasurementType.custom, name: 'Wrist');
      await measure(23, DateTime(2026, 12, 2), type: MeasurementType.custom, name: 'Ankle');

      final latest = await environment.measurements.latestPerSeries();
      expect(latest.map((item) => item.latest.series.id), ['waist', 'hips', 'custom:Ankle', 'custom:Wrist']);
      expect(latest.first.latest.valueCm, 86.5);
      expect(latest.first.change, -1.5);
      expect(latest[1].change, isNull);
    });

    test('history is newest first for one series', () async {
      await measure(17, DateTime(2026, 11, 1), type: MeasurementType.custom, name: 'Wrist');
      await measure(16.5, DateTime(2026, 12, 1), type: MeasurementType.custom, name: 'Wrist');
      await measure(23, DateTime(2026, 12, 2), type: MeasurementType.custom, name: 'Ankle');
      final history = await environment.measurements.history(const MeasurementSeries(MeasurementType.custom, 'Wrist'));
      expect(history.map((item) => item.valueCm), [16.5, 17]);
    });

    test('compare uses the latest value on or before each date', () async {
      await measure(90, DateTime(2026, 10, 1));
      await measure(88, DateTime(2026, 11, 15));
      await measure(86, DateTime(2026, 12, 10));
      await measure(100, DateTime(2026, 12, 5), type: MeasurementType.hips);

      final rows = await environment.measurements.compare(20261101, 20261211);
      final waist = rows.firstWhere((row) => row.series.type == MeasurementType.waist);
      expect(waist.first!.valueCm, 90);
      expect(waist.second!.valueCm, 86);
      expect(waist.difference, -4);
      final hips = rows.firstWhere((row) => row.series.type == MeasurementType.hips);
      expect(hips.first, isNull);
      expect(hips.difference, isNull);
    });

    test('update, delete and restore', () async {
      final id = await measure(90, DateTime(2026, 12, 1));
      await environment.measurements.update(
        BodyMeasurement.at(id: id, type: MeasurementType.waist, valueCm: 89, measuredAt: DateTime(2026, 12, 2)),
      );
      const series = MeasurementSeries(MeasurementType.waist);
      expect((await environment.measurements.history(series)).single.valueCm, 89);
      final deleted = (await environment.measurements.delete(id))!;
      expect(await environment.measurements.history(series), isEmpty);
      await environment.measurements.restore(deleted);
      expect((await environment.measurements.history(series)).single.id, id);
      await pumpEventQueue();
      expect(changes.where((change) => change == DataChange.measurements), hasLength(4));
    });
  });
}
