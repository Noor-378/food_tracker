import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/database/app_database.dart';
import 'package:food_tracker/data/local/data_change_notifier.dart';
import 'package:food_tracker/data/models/body_tracking.dart';
import 'package:food_tracker/data/models/steps.dart';
import 'package:food_tracker/data/repositories/steps_repository.dart';

import '../helpers/test_database.dart';

void main() {
  late AppDatabase database;
  late DataChangeNotifier notifier;
  late StepsRepository repository;
  late List<DataChange> changes;

  setUp(() {
    database = createTestDatabase();
    notifier = DataChangeNotifier();
    repository = StepsRepository(database, notifier, clock: () => DateTime(2026, 12, 11, 9));
    changes = [];
    notifier.changes.listen(changes.add);
  });

  tearDown(() async {
    await database.close();
    await notifier.dispose();
  });

  group('settings', () {
    test('defaults to off with the default goal', () async {
      final settings = await repository.settings();
      expect(settings, const StepsSettings());
      expect(settings.goal, StepsSettings.defaultGoal);
    });

    test('saves and reloads every field and notifies', () async {
      const saved = StepsSettings(
        enabled: true,
        notificationEnabled: true,
        notificationTitle: 'Walk',
        notificationBody: 'Go go',
        congratsTitle: 'Bravo',
        goal: 12000,
      );
      await repository.saveSettings(saved);
      await pumpEventQueue();
      expect(await repository.settings(), saved);
      expect(changes, [DataChange.steps]);
    });

    test('trims notification text and caps its length', () async {
      await repository.saveSettings(StepsSettings(notificationTitle: '  Hi  ', notificationBody: 'x' * 90));
      final settings = await repository.settings();
      expect(settings.notificationTitle, 'Hi');
      expect(settings.notificationBody.length, StepsSettings.maxTextLength);
    });

    test('rejects goals outside the allowed range', () async {
      expect(() => repository.saveSettings(const StepsSettings(goal: 50)), throwsArgumentError);
      expect(() => repository.saveSettings(const StepsSettings(goal: 100001)), throwsArgumentError);
    });

    test('falls back to the default goal when the stored goal is corrupt', () async {
      await database.into(database.appSettings).insert(
            AppSettingsCompanion.insert(key: StepsRepository.goalKey, value: 'abc'),
          );
      expect((await repository.settings()).goal, StepsSettings.defaultGoal);
    });
  });

  group('daily steps', () {
    test('merge keeps the larger count for each day', () async {
      expect(await repository.merge({20261210: 4000, 20261211: 1200}), isTrue);
      expect(await repository.merge({20261210: 3000, 20261211: 1500}), isTrue);
      expect(await repository.stepsForDay(20261210), 4000);
      expect(await repository.stepsForDay(20261211), 1500);
    });

    test('merge ignores invalid values and only notifies when something changed', () async {
      expect(await repository.merge({20261211: -5, 12: 10}), isFalse);
      await repository.merge({20261211: 100});
      await pumpEventQueue();
      changes.clear();
      expect(await repository.merge({20261211: 100}), isFalse);
      await pumpEventQueue();
      expect(changes, isEmpty);
    });

    test('daily totals are ordered and limited to the range', () async {
      await repository.merge({20261201: 10, 20261209: 900, 20261205: 500, 20261212: 7});
      expect(await repository.dailyTotals(20261205, 20261211), const [
        DailyValue(20261205, 500),
        DailyValue(20261209, 900),
      ]);
    });

    test('a day without data has zero steps', () async {
      expect(await repository.stepsForDay(20261211), 0);
    });

    test('negative steps are rejected by the database', () async {
      await expectLater(
        database.into(database.dailySteps).insert(
              DailyStepsCompanion.insert(dayKey: const Value(20261211), steps: -1, updatedAt: 0),
            ),
        throwsConstraintViolation,
      );
    });
  });

  test('upgrading a version 1 database creates the steps table', () async {
    final directory = Directory.systemTemp.createTempSync('food_tracker_migration_');
    addTearDown(() => directory.deleteSync(recursive: true));
    final file = File('${directory.path}/legacy.sqlite');
    final legacy = AppDatabase(NativeDatabase(file));
    await legacy.customStatement('DROP TABLE daily_steps');
    await legacy.customStatement('DROP TABLE step_entries');
    await legacy.customStatement('PRAGMA user_version = 1');
    await legacy.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    final upgradedRepository = StepsRepository(upgraded, DataChangeNotifier());
    await upgradedRepository.merge({20261211: 321});
    expect(await upgradedRepository.stepsForDay(20261211), 321);
    final version = await upgraded.customSelect('PRAGMA user_version').getSingle();
    expect(version.data.values.first, 4);
    expect(await upgradedRepository.addManual(const StepEntry(dayKey: 20261211, steps: 50)), greaterThan(0));
  });

  test('upgrading a version 2 database creates the manual records table', () async {
    final directory = Directory.systemTemp.createTempSync('food_tracker_migration_v2_');
    addTearDown(() => directory.deleteSync(recursive: true));
    final file = File('${directory.path}/v2.sqlite');
    final legacy = AppDatabase(NativeDatabase(file));
    await StepsRepository(legacy, DataChangeNotifier()).merge({20261210: 700});
    await legacy.customStatement('DROP TABLE step_entries');
    await legacy.customStatement('PRAGMA user_version = 2');
    await legacy.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    final upgradedRepository = StepsRepository(upgraded, DataChangeNotifier(), clock: () => DateTime(2026, 12, 11, 9));
    await upgradedRepository.addManual(const StepEntry(dayKey: 20261210, steps: 300));
    expect(await upgradedRepository.stepsForDay(20261210), 1000);
    final indexes = await upgraded.customSelect("SELECT name FROM sqlite_master WHERE type = 'index' AND name = 'idx_step_entries_day'").get();
    expect(indexes, hasLength(1));
  });

  group('manual records', () {
    test('are added on top of the sensor count for their day', () async {
      await repository.merge({20261210: 4000});
      await repository.addManual(const StepEntry(dayKey: 20261210, steps: 1500));
      await repository.addManual(const StepEntry(dayKey: 20261210, steps: 500));
      await repository.addManual(const StepEntry(dayKey: 20261208, steps: 900));
      expect(await repository.deviceStepsForDay(20261210), 4000);
      expect(await repository.manualStepsForDay(20261210), 2000);
      expect(await repository.stepsForDay(20261210), 6000);
      expect(await repository.dailyTotals(20261201, 20261211), const [
        DailyValue(20261208, 900),
        DailyValue(20261210, 6000),
      ]);
    });

    test('sensor syncs never overwrite manual records', () async {
      await repository.addManual(const StepEntry(dayKey: 20261211, steps: 3000));
      await repository.merge({20261211: 200});
      expect(await repository.stepsForDay(20261211), 3200);
    });

    test('are listed newest day first and can be deleted and restored', () async {
      final older = await repository.addManual(const StepEntry(dayKey: 20261201, steps: 100));
      final newer = await repository.addManual(const StepEntry(dayKey: 20261210, steps: 200));
      final entries = await repository.manualEntries();
      expect(entries.map((entry) => entry.id), [newer, older]);
      await pumpEventQueue();
      changes.clear();

      expect(await repository.deleteManual(newer), isTrue);
      expect(await repository.manualStepsForDay(20261210), 0);
      await repository.addManual(entries.first);
      expect(await repository.manualStepsForDay(20261210), 200);
      expect((await repository.manualEntries()).first.id, newer);
      await pumpEventQueue();
      expect(changes, [DataChange.steps, DataChange.steps]);
    });

    test('reject invalid counts and future days', () async {
      expect(() => repository.addManual(const StepEntry(dayKey: 20261211, steps: 0)), throwsArgumentError);
      expect(() => repository.addManual(const StepEntry(dayKey: 20261211, steps: 100001)), throwsArgumentError);
      expect(() => repository.addManual(const StepEntry(dayKey: 20261212, steps: 10)), throwsArgumentError);
      expect(() => repository.addManual(const StepEntry(dayKey: 20261340, steps: 10)), throwsArgumentError);
      expect(await repository.manualEntries(), isEmpty);
    });
  });
}
