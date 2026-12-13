import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../data/local/data_change_notifier.dart';
import '../../../data/models/reminder.dart';
import '../../../data/models/streak_reminder.dart';
import '../../../data/repositories/reminder_repository.dart';
import '../constants/app_enums.dart';
import 'app_logger.dart';
import 'notification_scheduler.dart';

typedef ReminderOpener = void Function(ReminderKind kind);

class ReminderSyncResult {
  const ReminderSyncResult({
    this.scheduled = 0,
    this.skipped = 0,
    this.timeZone,
    this.timeZoneChanged = false,
    this.failed = false,
  });

  final int scheduled;
  final int skipped;
  final String? timeZone;
  final bool timeZoneChanged;
  final bool failed;
}

class ReminderService extends GetxService with WidgetsBindingObserver {
  ReminderService({
    required this._reminders,
    required this._scheduler,
    required this._notifier,
    required this._opener,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final ReminderRepository _reminders;
  final NotificationScheduler _scheduler;
  final DataChangeNotifier _notifier;
  final ReminderOpener _opener;
  final DateTime Function() _clock;

  Future<void>? _starting;
  bool _ready = false;
  Future<ReminderSyncResult>? _running;
  bool _syncAgain = false;
  StreamSubscription<DataChange>? _subscription;
  ReminderSyncResult? lastResult;
  final Map<int, String> _scheduled = {};
  String? _scheduledZone;

  bool get isReady => _ready;

  Future<void> start() => _starting ??= _start();

  Future<void> _start() async {
    try {
      await _scheduler.initialize(onTap: handleTap);
      _ready = true;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'ReminderService', function: 'start', error: error, stackTrace: stackTrace);
      return;
    }
    _subscription = _notifier.where({DataChange.reminders}).listen((_) => unawaited(sync()));
    WidgetsBinding.instance.addObserver(this);
    await sync();
    try {
      final payload = await _scheduler.launchPayload();
      if (payload != null) handleTap(payload);
    } catch (error, stackTrace) {
      AppLogger.error(source: 'ReminderService', function: 'launchPayload', error: error, stackTrace: stackTrace);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(checkTimeZone());
  }

  Future<bool> checkTimeZone() async {
    if (!_ready) return false;
    try {
      final zone = await _scheduler.currentTimeZone();
      if (zone == await _reminders.savedTimeZone()) return false;
      await sync();
      return true;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'ReminderService', function: 'checkTimeZone', error: error, stackTrace: stackTrace);
      return false;
    }
  }

  Future<ReminderSyncResult> sync() async {
    if (!_ready) return const ReminderSyncResult(failed: true);
    final running = _running;
    if (running != null) {
      _syncAgain = true;
      return running;
    }
    final future = _sync();
    _running = future;
    ReminderSyncResult result;
    try {
      result = await future;
    } finally {
      _running = null;
    }
    if (_syncAgain) {
      _syncAgain = false;
      return sync();
    }
    return result;
  }

  Future<ReminderSyncResult> _sync() async {
    try {
      final zone = await _scheduler.currentTimeZone();
      final saved = await _reminders.savedTimeZone();
      if (saved != zone) await _reminders.saveTimeZone(zone);
      final plan = ReminderSchedule.plan(await _reminders.enabled(), _clock());
      final wanted = {for (final notification in plan.notifications) notification.id};
      final pending = await _scheduler.pendingIds();
      for (final id in pending.difference(wanted).where((id) => !StreakReminderPlanner.isStreakId(id))) {
        await _scheduler.cancel(id);
        _scheduled.remove(id);
      }
      if (_scheduledZone != zone) {
        _scheduled.clear();
        _scheduledZone = zone;
      }
      final name = 'reminders_channel_name'.tr;
      final description = 'reminders_channel_description'.tr;
      final channels = <String, NotificationChannelText>{};
      var written = 0;
      for (final notification in plan.notifications) {
        final candidate = NotificationChannelText.forSound(name: name, description: description, sound: notification.sound);
        final channel = channels.putIfAbsent(candidate.channelId, () => candidate);
        final signature = signatureOf(notification, channel);
        if (pending.contains(notification.id) && _scheduled[notification.id] == signature) continue;
        _scheduled.remove(notification.id);
        await _scheduler.schedule(notification, channel);
        _scheduled[notification.id] = signature;
        written++;
      }
      rescheduled = written;
      await _scheduler.removeUnusedChannels(channels.keys.toSet());
      return lastResult = ReminderSyncResult(
        scheduled: plan.notifications.length,
        skipped: plan.skipped,
        timeZone: zone,
        timeZoneChanged: saved != null && saved != zone,
      );
    } catch (error, stackTrace) {
      AppLogger.error(source: 'ReminderService', function: 'sync', error: error, stackTrace: stackTrace);
      return lastResult = const ReminderSyncResult(failed: true);
    }
  }

  int rescheduled = 0;

  static String signatureOf(PlannedNotification notification, NotificationChannelText channel) {
    final at = notification.firstAt;
    final when = switch (notification.match) {
      NotificationMatch.none => at.toIso8601String(),
      NotificationMatch.time => '${at.hour}:${at.minute}',
      NotificationMatch.dayOfWeekAndTime => '${at.weekday} ${at.hour}:${at.minute}',
    };
    return [
      notification.match.name,
      when,
      notification.title,
      notification.body ?? '',
      notification.payload,
      channel.channelId,
      channel.name,
      channel.description,
    ].join('\u0000');
  }

  Future<bool> areEnabled() async {
    try {
      await start();
      return await _scheduler.areEnabled();
    } catch (error, stackTrace) {
      AppLogger.error(source: 'ReminderService', function: 'areEnabled', error: error, stackTrace: stackTrace);
      return false;
    }
  }

  Future<bool> requestPermission() async {
    try {
      await start();
      final granted = await _scheduler.requestPermission();
      if (granted) {
        _scheduled.clear();
        await sync();
      }
      return granted;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'ReminderService', function: 'requestPermission', error: error, stackTrace: stackTrace);
      return false;
    }
  }

  void handleTap(String? payload) {
    final kind = ReminderKind.values.asNameMap()[payload];
    if (kind == null) return;
    try {
      _opener(kind);
    } catch (error, stackTrace) {
      AppLogger.error(source: 'ReminderService', function: 'handleTap', error: error, stackTrace: stackTrace);
    }
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _subscription?.cancel();
    super.onClose();
  }
}
