import 'dart:convert';

import '../../app/core/constants/app_enums.dart';
import 'reminder.dart';

class StreakReminderSettings {
  const StreakReminderSettings({
    this.enabled = true,
    this.hour = defaultHour,
    this.minute = defaultMinute,
    this.title = '',
    this.body = '',
  });

  static const String storageKey = 'streak_reminder';
  static const int defaultHour = 20;
  static const int defaultMinute = 0;
  static const int maxTitleLength = 60;
  static const int maxBodyLength = 160;
  static const String streakToken = '{streak}';

  final bool enabled;
  final int hour;
  final int minute;
  final String title;
  final String body;

  bool get hasCustomTitle => title.trim().isNotEmpty;

  bool get hasCustomBody => body.trim().isNotEmpty;

  String? validationError() {
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return 'reminder_error_time';
    if (title.trim().length > maxTitleLength) return 'reminder_error_title_length';
    if (body.trim().length > maxBodyLength) return 'reminder_error_body_length';
    return null;
  }

  StreakReminderSettings copyWith({bool? enabled, int? hour, int? minute, String? title, String? body}) =>
      StreakReminderSettings(
        enabled: enabled ?? this.enabled,
        hour: hour ?? this.hour,
        minute: minute ?? this.minute,
        title: title ?? this.title,
        body: body ?? this.body,
      );

  String toJson() => jsonEncode({
        'enabled': enabled,
        'hour': hour,
        'minute': minute,
        'title': title.trim(),
        'body': body.trim(),
      });

  static StreakReminderSettings fromJson(String? source) {
    if (source == null || source.isEmpty) return const StreakReminderSettings();
    try {
      final map = jsonDecode(source);
      if (map is! Map) return const StreakReminderSettings();
      final settings = StreakReminderSettings(
        enabled: map['enabled'] is bool ? map['enabled'] as bool : true,
        hour: map['hour'] is int ? map['hour'] as int : defaultHour,
        minute: map['minute'] is int ? map['minute'] as int : defaultMinute,
        title: map['title'] is String ? map['title'] as String : '',
        body: map['body'] is String ? map['body'] as String : '',
      );
      return settings.validationError() == null ? settings : const StreakReminderSettings();
    } on FormatException {
      return const StreakReminderSettings();
    }
  }

  @override
  bool operator ==(Object other) =>
      other is StreakReminderSettings &&
      other.enabled == enabled &&
      other.hour == hour &&
      other.minute == minute &&
      other.title == title &&
      other.body == body;

  @override
  int get hashCode => Object.hash(enabled, hour, minute, title, body);
}

class StreakReminderText {
  const StreakReminderText({required this.title, required this.body, required this.startBody});

  final String title;
  final String body;
  final String startBody;
}

abstract final class StreakReminderPlanner {
  static const int firstId = 2000000000;
  static const int slots = 2;

  static bool isStreakId(int id) => id >= firstId && id < firstId + slots;

  static String fill(String template, int streak) => template.replaceAll(StreakReminderSettings.streakToken, '$streak');

  static PlannedNotification notificationFor({
    required StreakReminderSettings settings,
    required StreakReminderText defaults,
    required DateTime at,
    required int slot,
    required int streak,
  }) {
    final title = settings.hasCustomTitle ? settings.title.trim() : defaults.title;
    final body = settings.hasCustomBody
        ? settings.body.trim()
        : streak > 0
            ? defaults.body
            : defaults.startBody;
    return PlannedNotification(
      id: firstId + slot,
      reminderId: firstId,
      title: fill(title, streak),
      body: fill(body, streak),
      firstAt: at,
      match: NotificationMatch.none,
      payload: ReminderKind.meal.name,
    );
  }

  static List<PlannedNotification> plan({
    required StreakReminderSettings settings,
    required StreakReminderText defaults,
    required DateTime now,
    required bool loggedToday,
    required int streakToday,
    required int streakTomorrow,
  }) {
    if (!settings.enabled || settings.validationError() != null) return const [];
    final today = DateTime(now.year, now.month, now.day, settings.hour, settings.minute);
    final tomorrow = DateTime(now.year, now.month, now.day + 1, settings.hour, settings.minute);
    return [
      if (!loggedToday && today.isAfter(now))
        notificationFor(settings: settings, defaults: defaults, at: today, slot: 0, streak: streakToday),
      notificationFor(settings: settings, defaults: defaults, at: tomorrow, slot: 1, streak: streakTomorrow),
    ];
  }
}
