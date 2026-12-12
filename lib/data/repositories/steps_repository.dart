import 'package:drift/drift.dart';

import '../../app/core/database/app_database.dart';
import '../local/data_change_notifier.dart';
import '../local/food_mappers.dart';
import '../models/body_tracking.dart';
import '../models/steps.dart';

class StepsRepository {
  StepsRepository(this._database, this._notifier, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  static const String enabledKey = 'steps_enabled';
  static const String notificationKey = 'steps_notification';
  static const String titleKey = 'steps_notification_title';
  static const String bodyKey = 'steps_notification_body';
  static const String congratsTitleKey = 'steps_congrats_title';
  static const String goalKey = 'steps_goal';

  final AppDatabase _database;
  final DataChangeNotifier _notifier;
  final DateTime Function() _clock;

  Future<StepsSettings> settings() async {
    final rows = await (_database.select(_database.appSettings)
          ..where((table) => table.key.isIn([enabledKey, notificationKey, titleKey, bodyKey, congratsTitleKey, goalKey])))
        .get();
    final values = {for (final row in rows) row.key: row.value};
    final goal = int.tryParse(values[goalKey] ?? '');
    return StepsSettings(
      enabled: values[enabledKey] == 'true',
      notificationEnabled: values[notificationKey] == 'true',
      notificationTitle: values[titleKey] ?? '',
      notificationBody: values[bodyKey] ?? '',
      congratsTitle: values[congratsTitleKey] ?? '',
      goal: goal != null && StepsSettings.isValidGoal(goal) ? goal : StepsSettings.defaultGoal,
    );
  }

  Future<void> saveSettings(StepsSettings settings) async {
    if (!StepsSettings.isValidGoal(settings.goal)) {
      throw ArgumentError.value(settings.goal, 'goal', 'Must be between ${StepsSettings.minGoal} and ${StepsSettings.maxGoal}');
    }
    final values = {
      enabledKey: '${settings.enabled}',
      notificationKey: '${settings.notificationEnabled}',
      titleKey: _clean(settings.notificationTitle),
      bodyKey: _clean(settings.notificationBody),
      congratsTitleKey: _clean(settings.congratsTitle),
      goalKey: '${settings.goal}',
    };
    await _database.batch((batch) {
      for (final entry in values.entries) {
        batch.insert(
          _database.appSettings,
          AppSettingsCompanion.insert(key: entry.key, value: entry.value),
          mode: InsertMode.insertOrReplace,
        );
      }
    });
    _notifier.notify(DataChange.steps);
  }

  static String _clean(String value) {
    final trimmed = value.trim();
    return trimmed.length > StepsSettings.maxTextLength ? trimmed.substring(0, StepsSettings.maxTextLength) : trimmed;
  }

  Future<int> stepsForDay(int dayKey) async {
    final row = await (_database.select(_database.dailySteps)..where((table) => table.dayKey.equals(dayKey)))
        .getSingleOrNull();
    return row?.steps ?? 0;
  }

  Future<List<DailyValue>> dailyTotals(int startDayKey, int endDayKey) async {
    final rows = await (_database.select(_database.dailySteps)
          ..where((table) => table.dayKey.isBetweenValues(startDayKey, endDayKey))
          ..orderBy([(table) => OrderingTerm.asc(table.dayKey)]))
        .get();
    return rows.map((row) => DailyValue(row.dayKey, row.steps.toDouble())).toList(growable: false);
  }

  Future<bool> merge(Map<int, int> days) async {
    final valid = {
      for (final entry in days.entries)
        if (entry.value >= 0 && entry.key >= 19000101 && entry.key <= 29991231) entry.key: entry.value,
    };
    if (valid.isEmpty) return false;
    final now = toEpochMillis(_clock());
    final changed = await _database.transaction(() async {
      final existing = await (_database.select(_database.dailySteps)
            ..where((table) => table.dayKey.isIn(valid.keys)))
          .get();
      final current = {for (final row in existing) row.dayKey: row.steps};
      var updated = false;
      for (final entry in valid.entries) {
        final stored = current[entry.key];
        if (stored != null && stored >= entry.value) continue;
        await _database.into(_database.dailySteps).insertOnConflictUpdate(
              DailyStepsCompanion.insert(dayKey: Value(entry.key), steps: entry.value, updatedAt: now),
            );
        updated = true;
      }
      return updated;
    });
    if (changed) _notifier.notify(DataChange.steps);
    return changed;
  }
}
