import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/services/backup_service.dart';
import 'package:food_tracker/app/core/services/csv_export_service.dart';
import 'package:food_tracker/app/core/services/settings_service.dart';
import 'package:food_tracker/app/localization/app_language.dart';
import 'package:food_tracker/app/routes/app_routes.dart';
import 'package:food_tracker/modules/backup/views/backup_view.dart';
import 'package:food_tracker/modules/home/home_controller.dart';
import 'package:food_tracker/modules/settings/settings_controller.dart';
import 'package:get/get.dart';

import '../helpers/test_app.dart';
import '../helpers/test_environment.dart';

final BackupManifest _manifest = BackupManifest(
  formatVersion: 1,
  schemaVersion: 1,
  appVersion: BackupService.appVersion,
  createdAt: DateTime.utc(2026, 12, 1, 9),
  counts: const {'food_entries': 42, 'food_templates': 7},
  databaseSha256: 'sha',
  imageCount: 3,
);

class _FakeBackupService extends Fake implements BackupService {
  Object? createError;
  Object? stageError;
  int created = 0;
  final List<StagedBackup> restored = [];
  final List<StagedBackup> discarded = [];
  Map<String, String> preferences = const {};

  @override
  Future<Directory> clearWorkDirectory() async => Directory('unused');

  @override
  Future<(File, BackupManifest)> createBackup() async {
    final error = createError;
    if (error != null) throw error;
    created++;
    return (File('food_tracker_backup.ftbak'), _manifest);
  }

  @override
  Future<StagedBackup> stage(File source) async {
    final error = stageError;
    if (error != null) throw error;
    return StagedBackup(manifest: _manifest, directory: Directory('staged'), preferences: preferences, imageNames: const []);
  }

  @override
  Future<void> restore(StagedBackup staged) async => restored.add(staged);

  @override
  Future<void> discard(StagedBackup staged) async => discarded.add(staged);
}

class _FakeCsvExportService extends Fake implements CsvExportService {
  int rowCount = 12;
  final List<(ExportDataset, int?, int)> requests = [];

  @override
  Future<CsvExport?> export(ExportDataset dataset, {int? fromDayKey, required int toDayKey}) async {
    requests.add((dataset, fromDayKey, toDayKey));
    if (rowCount == 0) return null;
    return CsvExport(file: File('export.csv'), rowCount: rowCount);
  }
}

