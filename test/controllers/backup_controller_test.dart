import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/services/backup_service.dart';
import 'package:food_tracker/app/core/services/csv_export_service.dart';
import 'package:food_tracker/app/core/services/settings_service.dart';
import 'package:food_tracker/modules/backup/backup_controller.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as p;

import '../helpers/test_environment.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => Get.testMode = true);
  tearDown(Get.reset);

  BackupController controllerFor(
    TestEnvironment environment, {
    bool confirm = true,
    List<BackupManifest>? confirmations,
    List<Map<String, String>>? appliedPreferences,
  }) =>
      BackupController(
        backups: environment.backupService,
        exports: environment.csvService,
        transfers: environment.transfers,
        confirmRestore: (manifest) async {
          confirmations?.add(manifest);
          return confirm;
        },
        applyPreferences: (preferences) async => appliedPreferences?.add(preferences),
        clock: () => testNow,
      )..onInit();

  File keep(List<int> bytes) {
    final directory = Directory.systemTemp.createTempSync('picked_');
    addTearDown(() => directory.deleteSync(recursive: true));
    return File(p.join(directory.path, 'picked.ftbak'))..writeAsBytesSync(bytes);
  }

  Future<List<String>> titles(TestEnvironment environment) async =>
      (await environment.database.select(environment.database.foodEntries).get()).map((row) => row.title).toList();

  test('saving and sharing a backup hand the zip file to the phone', () async {
    final environment = await TestEnvironment.create();
    await environment.entries.add(sampleEntry());
    final controller = controllerFor(environment);

    await controller.saveBackup();
    final saved = environment.transfers.saved.single;
    expect(saved.mimeType, BackupService.mimeType);
    expect(p.extension(saved.path), '.ftbak');
    expect(saved.bytes!.take(2), [0x50, 0x4B]);
    expect(controller.isBusy, isFalse);

    await controller.shareBackup();
    expect(environment.transfers.shared.single.subject, 'backup_share_subject'.tr);
  });

  test('only one task runs at a time', () async {
    final environment = await TestEnvironment.create();
    final controller = controllerFor(environment);
    final first = controller.saveBackup();
    expect(controller.runningTask, BackupTask.saveBackup);
    await controller.shareBackup();
    await controller.saveCsv();
    await first;
    expect(environment.transfers.saved, hasLength(1));
    expect(environment.transfers.shared, isEmpty);
  });

  test('a restore shows the backup first, then replaces the data and applies its settings', () async {
    final environment = await TestEnvironment.create();
    await environment.entries.add(sampleEntry(title: 'From backup'));
    final controller = controllerFor(environment);
    await controller.saveBackup();
    environment.transfers.nextPick = keep(environment.transfers.saved.single.bytes!);
    await environment.entries.add(sampleEntry(title: 'Added after'));

    final confirmations = <BackupManifest>[];
    final applied = <Map<String, String>>[];
    final restoring = controllerFor(environment, confirmations: confirmations, appliedPreferences: applied);
    await restoring.restore();

    expect(confirmations.single.countOf('food_entries'), 1);
    expect(await titles(environment), ['From backup']);
    expect(applied.single[SettingsService.languageKey], 'en');
    expect(restoring.isBusy, isFalse);
  });

  test('declining or cancelling a restore keeps the data and cleans up', () async {
    final environment = await TestEnvironment.create();
    await environment.entries.add(sampleEntry(title: 'Kept'));
    final controller = controllerFor(environment, confirm: false);
    await controller.saveBackup();
    environment.transfers.nextPick = keep(environment.transfers.saved.single.bytes!);
    await environment.entries.add(sampleEntry(title: 'Also kept'));

    await controller.restore();
    expect(await titles(environment), ['Kept', 'Also kept']);
    final staging = environment.transferDirectory.listSync().where((entity) => p.basename(entity.path).startsWith('restore_'));
    expect(staging, isEmpty);

    environment.transfers.nextPick = null;
    await controller.restore();
    expect(environment.transfers.pickCalls, 2);
    expect(controller.isBusy, isFalse);
  });

  test('a file that is not a backup is reported without touching the data', () async {
    final environment = await TestEnvironment.create();
    await environment.entries.add(sampleEntry(title: 'Safe'));
    environment.transfers.nextPick = keep([1, 2, 3]);
    final confirmations = <BackupManifest>[];
    final controller = controllerFor(environment, confirmations: confirmations);
    await controller.restore();
    expect(confirmations, isEmpty);
    expect(await titles(environment), ['Safe']);
    expect(controller.isBusy, isFalse);
  });

  test('a failed save or share is logged and the screen becomes usable again', () async {
    final environment = await TestEnvironment.create();
    environment.transfers.failWith = const FileSystemException('disk full');
    final controller = controllerFor(environment);
    await controller.saveBackup();
    await controller.shareCsv();
    expect(controller.isBusy, isFalse);
  });

  test('CSV export uses the chosen data and period', () async {
    final environment = await TestEnvironment.create();
    environment.waterClock = () => testNow;
    await environment.water.add(300);
    environment.waterClock = () => testNow.subtract(const Duration(days: 40));
    await environment.water.add(200);
    final controller = controllerFor(environment);

    controller.setDataset(ExportDataset.water);
    controller.setRange(ExportRange.last30);
    await controller.saveCsv();
    final saved = environment.transfers.saved.single;
    expect(saved.mimeType, CsvExportService.mimeType);
    expect(p.basename(saved.path), 'food_tracker_water_20261112_20261211.csv');
    expect(String.fromCharCodes(saved.bytes!).split('\r\n'), hasLength(3));

    controller.setRange(ExportRange.all);
    await controller.shareCsv();
    expect(p.basename(environment.transfers.shared.single.path), 'food_tracker_water_all_20261211.csv');

    controller.setDataset(ExportDataset.weight);
    await controller.saveCsv();
    expect(environment.transfers.saved, hasLength(1));
  });
}
