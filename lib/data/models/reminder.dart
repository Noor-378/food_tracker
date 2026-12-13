import '../../app/core/constants/app_enums.dart';
import '../../app/core/utils/day_key.dart';

class Reminder {
  const Reminder({
    this.id,
    required this.title,
    this.body,
    required this.hour,
    required this.minute,
    required this.repeat,
    this.weekdays = const {},
    this.onceDayKey,
    required this.kind,
    this.enabled = true,
    this.sound,
  });

  static const int maxTitleLength = 100;
  static const int maxBodyLength = 200;
  static const List<int> allWeekdays = [
    DateTime.monday,
    DateTime.tuesday,
    DateTime.wednesday,
    DateTime.thursday,
    DateTime.friday,
    DateTime.saturday,
    DateTime.sunday,
  ];

  final int? id;
  final String title;
  final String? body;
  final int hour;
  final int minute;
  final ReminderRepeat repeat;
  final Set<int> weekdays;
  final int? onceDayKey;
  final ReminderKind kind;
  final bool enabled;
  final ReminderSound? sound;

  static int maskOf(Iterable<int> weekdays) =>
      weekdays.where(allWeekdays.contains).fold(0, (mask, day) => mask | (1 << (day - 1)));

  static Set<int> weekdaysOf(int mask) => {
        for (final day in allWeekdays)
          if (mask & (1 << (day - 1)) != 0) day,
      };

  int get weekdaysMask => repeat == ReminderRepeat.weekdays ? maskOf(weekdays) : 0;

  DateTime? get onceAt {
    final day = onceDayKey;
    if (day == null) return null;
    final date = DayKey.toDate(day);
    return DateTime(date.year, date.month, date.day, hour, minute);
  }

  bool isExpired(DateTime now) {
    if (repeat != ReminderRepeat.once) return false;
    final at = onceAt;
    return at == null || !at.isAfter(now);
  }

  String? validationError({DateTime? now}) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return 'reminder_error_title';
    if (trimmed.length > maxTitleLength) return 'reminder_error_title_length';
    if ((body?.trim().length ?? 0) > maxBodyLength) return 'reminder_error_body_length';
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return 'reminder_error_time';
    switch (repeat) {
      case ReminderRepeat.weekdays:
        if (maskOf(weekdays) == 0) return 'reminder_error_days';
      case ReminderRepeat.once:
        final day = onceDayKey;
        if (day == null || !DayKey.isValid(day)) return 'reminder_error_date';
        if (now != null && isExpired(now)) return 'reminder_error_past';
      case ReminderRepeat.daily:
        break;
    }
    return null;
  }

  Reminder copyWith({
    int? id,
    String? title,
    String? body,
    bool clearBody = false,
    int? hour,
    int? minute,
    ReminderRepeat? repeat,
    Set<int>? weekdays,
    int? onceDayKey,
    bool clearOnceDay = false,
    ReminderKind? kind,
    bool? enabled,
    ReminderSound? sound,
    bool clearSound = false,
  }) =>
      Reminder(
        id: id ?? this.id,
        title: title ?? this.title,
        body: clearBody ? null : body ?? this.body,
        hour: hour ?? this.hour,
        minute: minute ?? this.minute,
        repeat: repeat ?? this.repeat,
        weekdays: weekdays ?? this.weekdays,
        onceDayKey: clearOnceDay ? null : onceDayKey ?? this.onceDayKey,
        kind: kind ?? this.kind,
        enabled: enabled ?? this.enabled,
        sound: clearSound ? null : sound ?? this.sound,
      );

  @override
  bool operator ==(Object other) =>
      other is Reminder &&
      other.id == id &&
      other.title == title &&
      other.body == body &&
      other.hour == hour &&
      other.minute == minute &&
      other.repeat == repeat &&
      maskOf(other.weekdays) == maskOf(weekdays) &&
      other.onceDayKey == onceDayKey &&
      other.kind == kind &&
      other.enabled == enabled &&
      other.sound == sound;

  @override
  int get hashCode =>
      Object.hash(id, title, body, hour, minute, repeat, maskOf(weekdays), onceDayKey, kind, enabled, sound);
}

enum NotificationMatch { none, time, dayOfWeekAndTime }

