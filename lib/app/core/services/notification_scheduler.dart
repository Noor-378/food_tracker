import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../../data/models/reminder.dart';

class NotificationChannelText {
  const NotificationChannelText({required this.name, required this.description, this.soundUri});

  static const String defaultChannelId = 'reminders';
  static const String soundChannelPrefix = 'reminders_sound_';

  final String name;
  final String description;
  final String? soundUri;

  String get channelId {
    final sound = soundUri;
    if (sound == null || sound.isEmpty) return defaultChannelId;
    return '$soundChannelPrefix${sha1.convert(utf8.encode(sound)).toString().substring(0, 12)}';
  }

  static bool isReminderChannel(String id) => id == defaultChannelId || id.startsWith(soundChannelPrefix);

  factory NotificationChannelText.forSound({required String name, required String description, ReminderSound? sound}) {
    final label = sound?.name.trim() ?? '';
    return NotificationChannelText(
      name: sound == null || label.isEmpty ? name : '$name · $label',
      description: description,
      soundUri: sound?.uri,
    );
  }
}

typedef NotificationTapHandler = void Function(String? payload);

abstract class NotificationScheduler {
  Future<void> initialize({required NotificationTapHandler onTap});

  Future<String> currentTimeZone();

  Future<bool> areEnabled();

  Future<bool> requestPermission();

  Future<void> schedule(PlannedNotification notification, NotificationChannelText channel);

  Future<void> cancel(int id);

  Future<void> removeUnusedChannels(Set<String> activeChannelIds);

  Future<Set<int>> pendingIds();

  Future<String?> launchPayload();
}

class LocalNotificationScheduler implements NotificationScheduler {
  LocalNotificationScheduler({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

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
          channel.channelId,
          channel.name,
          channelDescription: channel.description,
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
          sound: channel.soundUri == null ? null : UriAndroidNotificationSound(channel.soundUri!),
        ),
        iOS: DarwinNotificationDetails(sound: channel.soundUri),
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
  Future<void> removeUnusedChannels(Set<String> activeChannelIds) async {
    final android = _android;
    if (!Platform.isAndroid || android == null) return;
    final channels = await android.getNotificationChannels() ?? const <AndroidNotificationChannel>[];
    for (final channel in channels) {
      if (channel.id.startsWith(NotificationChannelText.soundChannelPrefix) && !activeChannelIds.contains(channel.id)) {
        await android.deleteNotificationChannel(channelId: channel.id);
      }
    }
  }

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
