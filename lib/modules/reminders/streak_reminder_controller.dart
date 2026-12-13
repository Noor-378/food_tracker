import 'dart:async';

import 'package:get/get.dart';

import '../../app/core/services/app_logger.dart';
import '../../app/core/services/reminder_service.dart';
import '../../app/core/services/streak_reminder_service.dart';
import '../../app/core/utils/app_formatters.dart';
import '../../app/core/utils/day_key.dart';
import '../../app/core/widgets/app_feedback.dart';
import '../../data/local/data_change_notifier.dart';
import '../../data/models/streak_reminder.dart';

class StreakReminderController extends GetxController {
  StreakReminderController({
    required this._service,
    required this._reminders,
    required this._notifier,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const String cardId = 'streak_reminder';

  final StreakReminderService _service;
  final ReminderService _reminders;
  final DataChangeNotifier _notifier;
  final DateTime Function() _clock;

  bool isLoading = true;
  StreakReminderSettings settings = const StreakReminderSettings();
  DateTime? next;
  StreamSubscription<DataChange>? _subscription;

  @override
  void onInit() {
    super.onInit();
    _subscription = _notifier.where({DataChange.entries, DataChange.settings}).listen((_) => unawaited(load()));
    unawaited(load());
  }

  Future<void> load() async {
    try {
      settings = await _service.load();
      final planned = await _service.preview(settings);
      next = planned.isEmpty ? null : planned.first.firstAt;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'StreakReminderController', function: 'load', error: error, stackTrace: stackTrace);
    } finally {
      isLoading = false;
      update([cardId]);
    }
  }

  Future<bool> _save(StreakReminderSettings updated, {String? successKey}) async {
    final error = updated.validationError();
    if (error != null) {
      AppFeedback.error(error.tr);
      return false;
    }
    final previous = settings;
    settings = updated;
    update([cardId]);
    try {
      await _service.save(updated);
      await load();
      if (successKey != null) AppFeedback.success(successKey.tr);
      return true;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'StreakReminderController', function: 'save', error: error, stackTrace: stackTrace);
      settings = previous;
      update([cardId]);
      AppFeedback.error('error_database'.tr);
      return false;
    }
  }

  Future<void> setEnabled(bool enabled) async {
    if (enabled == settings.enabled) return;
    if (enabled && !await _reminders.areEnabled()) {
      final granted = await _reminders.requestPermission();
      if (!granted) AppFeedback.error('reminders_permission_denied'.tr);
    }
    await _save(settings.copyWith(enabled: enabled));
  }

  Future<void> setTime(int hour, int minute) => _save(settings.copyWith(hour: hour, minute: minute));

  Future<bool> saveText({required String title, required String body}) =>
      _save(settings.copyWith(title: title.trim(), body: body.trim()), successKey: 'streak_reminder_saved');

  Future<bool> resetText() => _save(settings.copyWith(title: '', body: ''), successKey: 'streak_reminder_saved');

  String get timeText => AppFormatters.time(DateTime(2024, 1, 1, settings.hour, settings.minute));

  String get statusText {
    final at = next;
    if (!settings.enabled || at == null) return 'reminder_off'.tr;
    final today = DayKey.today(now: _clock());
    final day = DayKey.fromDate(at);
    final dayText = day == today ? 'diary_today'.tr : 'reminder_tomorrow'.tr;
    return 'reminder_next'.trParams({'when': '$dayText ${AppFormatters.time(at)}'});
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}