class PlannedNotification {
  const PlannedNotification({
    required this.id,
    required this.reminderId,
    required this.title,
    required this.body,
    required this.firstAt,
    required this.match,
    required this.payload,
    this.sound,
  });

  final int id;
  final int reminderId;
  final String title;
  final String? body;
  final DateTime firstAt;
  final NotificationMatch match;
  final String payload;
  final ReminderSound? sound;

  @override
  bool operator ==(Object other) =>
      other is PlannedNotification &&
      other.id == id &&
      other.reminderId == reminderId &&
      other.title == title &&
      other.body == body &&
      other.firstAt == firstAt &&
      other.match == match &&
      other.payload == payload &&
      other.sound == sound;

  @override
  int get hashCode => Object.hash(id, reminderId, title, body, firstAt, match, payload, sound);
}

class ReminderPlan {
  const ReminderPlan({required this.notifications, required this.skipped});

  final List<PlannedNotification> notifications;
  final int skipped;
}

abstract final class ReminderSchedule {
  static const int slotsPerReminder = 8;
  static const int maxPending = 60;

  static int notificationId(int reminderId, int slot) => reminderId * slotsPerReminder + slot;

  static int reminderIdOf(int notificationId) => notificationId ~/ slotsPerReminder;

  static DateTime nextDaily(DateTime now, int hour, int minute) {
    final today = DateTime(now.year, now.month, now.day, hour, minute);
    return today.isAfter(now) ? today : DateTime(now.year, now.month, now.day + 1, hour, minute);
  }

  static DateTime nextWeekday(DateTime now, int weekday, int hour, int minute) {
    final offset = (weekday - now.weekday + 7) % 7;
    final candidate = DateTime(now.year, now.month, now.day + offset, hour, minute);
    return candidate.isAfter(now) ? candidate : DateTime(now.year, now.month, now.day + offset + 7, hour, minute);
  }

  static List<PlannedNotification> forReminder(Reminder reminder, DateTime now) {
    final reminderId = reminder.id;
    if (reminderId == null || !reminder.enabled || reminder.validationError() != null) return const [];
    final title = reminder.title.trim();
    final body = reminder.body?.trim();
    PlannedNotification planned(int slot, DateTime at, NotificationMatch match) => PlannedNotification(
          id: notificationId(reminderId, slot),
          reminderId: reminderId,
          title: title,
          body: body == null || body.isEmpty ? null : body,
          firstAt: at,
          match: match,
          payload: reminder.kind.name,
          sound: reminder.sound,
        );
    switch (reminder.repeat) {
      case ReminderRepeat.once:
        final at = reminder.onceAt;
        if (at == null || !at.isAfter(now)) return const [];
        return [planned(0, at, NotificationMatch.none)];
      case ReminderRepeat.daily:
        return [planned(0, nextDaily(now, reminder.hour, reminder.minute), NotificationMatch.time)];
      case ReminderRepeat.weekdays:
        return [
          for (final day in Reminder.allWeekdays)
            if (reminder.weekdays.contains(day))
              planned(day, nextWeekday(now, day, reminder.hour, reminder.minute), NotificationMatch.dayOfWeekAndTime),
        ];
    }
  }

  static ReminderPlan plan(Iterable<Reminder> reminders, DateTime now) {
    final all = [for (final reminder in reminders) ...forReminder(reminder, now)]
      ..sort((a, b) {
        final byTime = a.firstAt.compareTo(b.firstAt);
        return byTime != 0 ? byTime : a.id.compareTo(b.id);
      });
    if (all.length <= maxPending) return ReminderPlan(notifications: all, skipped: 0);
    return ReminderPlan(notifications: all.sublist(0, maxPending), skipped: all.length - maxPending);
  }

  static DateTime? nextOccurrence(Reminder reminder, DateTime now) {
    final planned = forReminder(reminder, now);
    if (planned.isEmpty) return null;
    return planned.map((item) => item.firstAt).reduce((a, b) => a.isBefore(b) ? a : b);
  }
}

class ReminderSound {
  const ReminderSound({required this.uri, required this.name});

  final String uri;
  final String name;

  @override
  bool operator ==(Object other) => other is ReminderSound && other.uri == uri && other.name == name;

  @override
  int get hashCode => Object.hash(uri, name);
}
