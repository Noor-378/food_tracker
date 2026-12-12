import 'package:drift/drift.dart';

import '../../app/core/database/app_database.dart';
import '../../app/core/services/unit_converter.dart';
import '../local/data_change_notifier.dart';
import '../local/food_mappers.dart';
import '../models/body_tracking.dart';

class WeightRepository {
  WeightRepository(this._database, this._notifier, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final AppDatabase _database;
  final DataChangeNotifier _notifier;
  final DateTime Function() _clock;

  int get _now => toEpochMillis(_clock());

  WeightLog _fromRow(WeightLogRow row) => WeightLog(
        id: row.id,
        weightKg: row.weightKg,
        loggedAt: fromEpochMillis(row.loggedAt),
        dayKey: row.dayKey,
        notes: row.notes,
      );

  void _validate(double weightKg) {
    if (weightKg < BodyMetrics.minWeightKg || weightKg > BodyMetrics.maxWeightKg || weightKg.isNaN) {
      throw ArgumentError.value(weightKg, 'weightKg', 'Out of range');
    }
  }

  String? _cleanNotes(String? notes) {
    final trimmed = notes?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  Future<int> add(WeightLog log) async {
    _validate(log.weightKg);
    final now = _now;
    final id = await _database.into(_database.weightLogs).insert(
          WeightLogsCompanion.insert(
            weightKg: UnitConverter.round(log.weightKg, decimals: 2),
            loggedAt: toEpochMillis(log.loggedAt),
            dayKey: log.dayKey,
            notes: Value(_cleanNotes(log.notes)),
            createdAt: now,
            updatedAt: now,
          ),
        );
    _notifier.notify(DataChange.weight);
    return id;
  }

  Future<void> update(WeightLog log) async {
    final id = log.id;
    if (id == null) throw ArgumentError('Weight log id is required for update');
    _validate(log.weightKg);
    final updated = await (_database.update(_database.weightLogs)..where((table) => table.id.equals(id))).write(
      WeightLogsCompanion(
        weightKg: Value(UnitConverter.round(log.weightKg, decimals: 2)),
        loggedAt: Value(toEpochMillis(log.loggedAt)),
        dayKey: Value(log.dayKey),
        notes: Value(_cleanNotes(log.notes)),
        updatedAt: Value(_now),
      ),
    );
    if (updated == 0) throw StateError('Weight log $id no longer exists');
    _notifier.notify(DataChange.weight);
  }

  Future<WeightLog?> delete(int id) async {
    final deleted = await _database.transaction(() async {
      final row = await (_database.select(_database.weightLogs)..where((table) => table.id.equals(id)))
          .getSingleOrNull();
      if (row == null) return null;
      await (_database.delete(_database.weightLogs)..where((table) => table.id.equals(id))).go();
      return _fromRow(row);
    });
    if (deleted != null) _notifier.notify(DataChange.weight);
    return deleted;
  }

  Future<void> restore(WeightLog log) async {
    final now = _now;
    await _database.into(_database.weightLogs).insert(
          WeightLogsCompanion.insert(
            id: Value.absentIfNull(log.id),
            weightKg: log.weightKg,
            loggedAt: toEpochMillis(log.loggedAt),
            dayKey: log.dayKey,
            notes: Value(log.notes),
            createdAt: now,
            updatedAt: now,
          ),
          mode: InsertMode.insertOrIgnore,
        );
    _notifier.notify(DataChange.weight);
  }

  SimpleSelectStatement<$WeightLogsTable, WeightLogRow> _ordered({bool newestFirst = true}) {
    final mode = newestFirst ? OrderingMode.desc : OrderingMode.asc;
    return _database.select(_database.weightLogs)
      ..orderBy([
        (table) => OrderingTerm(expression: table.loggedAt, mode: mode),
        (table) => OrderingTerm(expression: table.id, mode: mode),
      ]);
  }

  Future<List<WeightLog>> recent({int limit = 50, int offset = 0}) async {
    final rows = await (_ordered()..limit(limit, offset: offset)).get();
    return rows.map(_fromRow).toList(growable: false);
  }

  Future<WeightSummary> summary({double? targetWeightKg}) async {
    final latestTwo = await recent(limit: 2);
    final firstRow = await (_ordered(newestFirst: false)..limit(1)).getSingleOrNull();
    return WeightSummary(
      latest: latestTwo.isEmpty ? null : latestTwo.first,
      previous: latestTwo.length > 1 ? latestTwo[1] : null,
      first: firstRow == null ? null : _fromRow(firstRow),
      targetWeightKg: targetWeightKg,
    );
  }

  Future<List<DailyValue>> dailyLatest(int startDayKey, int endDayKey) async {
    final rows = await _database.customSelect(
      'SELECT w.day_key AS day_key, w.weight_kg AS weight_kg FROM weight_logs w '
      'WHERE w.day_key BETWEEN ?1 AND ?2 AND w.id = ('
      'SELECT w2.id FROM weight_logs w2 WHERE w2.day_key = w.day_key '
      'ORDER BY w2.logged_at DESC, w2.id DESC LIMIT 1) '
      'ORDER BY w.day_key',
      variables: [Variable.withInt(startDayKey), Variable.withInt(endDayKey)],
      readsFrom: {_database.weightLogs},
    ).get();
    return rows
        .map((row) => DailyValue(row.read<int>('day_key'), row.read<double>('weight_kg')))
        .toList(growable: false);
  }
}

class ProfileRepository {
  ProfileRepository(this._database, this._notifier, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final AppDatabase _database;
  final DataChangeNotifier _notifier;
  final DateTime Function() _clock;

  Future<UserProfile> get() async {
    final row = await _database.select(_database.userNutritionProfile).getSingleOrNull();
    if (row == null) return UserProfile.empty;
    return UserProfile(heightCm: row.heightCm, targetWeightKg: row.targetWeightKg);
  }

  Future<void> save(UserProfile profile) async {
    final height = profile.heightCm;
    if (height != null && (height < BodyMetrics.minHeightCm || height > BodyMetrics.maxHeightCm)) {
      throw ArgumentError.value(height, 'heightCm', 'Out of range');
    }
    final target = profile.targetWeightKg;
    if (target != null && (target < BodyMetrics.minWeightKg || target > BodyMetrics.maxWeightKg)) {
      throw ArgumentError.value(target, 'targetWeightKg', 'Out of range');
    }
    await _database.into(_database.userNutritionProfile).insertOnConflictUpdate(
          UserNutritionProfileCompanion.insert(
            id: const Value(1),
            heightCm: Value(height == null ? null : UnitConverter.round(height, decimals: 2)),
            targetWeightKg: Value(target == null ? null : UnitConverter.round(target, decimals: 2)),
            updatedAt: toEpochMillis(_clock()),
          ),
        );
    _notifier.notify(DataChange.weight);
  }
}
