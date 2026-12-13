import 'dart:async';

import 'package:get/get.dart';

import '../../app/core/constants/app_enums.dart';
import '../../app/core/services/app_logger.dart';
import '../../app/core/services/reminder_service.dart';
import '../../app/core/services/reminder_sound_gateway.dart';
import '../../app/core/utils/app_formatters.dart';
import '../../app/core/utils/day_key.dart';
import '../../app/core/widgets/app_feedback.dart';
import '../../app/routes/app_routes.dart';
import '../../data/local/data_change_notifier.dart';
import '../../data/models/reminder.dart';
import '../../data/repositories/reminder_repository.dart';

class RemindersController extends GetxController {
  RemindersController({
    required this._reminders,
    required this._service,
    required this._sounds,
    required this._notifier,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const String listId = 'list';
  static const String permissionId = 'permission';
  static const List<int> weekdayOrder = [
    DateTime.saturday,
    DateTime.sunday,
    DateTime.monday,
    DateTime.tuesday,
    DateTime.wednesday,
    DateTime.thursday,
    DateTime.friday,
  ];

  final ReminderRepository _reminders;
  final ReminderService _service;
  final ReminderSoundGateway _sounds;
  final DataChangeNotifier _notifier;
  final DateTime Function() _clock;

  bool isLoading = true;
  String? errorKey;
  List<Reminder> items = const [];
  bool? permissionGranted;
  int skipped = 0;
  bool _soundsCleaned = false;
  StreamSubscription<DataChange>? _subscription;
  int _generation = 0;

  DateTime get now => _clock();

  @override
  void onInit() {
    super.onInit();
    _subscription = _notifier.where({DataChange.reminders}).listen((_) => unawaited(load(showLoading: false)));
    unawaited(load());
    unawaited(checkPermission());
  }

  Future<void> load({bool showLoading = true}) async {
    final generation = ++_generation;
    if (showLoading) {
      isLoading = true;
      update([listId]);
    }
    try {
      final loaded = await _reminders.all();
      if (generation != _generation) return;
      items = loaded;
      errorKey = null;
      unawaited(_cleanUnusedSounds(loaded));
    } catch (error, stackTrace) {
      AppLogger.error(source: 'RemindersController', function: 'load', error: error, stackTrace: stackTrace);
      if (generation == _generation) errorKey = 'error_database';
    } finally {
      if (generation == _generation) {
        isLoading = false;
        update([listId]);
      }
    }
  }

  Future<void> checkPermission() async {
    await _service.start();
    permissionGranted = await _service.areEnabled();
    skipped = _service.lastResult?.skipped ?? 0;
    update([permissionId]);
  }

  Future<void> requestPermission() async {
    final granted = await _service.requestPermission();
    permissionGranted = granted;
    skipped = _service.lastResult?.skipped ?? 0;
    update([permissionId]);
    if (!granted) AppFeedback.error('reminders_permission_denied'.tr);
  }

  Future<void> _cleanUnusedSounds(List<Reminder> reminders) async {
    if (_soundsCleaned) return;
    _soundsCleaned = true;
    try {
      await _sounds.cleanup({
        for (final reminder in reminders)
          if (reminder.sound != null) reminder.sound!.uri,
      });
    } catch (error, stackTrace) {
      AppLogger.error(source: 'RemindersController', function: 'cleanUnusedSounds', error: error, stackTrace: stackTrace);
    }
  }

  void _replace(Reminder reminder) {
    items = [for (final item in items) item.id == reminder.id ? reminder : item];
    _generation++;
    update([listId]);
  }

  Future<void> toggle(Reminder reminder, bool enabled) async {
    final id = reminder.id;
    if (id == null || reminder.enabled == enabled) return;
    if (enabled && reminder.isExpired(now)) {
      AppFeedback.error('reminder_error_past'.tr);
      return;
    }
    _replace(reminder.copyWith(enabled: enabled));
    try {
      await _reminders.setEnabled(id, enabled);
    } catch (error, stackTrace) {
      AppLogger.error(source: 'RemindersController', function: 'toggle', error: error, stackTrace: stackTrace);
      _replace(reminder);
      AppFeedback.error('error_database'.tr);
    }
  }

  Future<void> delete(Reminder reminder) async {
    final id = reminder.id;
    if (id == null) return;
    try {
      final removed = await _reminders.delete(id);
      if (removed == null) return;
      AppFeedback.withAction(
        message: 'reminder_deleted'.tr,
        actionLabel: 'action_undo'.tr,
        onAction: () => unawaited(_restore(removed)),
      );
    } catch (error, stackTrace) {
      AppLogger.error(source: 'RemindersController', function: 'delete', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
    }
  }

  Future<void> _restore(Reminder reminder) async {
    try {
      await _reminders.restore(reminder);
    } catch (error, stackTrace) {
      AppLogger.error(source: 'RemindersController', function: 'restore', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
    }
  }

  void openForm([int? id]) => Get.toNamed(AppRoutes.reminderForm, arguments: id);

  static String timeText(int hour, int minute) => AppFormatters.time(DateTime(2024, 1, 1, hour, minute));

  static String weekdayName(int weekday) => AppFormatters.weekdayShort(DateTime(2024, 1, weekday));

  static String scheduleText(Reminder reminder) {
    final time = timeText(reminder.hour, reminder.minute);
    return switch (reminder.repeat) {
      ReminderRepeat.daily => 'reminder_schedule_daily'.trParams({'time': time}),
      ReminderRepeat.weekdays => 'reminder_schedule_days'.trParams({
          'days': reminder.weekdays.length == 7
              ? 'reminder_every_day'.tr
              : [for (final day in weekdayOrder) if (reminder.weekdays.contains(day)) weekdayName(day)].join('list_separator'.tr),
          'time': time,
        }),
      ReminderRepeat.once => 'reminder_schedule_once'.trParams({
          'date': reminder.onceDayKey == null ? 'value_missing'.tr : AppFormatters.dayKey(reminder.onceDayKey!),
          'time': time,
        }),
    };
  }

  String statusText(Reminder reminder) {
    if (reminder.isExpired(now)) return 'reminder_expired'.tr;
    if (!reminder.enabled) return 'reminder_off'.tr;
    final next = ReminderSchedule.nextOccurrence(reminder, now);
    if (next == null) return 'reminder_off'.tr;
    final today = DayKey.today(now: now);
    final day = DayKey.fromDate(next);
    final dayText = day == today
        ? 'diary_today'.tr
        : day == DayKey.addDays(today, 1)
            ? 'reminder_tomorrow'.tr
            : AppFormatters.date(next);
    return 'reminder_next'.trParams({'when': '$dayText ${AppFormatters.time(next)}'});
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}
