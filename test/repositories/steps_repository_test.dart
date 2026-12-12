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
    await legacy.customStatement('PRAGMA user_version = 1');
    await legacy.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    final upgradedRepository = StepsRepository(upgraded, DataChangeNotifier());
    await upgradedRepository.merge({20261211: 321});
    expect(await upgradedRepository.stepsForDay(20261211), 321);
    final version = await upgraded.customSelect('PRAGMA user_version').getSingle();
    expect(version.data.values.first, 2);
  });
}
