import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/data/models/reminder.dart';

Reminder reminder({
  int? id = 1,
  String title = 'Drink water',
  String? body,
  int hour = 9,
  int minute = 30,
  ReminderRepeat repeat = ReminderRepeat.daily,
  Set<int> weekdays = const {},
  int? onceDayKey,
  ReminderKind kind = ReminderKind.water,
  bool enabled = true,
}) =>
    Reminder(
      id: id,
      title: title,
      body: body,
      hour: hour,
      minute: minute,
      repeat: repeat,
      weekdays: weekdays,
      onceDayKey: onceDayKey,
      kind: kind,
      enabled: enabled,
    );

void main() {
  final now = DateTime(2026, 12, 11, 13, 30);

  group('Reminder', () {
    test('weekday masks round trip and ignore invalid days', () {
      final mask = Reminder.maskOf({DateTime.monday, DateTime.friday, DateTime.sunday, 0, 9});
      expect(mask, 1 | 16 | 64);
      expect(Reminder.weekdaysOf(mask), {DateTime.monday, DateTime.friday, DateTime.sunday});
      expect(Reminder.weekdaysOf(0), isEmpty);
      expect(reminder(repeat: ReminderRepeat.daily, weekdays: {1}).weekdaysMask, 0);
      expect(reminder(repeat: ReminderRepeat.weekdays, weekdays: {1, 2}).weekdaysMask, 3);
    });

    test('validation explains what is wrong', () {
      expect(reminder().validationError(), isNull);
      expect(reminder(title: '   ').validationError(), 'reminder_error_title');
      expect(reminder(title: 'x' * 101).validationError(), 'reminder_error_title_length');
      expect(reminder(body: 'x' * 201).validationError(), 'reminder_error_body_length');
      expect(reminder(hour: 24).validationError(), 'reminder_error_time');
      expect(reminder(minute: -1).validationError(), 'reminder_error_time');
      expect(reminder(repeat: ReminderRepeat.weekdays).validationError(), 'reminder_error_days');
      expect(reminder(repeat: ReminderRepeat.once).validationError(), 'reminder_error_date');
      expect(reminder(repeat: ReminderRepeat.once, onceDayKey: 20261340).validationError(), 'reminder_error_date');
      expect(reminder(repeat: ReminderRepeat.once, onceDayKey: 20261211, hour: 13, minute: 30).validationError(now: now),
          'reminder_error_past');
      expect(reminder(repeat: ReminderRepeat.once, onceDayKey: 20261211, hour: 13, minute: 31).validationError(now: now),
          isNull);
    });

    test('only one-time reminders expire', () {
      expect(reminder(repeat: ReminderRepeat.once, onceDayKey: 20261210).isExpired(now), isTrue);
      expect(reminder(repeat: ReminderRepeat.once, onceDayKey: 20261212).isExpired(now), isFalse);
      expect(reminder(repeat: ReminderRepeat.once).isExpired(now), isTrue);
      expect(reminder(hour: 0).isExpired(now), isFalse);
      expect(reminder(repeat: ReminderRepeat.once, onceDayKey: 20261212, hour: 7, minute: 5).onceAt, DateTime(2026, 12, 12, 7, 5));
    });

    test('copyWith and equality', () {
      final original = reminder(body: 'note', repeat: ReminderRepeat.once, onceDayKey: 20261212);
      expect(original.copyWith(), original);
      expect(original.copyWith().hashCode, original.hashCode);
      expect(original.copyWith(clearBody: true).body, isNull);
      expect(original.copyWith(clearOnceDay: true).onceDayKey, isNull);
      expect(original.copyWith(enabled: false), isNot(original));
      expect(reminder(weekdays: {1, 2}), reminder(weekdays: {2, 1}));
    });
  });

  group('ReminderSchedule', () {
    test('notification ids are stable and map back to the reminder', () {
      expect(ReminderSchedule.notificationId(3, 0), 24);
      expect(ReminderSchedule.notificationId(3, 7), 31);
      expect(ReminderSchedule.reminderIdOf(31), 3);
      expect(ReminderSchedule.reminderIdOf(32), 4);
    });

    test('next daily time is later today or tomorrow, across month and year ends', () {
      expect(ReminderSchedule.nextDaily(now, 14, 0), DateTime(2026, 12, 11, 14));
      expect(ReminderSchedule.nextDaily(now, 13, 30), DateTime(2026, 12, 12, 13, 30));
      expect(ReminderSchedule.nextDaily(DateTime(2026, 12, 31, 23), 8, 0), DateTime(2027, 1, 1, 8));
      expect(ReminderSchedule.nextDaily(DateTime(2027, 2, 28, 9), 8, 0), DateTime(2027, 3, 1, 8));
    });

    test('next weekday time skips to next week when today has passed', () {
      expect(ReminderSchedule.nextWeekday(now, DateTime.friday, 14, 0), DateTime(2026, 12, 11, 14));
      expect(ReminderSchedule.nextWeekday(now, DateTime.friday, 9, 0), DateTime(2026, 12, 18, 9));
      expect(ReminderSchedule.nextWeekday(now, DateTime.saturday, 9, 0), DateTime(2026, 12, 12, 9));
      expect(ReminderSchedule.nextWeekday(now, DateTime.thursday, 9, 0), DateTime(2026, 12, 17, 9));
    });

    test('the wall clock time is kept across a daylight saving change', () {
      final beforeChange = DateTime(2026, 3, 28, 22);
      final next = ReminderSchedule.nextDaily(beforeChange, 9, 0);
      expect(next.hour, 9);
      expect(next.day, 29);
    });

    test('plans each kind of reminder with the right repetition', () {
      final daily = ReminderSchedule.forReminder(reminder(body: ' Stay hydrated '), now);
      expect(daily.single.id, 8);
      expect(daily.single.match, NotificationMatch.time);
      expect(daily.single.firstAt, DateTime(2026, 12, 12, 9, 30));
      expect(daily.single.body, 'Stay hydrated');
      expect(daily.single.payload, 'water');

      final days = ReminderSchedule.forReminder(
        reminder(id: 2, repeat: ReminderRepeat.weekdays, weekdays: {DateTime.sunday, DateTime.monday}, hour: 20, minute: 0),
        now,
      );
      expect(days.map((item) => item.id), [17, 23]);
      expect(days.map((item) => item.firstAt), [DateTime(2026, 12, 14, 20), DateTime(2026, 12, 13, 20)]);
      expect(days.every((item) => item.match == NotificationMatch.dayOfWeekAndTime), isTrue);

      final once = ReminderSchedule.forReminder(
        reminder(id: 3, repeat: ReminderRepeat.once, onceDayKey: 20261225, hour: 8, minute: 0, body: '  '),
        now,
      );
      expect(once.single.id, 24);
      expect(once.single.match, NotificationMatch.none);
      expect(once.single.firstAt, DateTime(2026, 12, 25, 8));
      expect(once.single.body, isNull);
    });

    test('disabled, unsaved, invalid and past reminders are not planned', () {
      expect(ReminderSchedule.forReminder(reminder(enabled: false), now), isEmpty);
      expect(ReminderSchedule.forReminder(reminder(id: null), now), isEmpty);
      expect(ReminderSchedule.forReminder(reminder(title: ''), now), isEmpty);
      expect(ReminderSchedule.forReminder(reminder(repeat: ReminderRepeat.once, onceDayKey: 20261211, hour: 13), now), isEmpty);
      expect(ReminderSchedule.nextOccurrence(reminder(enabled: false), now), isNull);
    });

    test('next occurrence is the soonest planned time', () {
      final next = ReminderSchedule.nextOccurrence(
        reminder(repeat: ReminderRepeat.weekdays, weekdays: Reminder.allWeekdays.toSet(), hour: 13, minute: 0),
        now,
      );
      expect(next, DateTime(2026, 12, 12, 13));
    });

    test('keeps the soonest notifications under the phone limit', () {
      final all = [
        for (var id = 1; id <= 9; id++)
          reminder(id: id, repeat: ReminderRepeat.weekdays, weekdays: Reminder.allWeekdays.toSet(), hour: id, minute: 0),
      ];
      final plan = ReminderSchedule.plan(all, now);
      expect(plan.notifications, hasLength(ReminderSchedule.maxPending));
      expect(plan.skipped, 63 - ReminderSchedule.maxPending);
      final times = plan.notifications.map((item) => item.firstAt).toList();
      expect(times, [...times]..sort());
      final small = ReminderSchedule.plan([reminder()], now);
      expect(small.skipped, 0);
      expect(small.notifications, hasLength(1));
    });
  });
}
