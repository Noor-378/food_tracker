import 'package:drift/drift.dart';

import '../../app/core/database/app_database.dart';
import '../../app/core/utils/day_key.dart';
import '../local/data_change_notifier.dart';
import '../local/food_mappers.dart';
import '../models/body_tracking.dart';

class WaterRepository {
  WaterRepository(this._database, this._notifier, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  static const int maxSingleAmountMl = 5000;

  final AppDatabase _database;
  final DataChangeNotifier _notifier;
  final DateTime Function() _clock;

  Future<int> add(int amountMl, {DateTime? at}) async {
    if (amountMl <= 0 || amountMl > maxSingleAmountMl) {
      throw ArgumentError.value(amountMl, 'amountMl', 'Must be between 1 and $maxSingleAmountMl');
    }
    final loggedAt = at ?? _clock();
    final now = toEpochMillis(_clock());
    final id = await _database.into(_database.waterLogs).insert(
          WaterLogsCompanion.insert(
            amountMl: amountMl,
            loggedAt: toEpochMillis(loggedAt),
            dayKey: DayKey.fromDate(loggedAt),
            createdAt: now,
            updatedAt: now,
          ),
        );
    _notifier.notify(DataChange.water);
    return id;
  }

  Future<int> addAll(List<(int, DateTime)> items) async {
    for (final (amountMl, _) in items) {
      if (amountMl <= 0 || amountMl > maxSingleAmountMl) {
        throw ArgumentError.value(amountMl, 'amountMl', 'Must be between 1 and $maxSingleAmountMl');
      }
    }
    if (items.isEmpty) return 0;
    final now = toEpochMillis(_clock());
    await _database.batch((batch) {
      batch.insertAll(_database.waterLogs, [
        for (final (amountMl, at) in items)
          WaterLogsCompanion.insert(
            amountMl: amountMl,
            loggedAt: toEpochMillis(at),
            dayKey: DayKey.fromDate(at),
            createdAt: now,
            updatedAt: now,
          ),
      ]);
    });
    _notifier.notify(DataChange.water);
    return items.length;
  }

  Future<bool> delete(int id) async {
    final removed = await (_database.delete(_database.waterLogs)..where((row) => row.id.equals(id))).go();
    if (removed > 0) _notifier.notify(DataChange.water);
    return removed > 0;
  }

  Future<int> totalForDay(int dayKey) async {
    final total = _database.waterLogs.amountMl.sum();
    final result = await (_database.selectOnly(_database.waterLogs)
          ..addColumns([total])
          ..where(_database.waterLogs.dayKey.equals(dayKey)))
        .map((row) => row.read(total))
        .getSingle();
    return result ?? 0;
  }

  Future<List<WaterLog>> logsForDay(int dayKey) async {
    final rows = await (_database.select(_database.waterLogs)
          ..where((table) => table.dayKey.equals(dayKey))
          ..orderBy([(table) => OrderingTerm.desc(table.loggedAt), (table) => OrderingTerm.desc(table.id)]))
        .get();
    return rows
        .map((row) => WaterLog(
              id: row.id,
              amountMl: row.amountMl,
              loggedAt: fromEpochMillis(row.loggedAt),
              dayKey: row.dayKey,
            ))
        .toList(growable: false);
  }

  Future<List<DailyValue>> dailyTotals(int startDayKey, int endDayKey) async {
    final total = _database.waterLogs.amountMl.sum();
    final day = _database.waterLogs.dayKey;
    final rows = await (_database.selectOnly(_database.waterLogs)
          ..addColumns([day, total])
          ..where(day.isBetweenValues(startDayKey, endDayKey))
          ..groupBy([day])
          ..orderBy([OrderingTerm.asc(day)]))
        .get();
    return rows.map((row) => DailyValue(row.read(day)!, (row.read(total) ?? 0).toDouble())).toList(growable: false);
  }

  Future<void> restore(WaterLog log) async {
    final now = toEpochMillis(_clock());
    await _database.into(_database.waterLogs).insert(
          WaterLogsCompanion.insert(
            id: Value(log.id),
            amountMl: log.amountMl,
            loggedAt: toEpochMillis(log.loggedAt),
            dayKey: log.dayKey,
            createdAt: now,
            updatedAt: now,
          ),
          mode: InsertMode.insertOrIgnore,
        );
    _notifier.notify(DataChange.water);
  }
}
