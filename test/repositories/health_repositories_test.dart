import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/database/app_database.dart';
import 'package:food_tracker/data/local/data_change_notifier.dart';
import 'package:food_tracker/data/models/health.dart';
import 'package:food_tracker/data/repositories/health_repositories.dart';

import '../helpers/test_database.dart';
import '../helpers/test_environment.dart';

void main() {
  late TestEnvironment environment;
  late List<DataChange> changes;

  setUp(() async {
    environment = await TestEnvironment.create();
    environment.healthClock = () => testNow;
    changes = [];
    final subscription = environment.notifier.changes.listen(changes.add);
    addTearDown(subscription.cancel);
  });

  group('JournalRepository', () {
    test('saves, reads and updates a day in place', () async {
      final journal = environment.journal;
      await journal.save(const JournalEntry(dayKey: testToday, hunger: 2, sleepHours: 7.5, notes: '  slept well  '));
      var saved = await journal.forDay(testToday);
      expect(saved!.hunger, 2);
      expect(saved.sleepHours, 7.5);
      expect(saved.notes, 'slept well');
      await journal.save(const JournalEntry(dayKey: testToday, mood: 4));
      saved = await journal.forDay(testToday);
      expect(saved!.mood, 4);
      expect(saved.hunger, isNull);
      expect(saved.notes, isNull);
      expect(await environment.database.select(environment.database.healthJournalEntries).get(), hasLength(1));
      await pumpEventQueue();
      expect(changes, [DataChange.journal, DataChange.journal]);
    });

    test('saving an empty entry removes the day', () async {
      final journal = environment.journal;
      await journal.save(const JournalEntry(dayKey: testToday, energy: 3));
      await journal.save(const JournalEntry(dayKey: testToday, notes: ' '));
      expect(await journal.forDay(testToday), isNull);
    });

    test('rejects values out of range', () async {
      expect(() => environment.journal.save(const JournalEntry(dayKey: testToday, mood: 6)), throwsArgumentError);
      expect(
        () => environment.journal.save(const JournalEntry(dayKey: testToday, sleepHours: 25)),
        throwsArgumentError,
      );
    });

    test('the database also refuses out of range ratings', () async {
      final database = environment.database;
      expect(
        () => database.into(database.healthJournalEntries).insert(
              HealthJournalEntriesCompanion.insert(
                dayKey: testToday,
                hunger: const Value(9),
                createdAt: testTimestamp(),
                updatedAt: testTimestamp(),
              ),
            ),
        throwsConstraintViolation,
      );
    });

    test('delete returns the entry so it can be restored', () async {
      final journal = environment.journal;
      await journal.save(const JournalEntry(dayKey: testToday, mood: 5, notes: 'great'));
      final deleted = await journal.delete(testToday);
      expect(deleted!.notes, 'great');
      expect(await journal.forDay(testToday), isNull);
      expect(await journal.delete(testToday), isNull);
      await journal.save(deleted);
      expect((await journal.forDay(testToday))!.mood, 5);
    });

    test('history is newest first and paged, range is oldest first', () async {
      final journal = environment.journal;
      for (final day in [20261201, 20261205, 20261209, 20261211]) {
        await journal.save(JournalEntry(dayKey: day, mood: 3));
      }
      expect((await journal.history(limit: 2)).map((entry) => entry.dayKey), [20261211, 20261209]);
      expect((await journal.history(limit: 2, offset: 2)).map((entry) => entry.dayKey), [20261205, 20261201]);
      expect((await journal.range(20261205, 20261210)).map((entry) => entry.dayKey), [20261205, 20261209]);
    });
  });

  group('FastingRepository', () {
    test('starts a session and reads it back as active', () async {
      final fasting = environment.fasting;
      final id = await fasting.start(targetMinutes: 16 * 60, at: DateTime(2026, 12, 11, 8));
      final active = await fasting.active();
      expect(active!.id, id);
      expect(active.start, DateTime(2026, 12, 11, 8));
      expect(active.targetMinutes, 960);
      await pumpEventQueue();
      expect(changes, [DataChange.fasting]);
    });

    test('only one session can be active at a time', () async {
      final fasting = environment.fasting;
      await fasting.start(targetMinutes: 16 * 60, at: DateTime(2026, 12, 11, 8));
      expect(
        () => fasting.start(targetMinutes: 12 * 60),
        throwsA(isA<FastingAlreadyActiveException>()),
      );
    });

    test('the database index also blocks a second active session', () async {
      final database = environment.database;
      Future<int> insertActive() => database.into(database.fastingSessions).insert(
            FastingSessionsCompanion.insert(
              startUtc: testTimestamp(),
              targetMinutes: 60,
              createdAt: testTimestamp(),
              updatedAt: testTimestamp(),
            ),
          );
      await insertActive();
      expect(insertActive, throwsA(isA<Exception>()));
    });

    test('rejects future starts and targets out of range', () async {
      final fasting = environment.fasting;
      expect(() => fasting.start(targetMinutes: 960, at: DateTime(2026, 12, 11, 14)), throwsArgumentError);
      expect(() => fasting.start(targetMinutes: 30), throwsArgumentError);
      expect(() => fasting.start(targetMinutes: FastingRepository.maxTargetMinutes + 1), throwsArgumentError);
      expect(await fasting.active(), isNull);
    });

    test('finish stores the end and frees the active slot', () async {
      final fasting = environment.fasting;
      final id = await fasting.start(targetMinutes: 60, at: DateTime(2026, 12, 11, 11));
      final finished = await fasting.finish(id, at: DateTime(2026, 12, 11, 13));
      expect(finished.end, DateTime(2026, 12, 11, 13));
      expect(finished.reachedTarget(finished.end!), isTrue);
      expect(await fasting.active(), isNull);
      expect((await fasting.history()).single.id, id);
      expect(() => fasting.finish(id), throwsStateError);
      await fasting.start(targetMinutes: 60, at: DateTime(2026, 12, 11, 13, 15));
      expect(await fasting.active(), isNotNull);
    });

    test('finish refuses an end at or before the start', () async {
      final fasting = environment.fasting;
      final id = await fasting.start(targetMinutes: 60, at: DateTime(2026, 12, 11, 12));
      expect(() => fasting.finish(id, at: DateTime(2026, 12, 11, 12)), throwsArgumentError);
      expect(() => fasting.finish(id, at: DateTime(2026, 12, 11, 11)), throwsArgumentError);
      expect(() => fasting.finish(999), throwsStateError);
      expect(await fasting.active(), isNotNull);
    });

    test('update edits the start and target of the active session', () async {
      final fasting = environment.fasting;
      final id = await fasting.start(targetMinutes: 60, at: DateTime(2026, 12, 11, 12));
      await fasting.update(FastingSession(id: id, start: DateTime(2026, 12, 11, 6), targetMinutes: 18 * 60));
      final active = await fasting.active();
      expect(active!.start, DateTime(2026, 12, 11, 6));
      expect(active.targetMinutes, 1080);
      expect(
        () => fasting.update(FastingSession(id: 999, start: DateTime(2026, 12, 11, 6), targetMinutes: 60)),
        throwsStateError,
      );
      expect(
        () => fasting.update(FastingSession(start: DateTime(2026, 12, 11, 6), targetMinutes: 60)),
        throwsArgumentError,
      );
    });

    test('delete returns the session and restore brings it back', () async {
      final fasting = environment.fasting;
      final id = await fasting.start(targetMinutes: 60, at: DateTime(2026, 12, 10, 8));
      await fasting.finish(id, at: DateTime(2026, 12, 10, 10));
      final deleted = await fasting.delete(id);
      expect(deleted!.end, DateTime(2026, 12, 10, 10));
      expect(await fasting.history(), isEmpty);
      expect(await fasting.delete(id), isNull);
      await fasting.restore(deleted);
      expect((await fasting.history()).single.id, id);
    });

    test('restoring an active session fails while another is active', () async {
      final fasting = environment.fasting;
      final id = await fasting.start(targetMinutes: 60, at: DateTime(2026, 12, 11, 8));
      final deleted = await fasting.delete(id);
      await fasting.start(targetMinutes: 60, at: DateTime(2026, 12, 11, 9));
      expect(() => fasting.restore(deleted!), throwsA(isA<FastingAlreadyActiveException>()));
    });

    test('history lists completed sessions by end, newest first, and pages', () async {
      final fasting = environment.fasting;
      for (var day = 1; day <= 3; day++) {
        final id = await fasting.start(targetMinutes: 60, at: DateTime(2026, 12, day, 8));
        await fasting.finish(id, at: DateTime(2026, 12, day, 20));
      }
      await fasting.start(targetMinutes: 60, at: DateTime(2026, 12, 11, 8));
      final history = await fasting.history(limit: 2);
      expect(history.map((session) => session.start.day), [3, 2]);
      expect((await fasting.history(limit: 2, offset: 2)).map((session) => session.start.day), [1]);
    });

    test('completedBetween filters by end time', () async {
      final fasting = environment.fasting;
      final first = await fasting.start(targetMinutes: 60, at: DateTime(2026, 11, 30, 20));
      await fasting.finish(first, at: DateTime(2026, 12, 1, 8));
      final second = await fasting.start(targetMinutes: 60, at: DateTime(2026, 12, 5, 20));
      await fasting.finish(second, at: DateTime(2026, 12, 6, 8));
      final sessions = await fasting.completedBetween(DateTime(2026, 12, 2), DateTime(2026, 12, 12));
      expect(sessions.single.id, second);
    });
  });

  test('an active fast survives closing and reopening the database', () async {
    final directory = Directory.systemTemp.createTempSync('food_tracker_fasting_');
    addTearDown(() => directory.deleteSync(recursive: true));
    final file = File('${directory.path}/app.sqlite');
    final firstDatabase = AppDatabase(NativeDatabase(file));
    final firstRepository = FastingRepository(firstDatabase, DataChangeNotifier(), clock: () => testNow);
    await firstRepository.start(targetMinutes: 16 * 60, at: DateTime(2026, 12, 11, 6));
    await firstDatabase.close();

    final secondDatabase = AppDatabase(NativeDatabase(file));
    addTearDown(secondDatabase.close);
    final later = DateTime(2026, 12, 11, 20);
    final secondRepository = FastingRepository(secondDatabase, DataChangeNotifier(), clock: () => later);
    final active = await secondRepository.active();
    expect(active!.start, DateTime(2026, 12, 11, 6));
    expect(active.elapsed(later), const Duration(hours: 14));
  });
}
