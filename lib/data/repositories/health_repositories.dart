import 'package:drift/drift.dart';

import '../../app/core/database/app_database.dart';
import '../local/data_change_notifier.dart';
import '../local/food_mappers.dart';
import '../models/health.dart';

class FastingAlreadyActiveException implements Exception {
  const FastingAlreadyActiveException();

  @override
  String toString() => 'A fasting session is already active';
}

class JournalRepository {
  JournalRepository(this._database, this._notifier, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final AppDatabase _database;
  final DataChangeNotifier _notifier;
  final DateTime Function() _clock;

  JournalEntry _fromRow(HealthJournalEntryRow row) => JournalEntry(
        dayKey: row.dayKey,
        hunger: row.hunger,
        energy: row.energy,
        sleepQuality: row.sleepQuality,
        mood: row.mood,
        sleepHours: row.sleepHours,
        notes: row.notes,
      );

  String? _clean(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  Future<JournalEntry?> forDay(int dayKey) async {
    final row = await (_database.select(_database.healthJournalEntries)
          ..where((table) => table.dayKey.equals(dayKey)))
        .getSingleOrNull();
    return row == null ? null : _fromRow(row);
  }

  Future<void> save(JournalEntry entry) async {
    if (!entry.isValid) throw ArgumentError('Journal values are out of range');
    if (entry.isEmpty) {
      await delete(entry.dayKey);
      return;
    }
    final now = toEpochMillis(_clock());
    final companion = HealthJournalEntriesCompanion(
      dayKey: Value(entry.dayKey),
      hunger: Value(entry.hunger),
      energy: Value(entry.energy),
      sleepQuality: Value(entry.sleepQuality),
      mood: Value(entry.mood),
      sleepHours: Value(entry.sleepHours),
      notes: Value(_clean(entry.notes)),
      updatedAt: Value(now),
    );
    await _database.into(_database.healthJournalEntries).insert(
          companion.copyWith(createdAt: Value(now)),
          onConflict: DoUpdate((_) => companion, target: [_database.healthJournalEntries.dayKey]),
        );
    _notifier.notify(DataChange.journal);
  }

  Future<JournalEntry?> delete(int dayKey) async {
    final existing = await forDay(dayKey);
    if (existing == null) return null;
    await (_database.delete(_database.healthJournalEntries)..where((table) => table.dayKey.equals(dayKey))).go();
    _notifier.notify(DataChange.journal);
    return existing;
  }

  Future<List<JournalEntry>> history({int limit = 30, int offset = 0}) async {
    final rows = await (_database.select(_database.healthJournalEntries)
          ..orderBy([(table) => OrderingTerm.desc(table.dayKey)])
          ..limit(limit, offset: offset))
        .get();
    return rows.map(_fromRow).toList(growable: false);
  }

  Future<List<JournalEntry>> range(int startDayKey, int endDayKey) async {
    final rows = await (_database.select(_database.healthJournalEntries)
          ..where((table) => table.dayKey.isBetweenValues(startDayKey, endDayKey))
          ..orderBy([(table) => OrderingTerm.asc(table.dayKey)]))
        .get();
    return rows.map(_fromRow).toList(growable: false);
  }
}

class FastingRepository {
  FastingRepository(this._database, this._notifier, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  static const int minTargetMinutes = 60;
  static const int maxTargetMinutes = 7 * 24 * 60;

  final AppDatabase _database;
  final DataChangeNotifier _notifier;
  final DateTime Function() _clock;

  int get _now => toEpochMillis(_clock());

  FastingSession _fromRow(FastingSessionRow row) => FastingSession(
        id: row.id,
        start: fromEpochMillis(row.startUtc),
        end: fromNullableEpochMillis(row.endUtc),
        targetMinutes: row.targetMinutes,
        notes: row.notes,
      );

  void _validateTarget(int targetMinutes) {
    if (targetMinutes < minTargetMinutes || targetMinutes > maxTargetMinutes) {
      throw ArgumentError.value(targetMinutes, 'targetMinutes', 'Out of range');
    }
  }

  void _validateTimes(DateTime start, DateTime? end) {
    if (start.isAfter(_clock())) throw ArgumentError.value(start, 'start', 'Cannot start in the future');
    if (end != null && !end.isAfter(start)) throw ArgumentError.value(end, 'end', 'Must be after the start');
    if (end != null && end.isAfter(_clock())) throw ArgumentError.value(end, 'end', 'Cannot end in the future');
  }

  String? _clean(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  Future<FastingSession?> active() async {
    final row = await (_database.select(_database.fastingSessions)..where((table) => table.endUtc.isNull()))
        .getSingleOrNull();
    return row == null ? null : _fromRow(row);
  }

  Future<int> start({required int targetMinutes, DateTime? at}) async {
    _validateTarget(targetMinutes);
    final start = at ?? _clock();
    _validateTimes(start, null);
    final now = _now;
    try {
      final id = await _database.into(_database.fastingSessions).insert(
            FastingSessionsCompanion.insert(
              startUtc: toEpochMillis(start),
              targetMinutes: targetMinutes,
              createdAt: now,
              updatedAt: now,
            ),
          );
      _notifier.notify(DataChange.fasting);
      return id;
    } on Exception catch (error) {
      if (await active() != null) throw const FastingAlreadyActiveException();
      throw StateError('Could not start fasting: $error');
    }
  }

  Future<FastingSession> finish(int id, {DateTime? at}) async {
    final finished = await _database.transaction(() async {
      final row = await (_database.select(_database.fastingSessions)..where((table) => table.id.equals(id)))
          .getSingleOrNull();
      if (row == null) throw StateError('Fasting session $id no longer exists');
      if (row.endUtc != null) throw StateError('Fasting session $id has already ended');
      final session = _fromRow(row);
      final end = at ?? _clock();
      _validateTimes(session.start, end);
      await (_database.update(_database.fastingSessions)
            ..where((table) => table.id.equals(id) & table.endUtc.isNull()))
          .write(FastingSessionsCompanion(endUtc: Value(toEpochMillis(end)), updatedAt: Value(_now)));
      return FastingSession(
        id: id,
        start: session.start,
        end: end,
        targetMinutes: session.targetMinutes,
        notes: session.notes,
      );
    });
    _notifier.notify(DataChange.fasting);
    return finished;
  }

  Future<void> update(FastingSession session) async {
    final id = session.id;
    if (id == null) throw ArgumentError('Fasting session id is required for update');
    _validateTarget(session.targetMinutes);
    _validateTimes(session.start, session.end);
    final updated = await (_database.update(_database.fastingSessions)..where((table) => table.id.equals(id))).write(
      FastingSessionsCompanion(
        startUtc: Value(toEpochMillis(session.start)),
        endUtc: Value(session.end == null ? null : toEpochMillis(session.end!)),
        targetMinutes: Value(session.targetMinutes),
        notes: Value(_clean(session.notes)),
        updatedAt: Value(_now),
      ),
    );
    if (updated == 0) throw StateError('Fasting session $id no longer exists');
    _notifier.notify(DataChange.fasting);
  }

  Future<FastingSession?> delete(int id) async {
    final deleted = await _database.transaction(() async {
      final row = await (_database.select(_database.fastingSessions)..where((table) => table.id.equals(id)))
          .getSingleOrNull();
      if (row == null) return null;
      await (_database.delete(_database.fastingSessions)..where((table) => table.id.equals(id))).go();
      return _fromRow(row);
    });
    if (deleted != null) _notifier.notify(DataChange.fasting);
    return deleted;
  }

  Future<void> restore(FastingSession session) async {
    if (session.isActive && await active() != null) throw const FastingAlreadyActiveException();
    final now = _now;
    await _database.into(_database.fastingSessions).insert(
          FastingSessionsCompanion.insert(
            id: Value.absentIfNull(session.id),
            startUtc: toEpochMillis(session.start),
            endUtc: Value(session.end == null ? null : toEpochMillis(session.end!)),
            targetMinutes: session.targetMinutes,
            notes: Value(session.notes),
            createdAt: now,
            updatedAt: now,
          ),
          mode: InsertMode.insertOrIgnore,
        );
    _notifier.notify(DataChange.fasting);
  }

  Future<List<FastingSession>> history({int limit = 30, int offset = 0}) async {
    final rows = await (_database.select(_database.fastingSessions)
          ..where((table) => table.endUtc.isNotNull())
          ..orderBy([(table) => OrderingTerm.desc(table.endUtc), (table) => OrderingTerm.desc(table.id)])
          ..limit(limit, offset: offset))
        .get();
    return rows.map(_fromRow).toList(growable: false);
  }

  Future<List<FastingSession>> completedBetween(DateTime from, DateTime to) async {
    final rows = await (_database.select(_database.fastingSessions)
          ..where((table) =>
              table.endUtc.isNotNull() &
              table.endUtc.isBiggerOrEqualValue(toEpochMillis(from)) &
              table.endUtc.isSmallerThanValue(toEpochMillis(to)))
          ..orderBy([(table) => OrderingTerm.asc(table.endUtc)]))
        .get();
    return rows.map(_fromRow).toList(growable: false);
  }
}
