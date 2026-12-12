import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/core/database/app_database.dart';
import 'package:food_tracker/app/core/services/backup_service.dart';
import 'package:food_tracker/app/core/services/settings_service.dart';
import 'package:food_tracker/app/localization/app_language.dart';
import 'package:food_tracker/data/local/data_change_notifier.dart';
import 'package:food_tracker/data/models/reminder.dart';
import 'package:path/path.dart' as p;

import '../helpers/test_environment.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<File> writeImage(TestEnvironment environment, String name, List<int> bytes) async {
    await environment.images.imagesDirectory.create(recursive: true);
    final file = environment.images.resolve('images/$name');
    await file.writeAsBytes(bytes);
    return file;
  }

  Future<void> seed(TestEnvironment environment) async {
    await writeImage(environment, 'oats.jpg', [1, 2, 3, 4]);
    final templateId = await environment.templates.save(sampleTemplate(title: 'Yogurt'));
    await environment.entries.add(sampleEntry(title: 'Oatmeal', imagePath: 'images/oats.jpg', templateId: templateId));
    await environment.entries.add(sampleEntry(title: 'Missing photo', imagePath: 'images/gone.jpg', calories: null));
    await environment.water.add(500);
    await environment.reminders.save(
      const Reminder(title: 'Water', hour: 9, minute: 0, repeat: ReminderRepeat.daily, kind: ReminderKind.water),
    );
  }

  Archive readArchive(File file) => ZipDecoder().decodeBytes(file.readAsBytesSync());

  Future<File> zipOf(TestEnvironment environment, Map<String, List<int>> entries) async {
    final archive = Archive();
    for (final MapEntry(:key, :value) in entries.entries) {
      archive.add(ArchiveFile(key, value.length, value));
    }
    final file = File(p.join(environment.transferDirectory.path, 'crafted_${entries.length}.ftbak'));
    await file.writeAsBytes(ZipEncoder().encodeBytes(archive));
    return file;
  }

  Future<Map<String, List<int>>> entriesOf(File backup) async => {
        for (final file in readArchive(backup))
          if (file.isFile) file.name: file.readBytes()!,
      };

  Future<File> rebuilt(TestEnvironment environment, File backup, void Function(Map<String, List<int>> entries) change) async {
    final entries = await entriesOf(backup);
    change(entries);
    final copy = await zipOf(environment, entries);
    return copy;
  }

  Map<String, Object?> manifestOf(Map<String, List<int>> entries) =>
      jsonDecode(utf8.decode(entries[BackupService.manifestEntry]!)) as Map<String, Object?>;

  Future<File> backupElsewhere(TestEnvironment environment) async {
    final (file, _) = await environment.backupService.createBackup();
    final kept = File(p.join(Directory.systemTemp.createTempSync('kept_').path, p.basename(file.path)));
    addTearDown(() => kept.parent.deleteSync(recursive: true));
    return file.copy(kept.path);
  }

  test('allowed archive entries exclude paths that could escape the staging folder', () {
    expect(BackupService.isAllowedEntry('manifest.json'), isTrue);
    expect(BackupService.isAllowedEntry('database.sqlite'), isTrue);
    expect(BackupService.isAllowedEntry('prefs.json'), isTrue);
    expect(BackupService.isAllowedEntry('images/a.jpg'), isTrue);
    for (final name in ['../x', 'images/../../x', 'images/..', 'images/', 'images/a/b.jpg', r'images/a\b.jpg', 'images/c:x', 'other.txt', '/manifest.json']) {
      expect(BackupService.isAllowedEntry(name), isFalse, reason: name);
    }
    expect(BackupService.fileNameFor(DateTime(2026, 3, 4, 5, 6)), 'food_tracker_backup_20260304_0506.ftbak');
  });

  test('manifest survives json and rejects incomplete data', () {
    final manifest = BackupManifest(
      formatVersion: 1,
      schemaVersion: 1,
      appVersion: '1.0.0+1',
      createdAt: DateTime.utc(2026, 12, 11, 10),
      counts: const {'food_entries': 3},
      databaseSha256: 'abc',
      imageCount: 2,
    );
    final restored = BackupManifest.fromJson(jsonDecode(jsonEncode(manifest.toJson())) as Map<String, Object?>);
    expect(restored.createdAt, manifest.createdAt);
    expect(restored.countOf('food_entries'), 3);
    expect(restored.countOf('water_logs'), 0);
    expect(restored.imageCount, 2);
    expect(() => BackupManifest.fromJson(const {'formatVersion': 1}), throwsFormatException);
    expect(
      () => BackupManifest.fromJson(const {
        'formatVersion': 1,
        'schemaVersion': 1,
        'createdAtUtc': '2026-01-01T00:00:00Z',
        'databaseSha256': 'x',
        'counts': {'food_entries': 'three'},
      }),
      throwsFormatException,
    );
  });

  test('a backup holds a database snapshot, settings and every existing photo', () async {
    final environment = await TestEnvironment.create(language: AppLanguage.arabic, themeMode: ThemeMode.dark);
    await seed(environment);
    final (file, manifest) = await environment.backupService.createBackup();

    expect(p.basename(file.path), 'food_tracker_backup_20261211_1330.ftbak');
    final entries = await entriesOf(file);
    expect(entries.keys, unorderedEquals(['manifest.json', 'database.sqlite', 'prefs.json', 'images/oats.jpg']));
    expect(entries['images/oats.jpg'], [1, 2, 3, 4]);
    expect(manifest.imageCount, 1);
    expect(manifest.countOf('food_entries'), 2);
    expect(manifest.countOf('notifications'), 1);
    expect(manifest.countOf('categories'), greaterThan(0));
    expect(manifest.schemaVersion, environment.database.schemaVersion);
    expect(manifestOf(entries)['databaseSha256'], manifest.databaseSha256);
    expect(jsonDecode(utf8.decode(entries['prefs.json']!)), {
      SettingsService.languageKey: 'ar',
      SettingsService.themeModeKey: 'dark',
      SettingsService.mainColorKey: 'FF2E7D32',
    });
    expect(Directory(p.join(environment.transferDirectory.path, 'snapshot')).existsSync(), isFalse);
  });

  test('restoring a backup replaces every table and brings photos back', () async {
    final environment = await TestEnvironment.create();
    await seed(environment);
    final backup = await backupElsewhere(environment);
    final before = await environment.backupService.createBackup();

    await environment.entries.add(sampleEntry(title: 'Added later'));
    await environment.water.add(900);
    await (environment.database.delete(environment.database.reminders)).go();
    await environment.images.resolve('images/oats.jpg').delete();

    final changes = <DataChange>[];
    final subscription = environment.notifier.changes.listen(changes.add);
    addTearDown(subscription.cancel);
    final staged = await environment.backupService.stage(backup);
    expect(staged.manifest.countOf('food_entries'), 2);
    expect(staged.imageNames, ['oats.jpg']);
    expect(staged.preferences[SettingsService.languageKey], 'en');
    await environment.backupService.restore(staged);
    await pumpEventQueue();

    final titles = (await environment.database.select(environment.database.foodEntries).get()).map((row) => row.title);
    expect(titles, unorderedEquals(['Oatmeal', 'Missing photo']));
    expect(await environment.database.select(environment.database.waterLogs).get(), hasLength(1));
    expect((await environment.reminders.all()).single.title, 'Water');
    expect(environment.images.resolve('images/oats.jpg').readAsBytesSync(), [1, 2, 3, 4]);
    expect(staged.directory.existsSync(), isFalse);
    expect(changes.toSet(), DataChange.values.toSet());

    final (_, after) = await environment.backupService.createBackup();
    expect(after.counts, before.$2.counts);
    final nextId = await environment.entries.add(sampleEntry(title: 'Next'));
    expect(nextId, 3);
  });

  test('files that are not valid backups are rejected and leave no staging folder', () async {
    final environment = await TestEnvironment.create();
    await seed(environment);
    final backup = await backupElsewhere(environment);

    Future<void> expectRejected(File file, String key) async {
      await expectLater(
        environment.backupService.stage(file),
        throwsA(isA<BackupException>().having((error) => error.messageKey, 'messageKey', key)),
      );
    }

    final notZip = File(p.join(environment.transferDirectory.path, 'notes.txt'))..writeAsStringSync('hello');
    await expectRejected(notZip, 'backup_error_invalid');
    await expectRejected(File(p.join(environment.transferDirectory.path, 'missing.ftbak')), 'backup_error_invalid');
    await expectRejected(await rebuilt(environment, backup, (entries) => entries['../escape.txt'] = [1]), 'backup_error_invalid');
    await expectRejected(await rebuilt(environment, backup, (entries) => entries.remove('database.sqlite')), 'backup_error_invalid');
    await expectRejected(
      await rebuilt(environment, backup, (entries) => entries['manifest.json'] = utf8.encode('not json')),
      'backup_error_invalid',
    );

    void withManifest(Map<String, List<int>> entries, void Function(Map<String, Object?> manifest) change) {
      final manifest = manifestOf(entries);
      change(manifest);
      entries['manifest.json'] = utf8.encode(jsonEncode(manifest));
    }

    await expectRejected(
      await rebuilt(environment, backup, (entries) => withManifest(entries, (manifest) => manifest['formatVersion'] = 2)),
      'backup_error_version',
    );
    await expectRejected(
      await rebuilt(environment, backup, (entries) => withManifest(entries, (manifest) => manifest['schemaVersion'] = 99)),
      'backup_error_newer',
    );
    await expectRejected(
      await rebuilt(environment, backup, (entries) {
        final database = List<int>.of(entries['database.sqlite']!);
        database[database.length ~/ 2] ^= 0xff;
        entries['database.sqlite'] = database;
      }),
      'backup_error_corrupt',
    );
    await expectRejected(
      await rebuilt(environment, backup, (entries) {
        final garbage = utf8.encode('this is not an sqlite database at all, just text' * 200);
        entries['database.sqlite'] = garbage;
        withManifest(entries, (manifest) => manifest['databaseSha256'] = sha256.convert(garbage).toString());
      }),
      'backup_error_invalid',
    );

    final leftovers = environment.transferDirectory.listSync().where((entity) => p.basename(entity.path).startsWith('restore_'));
    expect(leftovers, isEmpty);
    expect(await environment.database.select(environment.database.foodEntries).get(), hasLength(2));
  });

  test('a backup whose data breaks a rule is rolled back and nothing changes', () async {
    final environment = await TestEnvironment.create();
    await seed(environment);
    final backup = await backupElsewhere(environment);
    final staged = await environment.backupService.stage(backup);

    final broken = AppDatabase(NativeDatabase(staged.databaseFile));
    await broken.customStatement('PRAGMA foreign_keys = OFF');
    await broken.customStatement('UPDATE food_entries SET category_id = 9999');
    await broken.close();

    await environment.entries.add(sampleEntry(title: 'Kept'));
    await expectLater(
      environment.backupService.restore(staged),
      throwsA(isA<BackupException>().having((error) => error.messageKey, 'messageKey', 'backup_error_restore')),
    );
    final titles = (await environment.database.select(environment.database.foodEntries).get()).map((row) => row.title);
    expect(titles, unorderedEquals(['Oatmeal', 'Missing photo', 'Kept']));
    final attached = await environment.database.customSelect('PRAGMA database_list').get();
    expect(attached.map((row) => row.data['name']), isNot(contains(BackupService.attachedName)));
    expect(staged.directory.existsSync(), isFalse);
  });

  test('a declined restore can be discarded', () async {
    final environment = await TestEnvironment.create();
    final backup = await backupElsewhere(environment);
    final staged = await environment.backupService.stage(backup);
    expect(staged.imageNames, isEmpty);
    expect(staged.databaseFile.existsSync(), isTrue);
    await environment.backupService.discard(staged);
    expect(staged.directory.existsSync(), isFalse);
  });
}