void main() {
  setUp(resetGetX);
  tearDown(Get.reset);

  late _FakeBackupService backups;
  late _FakeCsvExportService exports;

  Future<TestEnvironment> open(WidgetTester tester, {AppLanguage language = AppLanguage.english, ThemeMode themeMode = ThemeMode.light}) async {
    final environment = await TestEnvironment.create(language: language, themeMode: themeMode);
    backups = _FakeBackupService();
    exports = _FakeCsvExportService();
    environment.backupService = backups;
    environment.csvService = exports;
    await environment.pumpApp(tester, language: language, themeMode: themeMode);
    Get.find<HomeController>().selectTab(3);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const ValueKey('settings_backup')), 300);
    await tester.ensureVisible(find.byKey(const ValueKey('settings_backup')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings_backup')));
    await tester.pumpAndSettle();
    return environment;
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    if (find.byKey(ValueKey(key)).evaluate().isEmpty) {
      await tester.dragUntilVisible(find.byKey(ValueKey(key)), find.byKey(const ValueKey('backup_list')), const Offset(0, -200));
    }
    await tester.ensureVisible(find.byKey(ValueKey(key)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey(key)));
    await tester.pumpAndSettle();
  }

  testWidgets('settings opens backup and export with all three sections', (tester) async {
    await open(tester);
    expect(find.byType(BackupView), findsOneWidget);
    expect(find.text('Backup'), findsOneWidget);
    expect(find.text('Restore'), findsOneWidget);
    await tester.drag(find.byKey(const ValueKey('backup_list')), const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(find.text('Export to CSV'), findsOneWidget);
    expect(find.textContaining('left empty, not 0'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('saving a backup hands it to the phone and confirms', (tester) async {
    final environment = await open(tester);
    await tapKey(tester, 'backup_save');
    expect(backups.created, 1);
    expect(environment.transfers.saved.single.path, 'food_tracker_backup.ftbak');
    expect(find.text('Backup created'), findsOneWidget);
  });

  testWidgets('a cancelled share stays quiet and a failed backup explains why', (tester) async {
    final environment = await open(tester);
    environment.transfers.shareResult = false;
    await tapKey(tester, 'backup_share');
    expect(environment.transfers.shared, hasLength(1));
    expect(find.text('Backup created'), findsNothing);

    backups.createError = const FileSystemException('No space left');
    await tapKey(tester, 'backup_save');
    expect(find.text('The backup could not be created. Check that the phone has free space.'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byKey(const ValueKey('backup_save'))).onPressed, isNotNull);
  });

  testWidgets('restoring asks for confirmation with a summary, then applies the backup settings', (tester) async {
    final environment = await open(tester);
    environment.transfers.nextPick = File('picked.ftbak');
    backups.preferences = {
      SettingsService.themeModeKey: 'dark',
      SettingsService.mainColorKey: 'FF1E88E5',
    };
    await tapKey(tester, 'backup_restore');
    expect(find.text('Replace all data?'), findsOneWidget);
    expect(find.textContaining('42 diary entries, 7 saved foods and 3 photos'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Restore'));
    await tester.pumpAndSettle();
    expect(backups.restored, hasLength(1));
    expect(backups.discarded, isEmpty);
    expect(find.text('Backup restored'), findsOneWidget);
    expect(Get.find<SettingsController>().themeMode, ThemeMode.dark);
    expect(Get.find<SettingsController>().mainColor, const Color(0xFF1E88E5));
  });

  testWidgets('cancelling the confirmation discards the staged backup', (tester) async {
    final environment = await open(tester);
    environment.transfers.nextPick = File('picked.ftbak');
    await tapKey(tester, 'backup_restore');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(backups.restored, isEmpty);
    expect(backups.discarded, hasLength(1));
  });

  testWidgets('an invalid backup file is explained', (tester) async {
    final environment = await open(tester);
    environment.transfers.nextPick = File('photo.jpg');
    backups.stageError = const BackupException('backup_error_newer');
    await tapKey(tester, 'backup_restore');
    expect(find.text('This backup was made by a newer version of the app. Update the app and try again.'), findsOneWidget);
    expect(find.text('Replace all data?'), findsNothing);
  });

  testWidgets('CSV export uses the chosen data and period and reports empty periods', (tester) async {
    final environment = await open(tester);
    await tapKey(tester, 'export_dataset_weight');
    await tapKey(tester, 'export_range_all');
    await tapKey(tester, 'export_share');
    expect(exports.requests.single.$1, ExportDataset.weight);
    expect(exports.requests.single.$2, isNull);
    expect(environment.transfers.shared.single.mimeType, CsvExportService.mimeType);
    expect(find.text('Exported 12 rows'), findsOneWidget);

    exports.rowCount = 0;
    await tapKey(tester, 'export_range_last7');
    await tapKey(tester, 'export_save');
    expect(exports.requests.last.$2, isNotNull);
    expect(find.text('There is nothing to export for this period.'), findsOneWidget);
    expect(environment.transfers.saved, isEmpty);
  });

  testWidgets('backup screen renders right to left in Arabic', (tester) async {
    await open(tester, language: AppLanguage.arabic);
    expect(Directionality.of(tester.element(find.byType(BackupView))), TextDirection.rtl);
    expect(find.text('النسخ الاحتياطي والتصدير'), findsOneWidget);
    expect(find.text('حفظ نسخة احتياطية'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the backup route can be opened directly', (tester) async {
    final environment = await TestEnvironment.create();
    environment.backupService = _FakeBackupService();
    environment.csvService = _FakeCsvExportService();
    await environment.pumpApp(tester);
    await environment.pushRoute(tester, AppRoutes.backup);
    expect(find.byType(BackupView), findsOneWidget);
  });
}
