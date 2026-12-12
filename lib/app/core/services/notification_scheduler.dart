import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../../data/models/reminder.dart';

class NotificationChannelText {
  const NotificationChannelText({required this.name, required this.description});

  final String name;
  final String description;
}

typedef NotificationTapHandler = void Function(String? payload);

abstract class NotificationScheduler {
  Future<void> initialize({required NotificationTapHandler onTap});

  Future<String> currentTimeZone();

  Future<bool> areEnabled();

  Future<bool> requestPermission();

  Future<void> schedule(PlannedNotification notification, NotificationChannelText channel);

  Future<void> cancel(int id);

  Future<Set<int>> pendingIds();

  Future<String?> launchPayload();
}

class LocalNotificationScheduler implements NotificationScheduler {
  LocalNotificationScheduler({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const String channelId = 'reminders';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;
  String? _zoneName;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  IOSFlutterLocalNotificationsPlugin? get _ios =>
      _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();

  @override
  Future<void> initialize({required NotificationTapHandler onTap}) async {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) => onTap(response.payload),
    );
    _initialized = true;
  }

  @override
  Future<String> currentTimeZone() async {
    final info = await FlutterTimezone.getLocalTimezone();
    final name = info.identifier;
    if (name != _zoneName) {
      try {
        tz.setLocalLocation(tz.getLocation(name));
      } on tz.LocationNotFoundException {
        tz.setLocalLocation(tz.UTC);
      }
      _zoneName = name;
    }
    return name;
  }

  @override
  Future<bool> areEnabled() async {
    if (Platform.isAndroid) return await _android?.areNotificationsEnabled() ?? false;
    if (Platform.isIOS) return (await _ios?.checkPermissions())?.isEnabled ?? false;
    return false;
  }

  @override
  Future<bool> requestPermission() async {
    if (Platform.isAndroid) return await _android?.requestNotificationsPermission() ?? false;
    if (Platform.isIOS) return await _ios?.requestPermissions(alert: true, sound: true) ?? false;
    return false;
  }

  @override
  Future<void> schedule(PlannedNotification notification, NotificationChannelText channel) {
    final at = notification.firstAt;
    return _plugin.zonedSchedule(
      id: notification.id,
      scheduledDate: tz.TZDateTime(tz.local, at.year, at.month, at.day, at.hour, at.minute),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channel.name,
          channelDescription: channel.description,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      title: notification.title,
      body: notification.body,
      payload: notification.payload,
      matchDateTimeComponents: switch (notification.match) {
        NotificationMatch.none => null,
        NotificationMatch.time => DateTimeComponents.time,
        NotificationMatch.dayOfWeekAndTime => DateTimeComponents.dayOfWeekAndTime,
      },
    );
  }

  @override
  Future<void> cancel(int id) => _plugin.cancel(id: id);

  @override
  Future<Set<int>> pendingIds() async =>
      (await _plugin.pendingNotificationRequests()).map((request) => request.id).toSet();

  @override
  Future<String?> launchPayload() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) return null;
    return details.notificationResponse?.payload;
  }
}
