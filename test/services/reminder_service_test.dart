import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/core/services/app_logger.dart';
import 'package:food_tracker/app/core/services/notification_scheduler.dart';
import 'package:food_tracker/app/core/services/reminder_service.dart';
import 'package:food_tracker/app/localization/app_translations.dart';
import 'package:food_tracker/data/models/reminder.dart';
import 'package:get/get.dart';

import '../helpers/fake_notification_scheduler.dart';
import '../helpers/test_app.dart';
import '../helpers/test_environment.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late TestEnvironment environment;
  late FakeNotificationScheduler scheduler;
  late List<ReminderKind> opened;
  late List<String> logs;
  late LogSink originalSink;

  setUp(() async {
    resetGetX();
    Get.addTranslations(AppTranslations().keys);
    Get.locale = const Locale('en', 'US');
    environment = await TestEnvironment.create();
    scheduler = environment.scheduler;
    opened = [];
    logs = [];
    originalSink = AppLogger.sink;
    AppLogger.sink = logs.add;
  });

  tearDown(() {
    AppLogger.sink = originalSink;
    Get.reset();
  });

  ReminderService create() {
    final service = ReminderService(
      reminders: environment.reminders,
      scheduler: scheduler,
      notifier: environment.notifier,
      opener: opened.add,
      clock: () => testNow,
    );
    addTearDown(service.onClose);
    return service;
  }

  const water = Reminder(title: 'Water', hour: 9, minute: 0, repeat: ReminderRepeat.daily, kind: ReminderKind.water);

  test('start schedules enabled reminders once and stores the time zone', () async {
    final first = await environment.reminders.save(water);
    await environment.reminders.save(water.copyWith(title: 'Off', enabled: false));
    final service = create();
    await Future.wait([service.start(), service.start()]);
    expect(scheduler.initializeCalls, 1);
    expect(service.isReady, isTrue);
    expect(scheduler.pending.keys, [ReminderSchedule.notificationId(first, 0)]);
    expect(scheduler.pending.values.single.firstAt, DateTime(2026, 12, 12, 9));
    expect(scheduler.lastChannel!.name, 'Reminders');
    expect(await environment.reminders.savedTimeZone(), 'Asia/Riyadh');
    expect(service.lastResult!.scheduled, 1);
    expect(service.lastResult!.timeZoneChanged, isFalse);
    expect(logs, isEmpty);
  });

  test('changes to reminders reschedule and cancel what is no longer wanted', () async {
    final service = create();
    await service.start();
    final id = await environment.reminders.save(
      water.copyWith(repeat: ReminderRepeat.weekdays, weekdays: {DateTime.monday, DateTime.friday}),
    );
    await pumpEventQueue();
    expect(scheduler.pending.keys.toSet(), {id * 8 + 1, id * 8 + 5});
    await environment.reminders.save(
      water.copyWith(id: id, repeat: ReminderRepeat.weekdays, weekdays: {DateTime.monday}),
    );
    await pumpEventQueue();
    expect(scheduler.pending.keys.toSet(), {id * 8 + 1});
    expect(scheduler.cancelled, contains(id * 8 + 5));
    await environment.reminders.setEnabled(id, false);
    await pumpEventQueue();
    expect(scheduler.pending, isEmpty);
  });

  test('a stale notification left from an old schedule is cancelled', () async {
    scheduler.pending[999] = PlannedNotification(
      id: 999,
      reminderId: 124,
      title: 'Old',
      body: null,
      firstAt: DateTime(2020),
      match: NotificationMatch.none,
      payload: 'custom',
    );
    final service = create();
    await service.start();
    expect(scheduler.cancelled, [999]);
  });

  test('a time zone change is detected on resume and everything is rescheduled', () async {
    await environment.reminders.save(water);
    final service = create();
    await service.start();
    expect(await service.checkTimeZone(), isFalse);
    scheduler.scheduled.clear();
    scheduler.timeZone = 'Europe/London';
    service.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await pumpEventQueue();
    expect(scheduler.scheduled, hasLength(1));
    expect(await environment.reminders.savedTimeZone(), 'Europe/London');
    expect(service.lastResult!.timeZoneChanged, isTrue);
  });

  test('overlapping sync requests run one after another', () async {
    await environment.reminders.save(water);
    final service = create();
    await service.start();
    scheduler.scheduled.clear();
    final results = await Future.wait([service.sync(), service.sync(), service.sync()]);
    expect(results.every((result) => !result.failed), isTrue);
    expect(scheduler.scheduled.length, lessThanOrEqualTo(2));
    expect(scheduler.pending, hasLength(1));
  });

  test('failures are logged and never thrown', () async {
    await environment.reminders.save(water);
    scheduler.failSchedule = true;
    final service = create();
    await service.start();
    expect(service.lastResult!.failed, isTrue);
    expect(logs.single, allOf(contains('[ERROR]'), contains('ReminderService'), contains('sync')));

    final broken = FakeNotificationScheduler()..failInitialize = true;
    final unavailable = ReminderService(
      reminders: environment.reminders,
      scheduler: broken,
      notifier: environment.notifier,
      opener: opened.add,
    );
    await unavailable.start();
    expect(unavailable.isReady, isFalse);
    expect((await unavailable.sync()).failed, isTrue);
    expect(await unavailable.checkTimeZone(), isFalse);
    expect(logs.last, contains('start'));
  });

  test('permission requests reschedule after they are granted', () async {
    await environment.reminders.save(water);
    scheduler.enabled = false;
    final service = create();
    expect(await service.areEnabled(), isFalse);
    scheduler.scheduled.clear();
    expect(await service.requestPermission(), isTrue);
    expect(scheduler.requestCalls, 1);
    expect(scheduler.scheduled, hasLength(1));
    scheduler
      ..enabled = false
      ..grantOnRequest = false;
    expect(await service.requestPermission(), isFalse);
  });

  test('tapping a notification opens the matching screen, including at launch', () async {
    scheduler.launchedWith = 'weight';
    final service = create();
    await service.start();
    expect(opened, [ReminderKind.weight]);
    scheduler.onTap!('water');
    scheduler.onTap!('unknown');
    scheduler.onTap!(null);
    expect(opened, [ReminderKind.weight, ReminderKind.water]);
  });

  test('each reminder sound gets its own stable channel and unused ones are cleared', () async {
    const bell = ReminderSound(uri: 'content://media/9', name: 'Bell');
    const chime = ReminderSound(uri: 'content://media/8', name: 'Chime');
    final plain = await environment.reminders.save(water);
    final ringing = await environment.reminders.save(water.copyWith(title: 'Bell', sound: bell));
    final second = await environment.reminders.save(water.copyWith(title: 'Bell again', hour: 10, sound: bell));
    final chiming = await environment.reminders.save(water.copyWith(title: 'Chime', sound: chime));
    final service = create();
    await service.start();
    final plainChannel = scheduler.channelOf[ReminderSchedule.notificationId(plain, 0)]!;
    final bellChannel = scheduler.channelOf[ReminderSchedule.notificationId(ringing, 0)]!;
    final chimeChannel = scheduler.channelOf[ReminderSchedule.notificationId(chiming, 0)]!;
    expect(plainChannel.channelId, 'reminders');
    expect(plainChannel.soundUri, isNull);
    expect(plainChannel.name, 'Reminders');
    expect(bellChannel.soundUri, bell.uri);
    expect(bellChannel.channelId, startsWith('reminders_sound_'));
    expect(bellChannel.name, 'Reminders · Bell');
    expect(scheduler.channelOf[ReminderSchedule.notificationId(second, 0)]!.channelId, bellChannel.channelId);
    expect(chimeChannel.channelId, isNot(bellChannel.channelId));
    expect(scheduler.keptChannels.last, {'reminders', bellChannel.channelId, chimeChannel.channelId});
    await environment.reminders.setEnabled(chiming, false);
    await pumpEventQueue();
    await service.sync();
    expect(scheduler.keptChannels.last, {'reminders', bellChannel.channelId});
    expect(NotificationChannelText.isReminderChannel(bellChannel.channelId), isTrue);
    expect(NotificationChannelText.isReminderChannel('steps_goal'), isFalse);
  });

  test('unchanged reminders are not written again, changed ones are', () async {
    final first = await environment.reminders.save(water);
    await environment.reminders.save(water.copyWith(title: 'Walk', hour: 11));
    final service = create();
    await service.start();
    expect(service.rescheduled, 2);
    scheduler.scheduled.clear();

    await service.sync();
    expect(scheduler.scheduled, isEmpty);
    expect(service.rescheduled, 0);

    await environment.reminders.save((await environment.reminders.getById(first))!.copyWith(title: 'Drink'));
    await pumpEventQueue();
    await service.sync();
    expect(scheduler.scheduled.map((item) => item.title), ['Drink']);

    scheduler.pending.remove(ReminderSchedule.notificationId(first, 0));
    scheduler.scheduled.clear();
    await service.sync();
    expect(scheduler.scheduled.map((item) => item.title), ['Drink']);
  });

  test('a time zone change writes every reminder again', () async {
    await environment.reminders.save(water);
    final service = create();
    await service.start();
    scheduler.scheduled.clear();
    scheduler.timeZone = 'Europe/London';
    expect(await service.checkTimeZone(), isTrue);
    expect(scheduler.scheduled, hasLength(1));
  });

  test('a daily reminder is not rewritten just because its next time moved to tomorrow', () {
    const channel = NotificationChannelText(name: 'Reminders', description: 'd');
    PlannedNotification at(DateTime time) => PlannedNotification(
          id: 8,
          reminderId: 1,
          title: 'Water',
          body: null,
          firstAt: time,
          match: NotificationMatch.time,
          payload: 'water',
        );
    expect(
      ReminderService.signatureOf(at(DateTime(2026, 12, 11, 9)), channel),
      ReminderService.signatureOf(at(DateTime(2026, 12, 12, 9)), channel),
    );
    expect(
      ReminderService.signatureOf(at(DateTime(2026, 12, 11, 9)), channel),
      isNot(ReminderService.signatureOf(at(DateTime(2026, 12, 11, 10)), channel)),
    );
  });
}
