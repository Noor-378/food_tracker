import 'package:food_tracker/app/core/services/notification_scheduler.dart';
import 'package:food_tracker/data/models/reminder.dart';

class FakeNotificationScheduler implements NotificationScheduler {
  String timeZone = 'Asia/Riyadh';
  bool enabled = true;
  bool grantOnRequest = true;
  bool failInitialize = false;
  bool failSchedule = false;
  String? launchedWith;
  int initializeCalls = 0;
  int requestCalls = 0;
  final Map<int, PlannedNotification> pending = {};
  final List<int> cancelled = [];
  final List<Set<String>> keptChannels = [];
  final Map<int, NotificationChannelText> channelOf = {};
  final List<PlannedNotification> scheduled = [];
  NotificationChannelText? lastChannel;
  NotificationTapHandler? onTap;

  @override
  Future<void> initialize({required NotificationTapHandler onTap}) async {
    initializeCalls++;
    if (failInitialize) throw StateError('plugin unavailable');
    this.onTap = onTap;
  }

  @override
  Future<String> currentTimeZone() async => timeZone;

  @override
  Future<bool> areEnabled() async => enabled;

  @override
  Future<bool> requestPermission() async {
    requestCalls++;
    if (grantOnRequest) enabled = true;
    return enabled;
  }

  @override
  Future<void> schedule(PlannedNotification notification, NotificationChannelText channel) async {
    if (failSchedule) throw StateError('alarm manager error');
    lastChannel = channel;
    channelOf[notification.id] = channel;
    scheduled.add(notification);
    pending[notification.id] = notification;
  }

  @override
  Future<void> cancel(int id) async {
    cancelled.add(id);
    pending.remove(id);
  }

  @override
  Future<void> removeUnusedChannels(Set<String> activeChannelIds) async => keptChannels.add(activeChannelIds);

  @override
  Future<Set<int>> pendingIds() async => pending.keys.toSet();

  @override
  Future<String?> launchPayload() async => launchedWith;
}
