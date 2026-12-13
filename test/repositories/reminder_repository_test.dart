import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/core/database/app_database.dart';
import 'package:food_tracker/data/local/data_change_notifier.dart';
import 'package:food_tracker/data/models/reminder.dart';
import 'package:food_tracker/data/repositories/reminder_repository.dart';

import '../helpers/test_database.dart';
import '../helpers/test_environment.dart';

void main() {
  late TestEnvironment environment;
  late List<DataChange> changes;

  setUp(() async {
    environment = await TestEnvironment.create();
    changes = [];
    final subscription = environment.notifier.changes.listen(changes.add);
    addTearDown(subscription.cancel);
  });

  const water = Reminder(title: '  Drink water ', hour: 10, minute: 0, repeat: ReminderRepeat.daily, kind: ReminderKind.water);

  test('saves, reads back and orders reminders by time', () async {
    final repository = environment.reminders;
    final late = await repository.save(water);
    final early = await repository.save(
      const Reminder(
        title: 'Weigh in',
        body: '  Before breakfast  ',
        hour: 7,
        minute: 15,
        repeat: ReminderRepeat.weekdays,
        weekdays: {DateTime.saturday, DateTime.tuesday},
        onceDayKey: 20261212,
        kind: ReminderKind.weight,
      ),
    );
    final all = await repository.all();
    expect(all.map((item) => item.id), [early, late]);
    expect(all.first.body, 'Before breakfast');
    expect(all.first.weekdays, {DateTime.saturday, DateTime.tuesday});
    expect(all.first.onceDayKey, isNull);
    expect(all.last.title, 'Drink water');
    expect(all.last.weekdays, isEmpty);
    expect(await repository.getById(999), isNull);
    await pumpEventQueue();
    expect(changes, [DataChange.reminders, DataChange.reminders]);
  });

  test('updates, toggles and lists enabled reminders', () async {
    final repository = environment.reminders;
    final id = await repository.save(water);
    await repository.save(water.copyWith(id: id, title: 'Water', hour: 11, clearBody: true));
    expect((await repository.getById(id))!.hour, 11);
    await repository.setEnabled(id, false);
    expect(await repository.enabled(), isEmpty);
    await repository.setEnabled(id, true);
    expect((await repository.enabled()).single.title, 'Water');
    expect(() => repository.setEnabled(999, true), throwsStateError);
    expect(() => repository.save(water.copyWith(id: 999)), throwsStateError);
  });

  test('rejects invalid reminders and enforces the database checks', () async {
    final repository = environment.reminders;
    expect(() => repository.save(water.copyWith(title: ' ')), throwsArgumentError);
    expect(() => repository.save(water.copyWith(repeat: ReminderRepeat.weekdays)), throwsArgumentError);
    expect(() => repository.save(water.copyWith(repeat: ReminderRepeat.once)), throwsArgumentError);
    expect(
      () => environment.database.customStatement(
        "INSERT INTO notifications (title, hour, minute, repeat, kind, created_at, updated_at) VALUES ('x', 25, 0, 'daily', 'water', 0, 0)",
      ),
      throwsConstraintViolation,
    );
  });

  test('delete returns the reminder so it can be restored with the same id', () async {
    final repository = environment.reminders;
    final id = await repository.save(water);
    final removed = await repository.delete(id);
    expect(removed!.id, id);
    expect(await repository.all(), isEmpty);
    expect(await repository.delete(id), isNull);
    await repository.restore(removed);
    await repository.restore(removed);
    expect((await repository.all()).single.id, id);
    expect(() => repository.restore(water), throwsArgumentError);
  });

  test('remembers the time zone used for scheduling', () async {
    final repository = environment.reminders;
    expect(await repository.savedTimeZone(), isNull);
    await repository.saveTimeZone('Asia/Riyadh');
    await repository.saveTimeZone('Europe/London');
    expect(await repository.savedTimeZone(), 'Europe/London');
  });



  test('each reminder stores its own sound and can go back to the default', () async {
    final repository = environment.reminders;
    const bell = ReminderSound(uri: 'content://media/7', name: 'Bell');
    final id = await repository.save(water.copyWith(sound: bell));
    final plain = await repository.save(water);
    expect((await repository.getById(id))!.sound, bell);
    expect((await repository.getById(plain))!.sound, isNull);
    await repository.save((await repository.getById(id))!.copyWith(clearSound: true));
    expect((await repository.getById(id))!.sound, isNull);
    final removed = await repository.delete(plain);
    await repository.restore(removed!.copyWith(sound: bell));
    expect((await repository.getById(plain))!.sound, bell);
  });

  test('upgrading a version 3 database adds the sound columns and keeps reminders', () async {
    final directory = Directory.systemTemp.createTempSync('food_tracker_migration_v3_');
    addTearDown(() => directory.deleteSync(recursive: true));
    final file = File('${directory.path}/v3.sqlite');
    final legacy = AppDatabase(NativeDatabase(file));
    final id = await ReminderRepository(legacy, DataChangeNotifier()).save(water);
    await legacy.customStatement('ALTER TABLE notifications DROP COLUMN sound_uri');
    await legacy.customStatement('ALTER TABLE notifications DROP COLUMN sound_name');
    await legacy.customStatement('PRAGMA user_version = 3');
    await legacy.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    final repository = ReminderRepository(upgraded, DataChangeNotifier());
    final kept = await repository.getById(id);
    expect(kept!.title, 'Drink water');
    expect(kept.sound, isNull);
    await repository.save(kept.copyWith(sound: const ReminderSound(uri: 'content://media/3', name: 'Ding')));
    expect((await repository.getById(id))!.sound?.name, 'Ding');
  });
}
