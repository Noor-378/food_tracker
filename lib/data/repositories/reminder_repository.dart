import 'package:drift/drift.dart';

import '../../app/core/constants/app_enums.dart';
import '../../app/core/database/app_database.dart';
import '../local/data_change_notifier.dart';
import '../local/food_mappers.dart';
import '../models/reminder.dart';

class ReminderRepository {
  ReminderRepository(this._database, this._notifier, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  static const String timeZoneKey = 'reminder_time_zone';

  final AppDatabase _database;
  final DataChangeNotifier _notifier;
  final DateTime Function() _clock;

  static Reminder _fromRow(ReminderRow row) => Reminder(
        id: row.id,
        title: row.title,
        body: row.body,
        hour: row.hour,
        minute: row.minute,
        repeat: row.repeat,
        weekdays: Reminder.weekdaysOf(row.weekdaysMask),
        onceDayKey: row.onceDayKey,
        kind: row.kind,
        enabled: row.enabled,
        sound: row.soundUri == null || row.soundUri!.isEmpty
            ? null
            : ReminderSound(uri: row.soundUri!, name: row.soundName ?? ''),
      );

  RemindersCompanion _companion(Reminder reminder, {required int now, bool includeCreated = true}) {
    final body = reminder.body?.trim();
    return RemindersCompanion(
      title: Value(reminder.title.trim()),
      body: Value(body == null || body.isEmpty ? null : body),
      hour: Value(reminder.hour),
      minute: Value(reminder.minute),
      repeat: Value(reminder.repeat),
      weekdaysMask: Value(reminder.weekdaysMask),
      onceDayKey: Value(reminder.repeat == ReminderRepeat.once ? reminder.onceDayKey : null),
      kind: Value(reminder.kind),
      enabled: Value(reminder.enabled),
      soundUri: Value(reminder.sound?.uri),
      soundName: Value(reminder.sound?.name),
      createdAt: includeCreated ? Value(now) : const Value.absent(),
      updatedAt: Value(now),
    );
  }

  void _validate(Reminder reminder) {
    final error = reminder.validationError();
    if (error != null) throw ArgumentError.value(reminder.title, 'reminder', error);
  }

  Future<List<Reminder>> all() async {
    final rows = await (_database.select(_database.reminders)
          ..orderBy([
            (table) => OrderingTerm.asc(table.hour),
            (table) => OrderingTerm.asc(table.minute),
            (table) => OrderingTerm.asc(table.id),
          ]))
        .get();
    return rows.map(_fromRow).toList(growable: false);
  }

  Future<List<Reminder>> enabled() async {
    final rows = await (_database.select(_database.reminders)..where((table) => table.enabled.equals(true))).get();
    return rows.map(_fromRow).toList(growable: false);
  }

  Future<Reminder?> getById(int id) async {
    final row = await (_database.select(_database.reminders)..where((table) => table.id.equals(id))).getSingleOrNull();
    return row == null ? null : _fromRow(row);
  }

  Future<int> save(Reminder reminder) async {
    _validate(reminder);
    final now = toEpochMillis(_clock());
    final id = reminder.id;
    if (id == null) {
      final newId = await _database.into(_database.reminders).insert(_companion(reminder, now: now));
      _notifier.notify(DataChange.reminders);
      return newId;
    }
    final updated = await (_database.update(_database.reminders)..where((table) => table.id.equals(id)))
        .write(_companion(reminder, now: now, includeCreated: false));
    if (updated == 0) throw StateError('Reminder $id not found');
    _notifier.notify(DataChange.reminders);
    return id;
  }

  Future<void> setEnabled(int id, bool enabled) async {
    final updated = await (_database.update(_database.reminders)..where((table) => table.id.equals(id))).write(
      RemindersCompanion(enabled: Value(enabled), updatedAt: Value(toEpochMillis(_clock()))),
    );
    if (updated == 0) throw StateError('Reminder $id not found');
    _notifier.notify(DataChange.reminders);
  }

  Future<Reminder?> delete(int id) async {
    final existing = await getById(id);
    if (existing == null) return null;
    await (_database.delete(_database.reminders)..where((table) => table.id.equals(id))).go();
    _notifier.notify(DataChange.reminders);
    return existing;
  }

  Future<void> restore(Reminder reminder) async {
    final id = reminder.id;
    if (id == null) throw ArgumentError.value(reminder, 'reminder', 'Only saved reminders can be restored');
    _validate(reminder);
    final now = toEpochMillis(_clock());
    await _database.into(_database.reminders).insert(
          _companion(reminder, now: now).copyWith(id: Value(id)),
          mode: InsertMode.insertOrIgnore,
        );
    _notifier.notify(DataChange.reminders);
  }

  Future<String?> savedTimeZone() async {
    final row = await (_database.select(_database.appSettings)..where((table) => table.key.equals(timeZoneKey)))
        .getSingleOrNull();
    return row?.value;
  }

  Future<void> saveTimeZone(String name) => _database
      .into(_database.appSettings)
      .insertOnConflictUpdate(AppSettingsCompanion.insert(key: timeZoneKey, value: name));
}
