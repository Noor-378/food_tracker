import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/core/services/csv_export_service.dart';
import 'package:food_tracker/app/core/utils/day_key.dart';
import 'package:food_tracker/data/local/food_mappers.dart';

import '../helpers/test_environment.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const entryCount = 20000;

  Future<TestEnvironment> seeded() async {
    final environment = await TestEnvironment.create();
    final database = environment.database;
    final now = toEpochMillis(testNow);
    await database.batch((batch) {
      for (var index = 0; index < entryCount; index++) {
        final at = testNow.subtract(Duration(minutes: index * 53));
        batch.insert(
          database.foodEntries,
          entryToCompanion(
            sampleEntry(
              title: 'Food ${index % 400}',
              at: at,
              mealType: MealType.values[index % MealType.values.length],
              calories: index % 9 == 0 ? null : 100.0 + index % 500,
            ),
            nowMillis: now,
          ),
        );
      }
    });
    return environment;
  }

  Future<int> timed(String label, Future<void> Function() action) async {
    final stopwatch = Stopwatch()..start();
    await action();
    stopwatch.stop();
    debugPrint('PERF $label: ${stopwatch.elapsedMilliseconds} ms');
    return stopwatch.elapsedMilliseconds;
  }

  test('a year of statistics over $entryCount entries is computed in SQL quickly', () async {
    final environment = await seeded();
    final start = DayKey.addDays(testToday, -364);
    final statistics = environment.statistics;
    var total = 0;
    total += await timed('daily nutrition, 365 days', () async {
      final days = await statistics.dailyNutrition(start, testToday);
      expect(days.length, inInclusiveRange(360, 365));
    });
    total += await timed('meal breakdown, 365 days', () => statistics.mealBreakdown(start, testToday));
    total += await timed('top foods, 365 days', () async {
      expect(await statistics.topFoods(start, testToday), hasLength(5));
    });
    total += await timed('tracked days for streaks', () async {
      expect(await statistics.trackedDays(upTo: testToday), isNotEmpty);
    });
    expect(total, lessThan(3000));
  });

  test('exporting and backing up $entryCount entries stays within seconds', () async {
    final environment = await seeded();
    final export = await timed('CSV export of every entry', () async {
      final result = await environment.csvService.export(ExportDataset.diary, toDayKey: testToday);
      expect(result!.rowCount, entryCount);
    });
    final backup = await timed('backup and restore check', () async {
      final (file, manifest) = await environment.backupService.createBackup();
      expect(manifest.countOf('food_entries'), entryCount);
      final staged = await environment.backupService.stage(file);
      await environment.backupService.discard(staged);
    });
    expect(export, lessThan(10000));
    expect(backup, lessThan(15000));
  });
}
