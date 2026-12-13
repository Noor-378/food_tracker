import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../data/local/data_change_notifier.dart';
import '../../../data/models/reminder.dart';
import '../../../data/models/statistics.dart';
import '../../../data/models/streak_reminder.dart';
import '../../../data/repositories/app_settings_repository.dart';
import '../../../data/repositories/statistics_repository.dart';
import '../utils/day_key.dart';
import 'app_logger.dart';
import 'notification_scheduler.dart';
import 'reminder_service.dart';

class StreakReminderService extends GetxService with WidgetsBindingObserver {
  StreakReminderService({
    required this._settings,
    required this._statistics,
    required this._scheduler,
    required this._reminders,
    required this._notifier,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final AppSettingsRepository _settings;
  final StatisticsRepository _statistics;
  final NotificationScheduler _scheduler;
  final ReminderService _reminders;
  final DataChangeNotifier _notifier;
  final DateTime Function() _clock;

  bool _started = false;
  Future<void>? _running;
  bool _syncAgain = false;
  StreamSubscription<DataChange>? _subscription;
  final Map<int, String> _scheduled = {};
  List<PlannedNotification> planned = const [];

  StreakReminderText get defaultText => StreakReminderText(
        title: 'streak_reminder_default_title'.tr,
        body: 'streak_reminder_default_body'.tr,
        startBody: 'streak_reminder_default_body_start'.tr,
      );

  Future<StreakReminderSettings> load() async =>
      StreakReminderSettings.fromJson(await _settings.getValue(StreakReminderSettings.storageKey));

  Future<void> save(StreakReminderSettings settings) async {
    final error = settings.validationError();
    if (error != null) throw ArgumentError(error);
    await _settings.setValue(StreakReminderSettings.storageKey, settings.toJson());
    if (_started) await sync();
  }

  Future<void> start() async {
    if (_started) return;
    await _reminders.start();
    if (!_reminders.isReady) return;
    _started = true;
    _subscription = _notifier.where({DataChange.entries, DataChange.settings}).listen((_) => unawaited(sync()));
    WidgetsBinding.instance.addObserver(this);
    await sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(sync());
  }

  Future<void> sync() {
    final running = _running;
    if (running != null) {
      _syncAgain = true;
      return running;
    }
    return _running = _sync().whenComplete(() {
      _running = null;
      if (_syncAgain) {
        _syncAgain = false;
        unawaited(sync());
      }
    });
  }

  Future<List<PlannedNotification>> preview(StreakReminderSettings settings) async {
    final now = _clock();
    final today = DayKey.today(now: now);
    final tracked = await _statistics.trackedDays(upTo: today);
    return StreakReminderPlanner.plan(
      settings: settings,
      defaults: defaultText,
      now: now,
      loggedToday: tracked.contains(today),
      streakToday: StreakCalculator.compute(tracked, today: today).current,
      streakTomorrow: StreakCalculator.compute(tracked, today: DayKey.addDays(today, 1)).current,
    );
  }

  Future<void> _sync() async {
    try {
      final wanted = await preview(await load());
      final ids = {for (final notification in wanted) notification.id};
      final pending = await _scheduler.pendingIds();
      for (final id in pending.where(StreakReminderPlanner.isStreakId)) {
        if (ids.contains(id)) continue;
        await _scheduler.cancel(id);
        _scheduled.remove(id);
      }
      final channel = NotificationChannelText(
        name: 'reminders_channel_name'.tr,
        description: 'reminders_channel_description'.tr,
      );
      for (final notification in wanted) {
        final signature = ReminderService.signatureOf(notification, channel);
        if (pending.contains(notification.id) && _scheduled[notification.id] == signature) continue;
        await _scheduler.schedule(notification, channel);
        _scheduled[notification.id] = signature;
      }
      planned = wanted;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'StreakReminderService', function: 'sync', error: error, stackTrace: stackTrace);
    }
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _subscription?.cancel();
    super.onClose();
  }
}
