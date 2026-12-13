import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/core/services/app_logger.dart';
import 'package:food_tracker/app/core/services/notification_scheduler.dart';
import 'package:food_tracker/app/core/services/reminder_service.dart';
import 'package:food_tracker/app/core/services/streak_reminder_service.dart';
import 'package:food_tracker/app/localization/app_translations.dart';
import 'package:food_tracker/data/models/reminder.dart';
import 'package:food_tracker/data/models/streak_reminder.dart';
import 'package:get/get.dart';

import '../helpers/fake_notification_scheduler.dart';
import '../helpers/test_app.dart';
import '../helpers/test_environment.dart';

class _FailingScheduler extends FakeNotificationScheduler {
  bool failPending = false;

  @override
  Future<Set<int>> pendingIds() async {
    if (failPending) throw StateError('alarm manager error');
    return super.pendingIds();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('StreakReminderSettings', () {
    test('defaults are on at 20:00 with the built-in text', () {
      const settings = StreakReminderSettings();
      expect(settings.enabled, isTrue);
      expect(settings.hour, 20);
      expect(settings.minute, 0);
      expect(settings.hasCustomTitle, isFalse);
      expect(settings.hasCustomBody, isFalse);
      expect(settings.validationError(), isNull);
    });

    test('settings round trip through JSON and bad data falls back to defaults', () {
      const custom = StreakReminderSettings(enabled: false, hour: 21, minute: 30, title: 'Hey', body: 'Log {streak}');
      expect(StreakReminderSettings.fromJson(custom.toJson()), custom);
      expect(StreakReminderSettings.fromJson(null), const StreakReminderSettings());
      expect(StreakReminderSettings.fromJson('not json'), const StreakReminderSettings());
      expect(StreakReminderSettings.fromJson('{"hour": 30}'), const StreakReminderSettings());
      expect(StreakReminderSettings.fromJson('[1]'), const StreakReminderSettings());
    });

    test('validation rejects bad times and long text', () {
      expect(const StreakReminderSettings(hour: 24).validationError(), 'reminder_error_time');
      expect(const StreakReminderSettings(minute: -1).validationError(), 'reminder_error_time');
      expect(StreakReminderSettings(title: 'a' * 61).validationError(), 'reminder_error_title_length');
      expect(StreakReminderSettings(body: 'a' * 161).validationError(), 'reminder_error_body_length');
    });
  });

  group('StreakReminderPlanner', () {
    const text = StreakReminderText(title: 'Title', body: 'Keep your {streak}-day streak', startBody: 'Start a streak');
    final morning = DateTime(2026, 12, 11, 9);

    List<PlannedNotification> plan({
      StreakReminderSettings settings = const StreakReminderSettings(),
      DateTime? now,
      bool loggedToday = false,
      int streakToday = 4,
      int streakTomorrow = 5,
    }) =>
        StreakReminderPlanner.plan(
          settings: settings,
          defaults: text,
          now: now ?? morning,
          loggedToday: loggedToday,
          streakToday: streakToday,
          streakTomorrow: streakTomorrow,
        );

    test('nothing logged yet schedules today and tomorrow at the set time', () {
      final planned = plan();
      expect(planned.map((item) => item.firstAt), [DateTime(2026, 12, 11, 20), DateTime(2026, 12, 12, 20)]);
      expect(planned.map((item) => item.id), [StreakReminderPlanner.firstId, StreakReminderPlanner.firstId + 1]);
      expect(planned.first.body, 'Keep your 4-day streak');
      expect(planned.last.body, 'Keep your 5-day streak');
      expect(planned.first.title, 'Title');
      expect(planned.first.match, NotificationMatch.none);
      expect(planned.first.payload, ReminderKind.meal.name);
    });

    test('a logged day or a passed time only keeps tomorrow', () {
      expect(plan(loggedToday: true).single.firstAt, DateTime(2026, 12, 12, 20));
      expect(plan(now: DateTime(2026, 12, 11, 20, 30)).single.firstAt, DateTime(2026, 12, 12, 20));
    });

    test('turned off schedules nothing', () {
      expect(plan(settings: const StreakReminderSettings(enabled: false)), isEmpty);
    });

    test('without a streak the start text is used', () {
      final planned = plan(streakToday: 0, streakTomorrow: 0);
      expect(planned.map((item) => item.body), ['Start a streak', 'Start a streak']);
    });

    test('custom time, title and description are used with the streak filled in', () {
      final planned = plan(
        settings: const StreakReminderSettings(hour: 18, minute: 45, title: '{streak} days!', body: 'Open the app'),
        streakToday: 0,
      );
      expect(planned.first.firstAt, DateTime(2026, 12, 11, 18, 45));
      expect(planned.first.title, '0 days!');
      expect(planned.first.body, 'Open the app');
      expect(planned.last.title, '5 days!');
    });

    test('streak ids never clash with reminder ids', () {
      expect(StreakReminderPlanner.isStreakId(StreakReminderPlanner.firstId), isTrue);
      expect(StreakReminderPlanner.isStreakId(StreakReminderPlanner.firstId + 2), isFalse);
      expect(StreakReminderPlanner.isStreakId(ReminderSchedule.notificationId(1000, 7)), isFalse);
    });
  });

  group('StreakReminderService', () {
    late TestEnvironment environment;
    late FakeNotificationScheduler scheduler;
    late List<String> logs;
    late LogSink originalSink;

    setUp(() async {
      resetGetX();
      Get.addTranslations(AppTranslations().keys);
      Get.locale = const Locale('en', 'US');
      environment = await TestEnvironment.create();
      logs = [];
      originalSink = AppLogger.sink;
      AppLogger.sink = logs.add;
    });

    tearDown(() {
      AppLogger.sink = originalSink;
      Get.reset();
    });

    (ReminderService, StreakReminderService) create({FakeNotificationScheduler? custom}) {
      scheduler = custom ?? environment.scheduler;
      final reminders = ReminderService(
        reminders: environment.reminders,
        scheduler: scheduler,
        notifier: environment.notifier,
        opener: (_) {},
        clock: () => testNow,
      );
      final streak = StreakReminderService(
        settings: environment.appSettings,
        statistics: environment.statistics,
        scheduler: scheduler,
        reminders: reminders,
        notifier: environment.notifier,
        clock: () => testNow,
      );
      addTearDown(reminders.onClose);
      addTearDown(streak.onClose);
      return (reminders, streak);
    }

    Iterable<PlannedNotification> streakPending() =>
        scheduler.pending.values.where((item) => StreakReminderPlanner.isStreakId(item.id));

    test('start schedules today and tomorrow with the default English text', () async {
      await environment.entries.add(sampleEntry(at: DateTime(2026, 12, 10, 12)));
      final (_, service) = create();
      await service.start();
      final pending = streakPending().toList()..sort((a, b) => a.id.compareTo(b.id));
      expect(pending.map((item) => item.firstAt), [DateTime(2026, 12, 11, 20), DateTime(2026, 12, 12, 20)]);
      expect(pending.first.title, "Don't lose your streak 🔥");
      expect(pending.first.body, contains('1-day streak'));
      expect(pending.last.body, contains('1-day streak'));
      expect(scheduler.channelOf[pending.first.id]?.channelId, NotificationChannelText.defaultChannelId);
      expect(logs, isEmpty);
    });

    test('without a streak the reminder invites a new one', () async {
      await environment.entries.add(sampleEntry(at: DateTime(2026, 12, 7, 12)));
      final (_, service) = create();
      await service.start();
      expect(
        streakPending().map((item) => item.body),
        everyElement("You haven't logged anything today. Log a meal to start a new streak."),
      );
    });

    test('logging food cancels today and deleting it brings it back', () async {
      final (_, service) = create();
      await service.start();
      expect(streakPending(), hasLength(2));
      final id = await environment.entries.add(sampleEntry(at: DateTime(2026, 12, 11, 9)));
      await pumpEventQueue();
      expect(streakPending().single.firstAt, DateTime(2026, 12, 12, 20));
      expect(scheduler.cancelled, contains(StreakReminderPlanner.firstId));
      await environment.entries.delete(id);
      await pumpEventQueue();
      expect(streakPending(), hasLength(2));
    });

    test('saving settings reschedules and turning it off cancels both', () async {
      final (_, service) = create();
      await service.start();
      await service.save(const StreakReminderSettings(hour: 18, minute: 15, title: 'Custom', body: 'Body {streak}'));
      await pumpEventQueue();
      expect(await service.load(), const StreakReminderSettings(hour: 18, minute: 15, title: 'Custom', body: 'Body {streak}'));
      final today = streakPending().firstWhere((item) => item.id == StreakReminderPlanner.firstId);
      expect(today.firstAt, DateTime(2026, 12, 11, 18, 15));
      expect(today.title, 'Custom');
      expect(today.body, 'Body 0');
      await service.save(const StreakReminderSettings(enabled: false));
      await pumpEventQueue();
      expect(streakPending(), isEmpty);
      expect(() => service.save(const StreakReminderSettings(hour: 25)), throwsArgumentError);
    });

    test('reminder syncs leave the streak reminder alone', () async {
      final (reminders, service) = create();
      await service.start();
      await environment.reminders.save(
        const Reminder(title: 'Water', hour: 9, minute: 0, repeat: ReminderRepeat.daily, kind: ReminderKind.water),
      );
      await reminders.sync();
      expect(streakPending(), hasLength(2));
      expect(scheduler.cancelled.where(StreakReminderPlanner.isStreakId), isEmpty);
    });

    test('nothing is scheduled when notifications cannot start', () async {
      final failing = FakeNotificationScheduler()..failInitialize = true;
      final (_, service) = create(custom: failing);
      await service.start();
      expect(failing.pending, isEmpty);
    });

    test('a scheduling failure is logged and never breaks the app', () async {
      final failing = _FailingScheduler();
      final (_, service) = create(custom: failing);
      await service.start();
      failing.failPending = true;
      await service.sync();
      expect(logs.join(), contains('StreakReminderService'));
      expect(logs.join(), contains('Function: sync'));
    });
  });
}
