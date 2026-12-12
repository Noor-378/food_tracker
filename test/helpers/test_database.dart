import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/database/app_database.dart';

AppDatabase createTestDatabase() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase.memory());
}

int testTimestamp([DateTime? at]) =>
    (at ?? DateTime.utc(2026, 1, 15, 12)).toUtc().millisecondsSinceEpoch;

final Matcher throwsConstraintViolation = throwsA(
  predicate<Object>(
    (error) => error.toString().toLowerCase().contains('constraint failed'),
    'a SQLite constraint violation',
  ),
);
