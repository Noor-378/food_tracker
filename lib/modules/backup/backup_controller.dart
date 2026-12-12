import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/core/services/app_logger.dart';
import '../../app/core/services/backup_service.dart';
import '../../app/core/services/csv_export_service.dart';
import '../../app/core/services/file_transfer_gateway.dart';
import '../../app/core/services/settings_service.dart';
import '../../app/core/utils/app_formatters.dart';
import '../../app/core/utils/day_key.dart';
import '../../app/core/widgets/app_feedback.dart';
import '../../app/core/widgets/confirm_dialog.dart';
import '../../app/localization/app_language.dart';
import '../settings/settings_controller.dart';

typedef RestoreConfirmer = Future<bool> Function(BackupManifest manifest);
typedef PreferencesApplier = Future<void> Function(Map<String, String> preferences);

enum BackupTask { saveBackup, shareBackup, restore, saveCsv, shareCsv }

class BackupController extends GetxController {
  BackupController({
    required this._backups,
    required this._exports,
    required this._transfers,
    RestoreConfirmer? confirmRestore,
    PreferencesApplier? applyPreferences,
    DateTime Function()? clock,
  })  : _confirmRestore = confirmRestore ?? confirmWithDialog,
        _applyPreferences = applyPreferences ?? applyThroughSettings,
        _clock = clock ?? DateTime.now;

  static const String actionsId = 'actions';
  static const String exportId = 'export';

  final BackupService _backups;
  final CsvExportService _exports;
  final FileTransferGateway _transfers;
  final RestoreConfirmer _confirmRestore;
  final PreferencesApplier _applyPreferences;
  final DateTime Function() _clock;

  BackupTask? runningTask;
  bool isWaitingForConfirmation = false;
  ExportDataset dataset = ExportDataset.diary;
  ExportRange range = ExportRange.last30;

  bool get isBusy => runningTask != null;

  bool isWorkingOn(Set<BackupTask> tasks) => !isWaitingForConfirmation && tasks.contains(runningTask);

  static String summaryOf(BackupManifest manifest) => 'backup_restore_summary'.trParams({
        'date': AppFormatters.dateTime(manifest.createdAt.toLocal()),
        'entries': '${manifest.countOf('food_entries')}',
        'foods': '${manifest.countOf('food_templates')}',
        'images': '${manifest.imageCount}',
      });

  static Future<bool> confirmWithDialog(BackupManifest manifest) => ConfirmDialog.show(
        title: 'backup_restore_confirm_title'.tr,
        message: '${summaryOf(manifest)}\n\n${'backup_restore_warning'.tr}',
        confirmLabel: 'backup_restore_action'.tr,
        destructive: true,
      );

  static Future<void> applyThroughSettings(Map<String, String> preferences) async {
    if (!Get.isRegistered<SettingsController>()) return;
    final settings = Get.find<SettingsController>();
    final languageCode = preferences[SettingsService.languageKey];
    if (languageCode != null) await settings.changeLanguage(AppLanguage.fromCode(languageCode));
    final themeMode = ThemeMode.values.firstWhereOrNull((mode) => mode.name == preferences[SettingsService.themeModeKey]);
    if (themeMode != null) await settings.changeThemeMode(themeMode);
    final mainColor = SettingsService.decodeColor(preferences[SettingsService.mainColorKey]);
    if (mainColor != null) await settings.changeMainColor(mainColor);
  }

  void setDataset(ExportDataset value) {
    if (value == dataset) return;
    dataset = value;
    update([exportId]);
  }

  void setRange(ExportRange value) {
    if (value == range) return;
    range = value;
    update([exportId]);
  }

  Future<void> saveBackup() => _backup(BackupTask.saveBackup);

  Future<void> shareBackup() => _backup(BackupTask.shareBackup);

  Future<void> saveCsv() => _export(BackupTask.saveCsv);

  Future<void> shareCsv() => _export(BackupTask.shareCsv);

  Future<void> restore() async {
    if (!_begin(BackupTask.restore)) return;
    StagedBackup? staged;
    try {
      final picked = await _transfers.pickFile(await _backups.clearWorkDirectory());
      if (picked == null) return;
      staged = await _backups.stage(picked);
      isWaitingForConfirmation = true;
      update([actionsId]);
      final accepted = await _confirmRestore(staged.manifest);
      isWaitingForConfirmation = false;
      update([actionsId]);
      if (!accepted) return;
      final confirmed = staged;
      staged = null;
      await _backups.restore(confirmed);
      await _applyPreferences(confirmed.preferences);
      AppFeedback.success('backup_restored'.tr);
    } catch (error, stackTrace) {
      _fail('restore', error, stackTrace, 'backup_error_restore');
    } finally {
      isWaitingForConfirmation = false;
      if (staged != null) await _backups.discard(staged);
      _end();
    }
  }

  Future<void> _backup(BackupTask task) async {
    if (!_begin(task)) return;
    try {
      final (file, _) = await _backups.createBackup();
      final done = task == BackupTask.shareBackup
          ? await _transfers.share(file, mimeType: BackupService.mimeType, subject: 'backup_share_subject'.tr)
          : await _transfers.save(file, mimeType: BackupService.mimeType);
      if (done) AppFeedback.success('backup_created'.tr);
    } catch (error, stackTrace) {
      _fail(task.name, error, stackTrace, 'backup_error_create');
    } finally {
      _end();
    }
  }

  Future<void> _export(BackupTask task) async {
    if (!_begin(task)) return;
    try {
      final today = DayKey.today(now: _clock());
      final export = await _exports.export(dataset, fromDayKey: range.fromDayKey(today), toDayKey: today);
      if (export == null) {
        AppFeedback.success('export_empty'.tr);
        return;
      }
      final done = task == BackupTask.shareCsv
          ? await _transfers.share(export.file, mimeType: CsvExportService.mimeType, subject: dataset.labelKey.tr)
          : await _transfers.save(export.file, mimeType: CsvExportService.mimeType);
      if (done) AppFeedback.success('export_done'.trParams({'count': '${export.rowCount}'}));
    } catch (error, stackTrace) {
      _fail(task.name, error, stackTrace, 'export_error');
    } finally {
      _end();
    }
  }

  bool _begin(BackupTask task) {
    if (isBusy) return false;
    runningTask = task;
    update([actionsId, exportId]);
    return true;
  }

  void _end() {
    runningTask = null;
    update([actionsId, exportId]);
  }

  void _fail(String function, Object error, StackTrace stackTrace, String fallbackKey) {
    AppLogger.error(source: 'BackupController', function: function, error: error, stackTrace: stackTrace);
    AppFeedback.error((error is BackupException ? error.messageKey : fallbackKey).tr);
  }
}
