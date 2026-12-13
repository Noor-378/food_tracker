import 'package:drift/drift.dart';

import '../../constants/app_enums.dart';
import 'nutrition_columns.dart';

@DataClassName('WaterLogRow')
@TableIndex(name: 'idx_water_logs_day', columns: {#dayKey})
class WaterLogs extends Table with TimestampColumns {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get amountMl => integer().check(amountMl.isBiggerThanValue(0))();
  IntColumn get loggedAt => integer()();
  IntColumn get dayKey => integer()();
}

@DataClassName('DailyStepsRow')
class DailySteps extends Table {
  IntColumn get dayKey => integer()();
  IntColumn get steps => integer().check(steps.isBiggerOrEqualValue(0))();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {dayKey};
}

@DataClassName('StepEntryRow')
@TableIndex(name: 'idx_step_entries_day', columns: {#dayKey})
class StepEntries extends Table with TimestampColumns {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get dayKey => integer()();
  IntColumn get steps => integer().check(steps.isBetweenValues(1, 100000))();
}

@DataClassName('WeightLogRow')
@TableIndex(name: 'idx_weight_logs_day', columns: {#dayKey})
class WeightLogs extends Table with TimestampColumns {
  IntColumn get id => integer().autoIncrement()();
  RealColumn get weightKg => real().check(weightKg.isBiggerThanValue(0))();
  IntColumn get loggedAt => integer()();
  IntColumn get dayKey => integer()();
  TextColumn get notes => text().nullable()();
}

@DataClassName('BodyMeasurementRow')
@TableIndex(name: 'idx_body_measurements_type_day', columns: {#typeKey, #dayKey})
@TableIndex(name: 'idx_body_measurements_day', columns: {#dayKey})
class BodyMeasurements extends Table with TimestampColumns {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get measuredAt => integer()();
  IntColumn get dayKey => integer()();
  TextColumn get typeKey => textEnum<MeasurementType>()();
  TextColumn get customName => text().nullable()();
  RealColumn get valueCm => real().check(valueCm.isBiggerThanValue(0))();
  TextColumn get notes => text().nullable()();

  @override
  List<String> get customConstraints => [
        "CHECK (type_key <> 'custom' OR (custom_name IS NOT NULL AND length(trim(custom_name)) > 0))",
      ];
}

@DataClassName('UserNutritionProfileRow')
class UserNutritionProfile extends Table {
  IntColumn get id => integer().check(id.equals(1)).withDefault(const Constant(1))();
  RealColumn get heightCm => real().nullable().check(heightCm.isBiggerThanValue(0))();
  RealColumn get targetWeightKg =>
      real().nullable().check(targetWeightKg.isBiggerThanValue(0))();
  IntColumn get birthYear => integer().nullable()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('HealthJournalEntryRow')
class HealthJournalEntries extends Table with TimestampColumns {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get dayKey => integer().unique()();
  IntColumn get hunger => integer().nullable().check(hunger.isBetweenValues(1, 5))();
  IntColumn get energy => integer().nullable().check(energy.isBetweenValues(1, 5))();
  IntColumn get sleepQuality =>
      integer().nullable().check(sleepQuality.isBetweenValues(1, 5))();
  IntColumn get mood => integer().nullable().check(mood.isBetweenValues(1, 5))();
  RealColumn get sleepHours =>
      real().nullable().check(sleepHours.isBetweenValues(0, 24))();
  TextColumn get notes => text().nullable()();
}

@DataClassName('FastingSessionRow')
@TableIndex(name: 'idx_fasting_sessions_start', columns: {#startUtc})
@TableIndex.sql(
  'CREATE UNIQUE INDEX idx_fasting_single_active ON fasting_sessions ((end_utc IS NULL)) WHERE end_utc IS NULL',
)
class FastingSessions extends Table with TimestampColumns {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get startUtc => integer()();
  IntColumn get endUtc => integer().nullable()();
  IntColumn get targetMinutes => integer().check(targetMinutes.isBiggerThanValue(0))();
  TextColumn get notes => text().nullable()();

  @override
  List<String> get customConstraints => ['CHECK (end_utc IS NULL OR end_utc > start_utc)'];
}

@DataClassName('ReminderRow')
@TableIndex(name: 'idx_reminders_enabled', columns: {#enabled})
class Reminders extends Table with TimestampColumns {
  @override
  String get tableName => 'notifications';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 100)();
  TextColumn get body => text().nullable()();
  IntColumn get hour => integer().check(hour.isBetweenValues(0, 23))();
  IntColumn get minute => integer().check(minute.isBetweenValues(0, 59))();
  TextColumn get repeat => textEnum<ReminderRepeat>()();
  IntColumn get weekdaysMask => integer().withDefault(const Constant(0))();
  IntColumn get onceDayKey => integer().nullable()();
  TextColumn get kind => textEnum<ReminderKind>()();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
  TextColumn get soundUri => text().nullable()();
  TextColumn get soundName => text().nullable()();
}

@DataClassName('AppSettingRow')
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
