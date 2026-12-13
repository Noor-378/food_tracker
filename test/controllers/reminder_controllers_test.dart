import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/core/services/app_logger.dart';
import 'package:food_tracker/app/core/services/reminder_service.dart';
import 'package:food_tracker/app/localization/app_translations.dart';
import 'package:food_tracker/data/models/reminder.dart';
import 'package:food_tracker/data/repositories/reminder_repository.dart';
import 'package:food_tracker/modules/reminders/reminder_form_controller.dart';
import 'package:food_tracker/modules/reminders/reminders_controller.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../helpers/test_app.dart';
import '../helpers/test_environment.dart';

class _FailingReminders extends Fake implements ReminderRepository {
  _FailingReminders(this._real);

  final ReminderRepository _real;
  bool failAll = true;

  @override
  Future<List<Reminder>> all() => failAll ? Future.error(StateError('db locked')) : _real.all();

  @override
  Future<void> setEnabled(int id, bool enabled) => Future.error(StateError('db locked'));

  @override
  Future<Reminder?> getById(int id) => Future.error(StateError('db locked'));

  @override
  Future<Reminder?> delete(int id) => Future.error(StateError('db locked'));
}

String plain(String value) => value.replaceAll(' ', ' ');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => initializeDateFormatting());
  late TestEnvironment environment;
  late ReminderService service;
  late List<String> logs;
  late LogSink originalSink;

  setUp(() async {
    resetGetX();
    Get.addTranslations(AppTranslations().keys);
    Get.locale = const Locale('en', 'US');
    environment = await TestEnvironment.create();
    service = ReminderService(
      reminders: environment.reminders,
      scheduler: environment.scheduler,
      notifier: environment.notifier,
      opener: (_) {},
      clock: () => testNow,
    );
    addTearDown(service.onClose);
    logs = [];
    originalSink = AppLogger.sink;
    AppLogger.sink = logs.add;
  });

  tearDown(() {
    AppLogger.sink = originalSink;
    Get.reset();
  });

  Future<T> started<T extends GetxController>(T controller) async {
    controller.onInit();
    await pumpEventQueue();
    addTearDown(() async {
      await pumpEventQueue();
      controller.onClose();
    });
    return controller;
  }

  const water = Reminder(title: 'Water', hour: 9, minute: 0, repeat: ReminderRepeat.daily, kind: ReminderKind.water);

  group('RemindersController', () {
    Future<RemindersController> create({ReminderRepository? reminders}) => started(
          RemindersController(
            reminders: reminders ?? environment.reminders,
            service: service,
            sounds: environment.sounds,
            notifier: environment.notifier,
            clock: () => testNow,
          ),
        );

    test('loads reminders, permission state and describes each schedule', () async {
      await environment.reminders.save(water);
      await environment.reminders.save(
        const Reminder(
          title: 'Weigh in',
          hour: 7,
          minute: 0,
          repeat: ReminderRepeat.weekdays,
          weekdays: {DateTime.monday, DateTime.saturday},
          kind: ReminderKind.weight,
        ),
      );
      await environment.reminders.save(
        const Reminder(
          title: 'Party',
          hour: 18,
          minute: 0,
          repeat: ReminderRepeat.once,
          onceDayKey: 20261211,
          kind: ReminderKind.custom,
        ),
      );
      environment.scheduler.enabled = false;
      final controller = await create();
      expect(controller.isLoading, isFalse);
      expect(controller.permissionGranted, isFalse);
      expect(controller.items.map((item) => item.title), ['Weigh in', 'Water', 'Party']);
      expect(plain(RemindersController.scheduleText(controller.items[0])), 'Sat, Mon at 7:00 AM');
      expect(plain(RemindersController.scheduleText(controller.items[1])), 'Every day at 9:00 AM');
      expect(plain(RemindersController.scheduleText(controller.items[2])), 'Dec 11, 2026 at 6:00 PM');
      expect(plain(controller.statusText(controller.items[0])), 'Next: Tomorrow 7:00 AM');
      expect(plain(controller.statusText(controller.items[2])), 'Next: Today 6:00 PM');
      final everyDay = water.copyWith(repeat: ReminderRepeat.weekdays, weekdays: Reminder.allWeekdays.toSet());
      expect(plain(RemindersController.scheduleText(everyDay)), 'Every day at 9:00 AM');
      expect(controller.statusText(water.copyWith(id: 5, enabled: false)), 'Off');
      expect(
        controller.statusText(
          const Reminder(id: 9, title: 'x', hour: 8, minute: 0, repeat: ReminderRepeat.once, onceDayKey: 20261201, kind: ReminderKind.custom),
        ),
        'Already passed',
      );
      expect(plain(controller.statusText(water.copyWith(id: 6, repeat: ReminderRepeat.once, onceDayKey: 20261220))),
          'Next: Dec 20, 2026 9:00 AM');
    });

    test('toggling updates the list and the schedule', () async {
      final id = await environment.reminders.save(water);
      final controller = await create();
      await controller.toggle(controller.items.single, false);
      await pumpEventQueue();
      expect(controller.items.single.enabled, isFalse);
      expect((await environment.reminders.getById(id))!.enabled, isFalse);
      expect(environment.scheduler.pending, isEmpty);
      await controller.toggle(controller.items.single, true);
      await pumpEventQueue();
      expect(environment.scheduler.pending, hasLength(1));
    });

    test('an expired one-time reminder cannot be switched back on', () async {
      await environment.reminders.save(
        const Reminder(
          title: 'Old',
          hour: 8,
          minute: 0,
          repeat: ReminderRepeat.once,
          onceDayKey: 20261201,
          kind: ReminderKind.custom,
          enabled: false,
        ),
      );
      final controller = await create();
      await controller.toggle(controller.items.single, true);
      expect(controller.items.single.enabled, isFalse);
    });

    test('failed toggles roll back and log', () async {
      final failing = _FailingReminders(environment.reminders)..failAll = false;
      await environment.reminders.save(water);
      final controller = await create(reminders: failing);
      await controller.toggle(controller.items.single, false);
      expect(controller.items.single.enabled, isTrue);
      expect(logs.single, contains('toggle'));
      await controller.delete(controller.items.single);
      expect(logs.last, contains('delete'));
    });

    test('loading errors are shown and logged', () async {
      final controller = await create(reminders: _FailingReminders(environment.reminders));
      expect(controller.errorKey, 'error_database');
      expect(logs.single, contains('RemindersController'));
    });

    test('changes from elsewhere refresh the list', () async {
      final controller = await create();
      expect(controller.items, isEmpty);
      await environment.reminders.save(water);
      await pumpEventQueue();
      expect(controller.items, hasLength(1));
    });

    test('permission requests update the banner', () async {
      environment.scheduler.enabled = false;
      final controller = await create();
      var updates = 0;
      controller.addListenerId(RemindersController.permissionId, () => updates++);
      await controller.requestPermission();
      expect(controller.permissionGranted, isTrue);
      expect(updates, 1);
    });
  });

  group('ReminderFormController sound', () {
    Future<ReminderFormController> create({int? id}) => started(
          ReminderFormController(
            reminders: environment.reminders,
            sounds: environment.sounds,
            reminderId: id,
            clock: () => testNow,
          ),
        );

    const bell = ReminderSound(uri: 'content://media/1', name: 'Bell');
    const chime = ReminderSound(uri: 'content://media/2', name: 'Chime');

    test('a new reminder uses the default sound until one is picked and saved', () async {
      final controller = await create();
      expect(controller.sound, isNull);
      expect(controller.soundSupported, isTrue);
      environment.sounds.nextPick = bell;
      expect(await controller.chooseSound(), isTrue);
      expect(await controller.save(), isTrue);
      final saved = (await environment.reminders.all()).single;
      expect(saved.sound, bell);
      expect(environment.sounds.deleted, isEmpty);
    });

    test('each reminder keeps its own sound', () async {
      final waterId = await environment.reminders.save(water.copyWith(sound: bell));
      final otherId = await environment.reminders.save(water.copyWith(title: 'Walk', sound: chime));
      final third = await environment.reminders.save(water.copyWith(title: 'Plain'));
      expect((await environment.reminders.getById(waterId))!.sound, bell);
      expect((await environment.reminders.getById(otherId))!.sound, chime);
      expect((await environment.reminders.getById(third))!.sound, isNull);
    });

    test('picking twice before saving deletes the discarded import', () async {
      final controller = await create();
      environment.sounds.nextPick = bell;
      await controller.chooseSound();
      environment.sounds.nextPick = chime;
      await controller.chooseSound();
      expect(environment.sounds.deleted, [bell.uri]);
      expect(controller.sound, chime);
    });

    test('replacing a saved sound deletes the old file only after saving', () async {
      final id = await environment.reminders.save(water.copyWith(sound: bell));
      final controller = await create(id: id);
      expect(controller.sound, bell);
      environment.sounds.nextPick = chime;
      await controller.chooseSound();
      expect(environment.sounds.deleted, isEmpty);
      await controller.save();
      await pumpEventQueue();
      expect(environment.sounds.deleted, [bell.uri]);
      expect((await environment.reminders.getById(id))!.sound, chime);
    });

    test('resetting to the default keeps the saved file until saved', () async {
      final id = await environment.reminders.save(water.copyWith(sound: bell));
      final controller = await create(id: id);
      await controller.resetSound();
      expect(controller.sound, isNull);
      expect(environment.sounds.deleted, isEmpty);
      await controller.save();
      await pumpEventQueue();
      expect((await environment.reminders.getById(id))!.sound, isNull);
      expect(environment.sounds.deleted, [bell.uri]);
    });

    test('closing without saving deletes an unsaved import but not the saved sound', () async {
      final id = await environment.reminders.save(water.copyWith(sound: bell));
      final controller = ReminderFormController(
        reminders: environment.reminders,
        sounds: environment.sounds,
        reminderId: id,
        clock: () => testNow,
      )..onInit();
      await pumpEventQueue();
      environment.sounds.nextPick = chime;
      await controller.chooseSound();
      controller.onClose();
      await pumpEventQueue();
      expect(environment.sounds.deleted, [chime.uri]);
      expect((await environment.reminders.getById(id))!.sound, bell);
    });

    test('preview plays the chosen sound and failures are logged', () async {
      final controller = await create();
      await controller.previewSound();
      expect(environment.sounds.previewed, [null]);
      environment.sounds.pickError = StateError('copy failed');
      expect(await controller.chooseSound(), isFalse);
      expect(controller.isSoundBusy, isFalse);
      expect(logs.single, contains('Controller: ReminderFormController'));
      expect(logs.single, contains('Function: chooseSound'));
    });

    test('unsupported devices cannot pick a sound', () async {
      environment.sounds.supported = false;
      final controller = await create();
      environment.sounds.nextPick = bell;
      expect(await controller.chooseSound(), isFalse);
      expect(controller.sound, isNull);
    });
  });

  group('RemindersController sound cleanup', () {
    test('opening the list keeps only the sounds that reminders still use', () async {
      await environment.reminders.save(water.copyWith(sound: const ReminderSound(uri: 'content://media/1', name: 'Bell')));
      await environment.reminders.save(water.copyWith(title: 'Plain'));
      final controller = await started(
        RemindersController(
          reminders: environment.reminders,
          service: service,
          sounds: environment.sounds,
          notifier: environment.notifier,
          clock: () => testNow,
        ),
      );
      await pumpEventQueue();
      expect(environment.sounds.cleanups, [
        {'content://media/1'},
      ]);
      await environment.reminders.save(water.copyWith(title: 'More'));
      await pumpEventQueue();
      expect(environment.sounds.cleanups, hasLength(1));
      expect(controller.items, hasLength(3));
    });
  });

  group('ReminderFormController', () {
    Future<ReminderFormController> create({int? id, ReminderRepository? reminders}) => started(
          ReminderFormController(
            reminders: reminders ?? environment.reminders,
            sounds: environment.sounds,
            reminderId: id,
            clock: () => testNow,
          ),
        );

    test('a new reminder starts with a water title that follows the chosen type', () async {
      final controller = await create();
      expect(controller.isEditing, isFalse);
      expect(controller.titleController.text, 'Time to drink water');
      controller.setKind(ReminderKind.weight);
      expect(controller.titleController.text, 'Time to record your weight');
      controller.titleController.text = 'My own title';
      controller.setKind(ReminderKind.meal);
      expect(controller.titleController.text, 'My own title');
      controller.titleController.text = '';
      controller.setKind(ReminderKind.custom);
      expect(controller.titleController.text, isEmpty);
    });

    test('repeat choices fill sensible defaults', () async {
      final controller = await create();
      controller.setTime(8, 15);
      controller.setRepeat(ReminderRepeat.weekdays);
      expect(controller.weekdays, {DateTime.friday});
      controller.toggleWeekday(DateTime.friday);
      controller.toggleWeekday(DateTime.sunday);
      expect(controller.weekdays, {DateTime.sunday});
      controller.setRepeat(ReminderRepeat.once);
      expect(controller.onceDayKey, 20261212);
      controller.setTime(18, 0);
      controller.setOnceDate(DateTime(2026, 12, 11));
      final built = controller.build();
      expect(built.onceDayKey, 20261211);
      expect(built.weekdays, isEmpty);
      expect(built.validationError(now: testNow), isNull);
      expect(controller.firstSelectableDate, DateTime(2026, 12, 11));
    });

    test('validation errors are shown instead of saving', () async {
      final controller = await create();
      controller.titleController.text = '';
      expect(await controller.save(), isFalse);
      expect(controller.errorKey, 'reminder_error_title');
      controller.titleController.text = 'Walk';
      controller.setRepeat(ReminderRepeat.weekdays);
      controller.toggleWeekday(DateTime.friday);
      expect(await controller.save(), isFalse);
      expect(controller.errorKey, 'reminder_error_days');
      controller.setRepeat(ReminderRepeat.once);
      controller.setOnceDate(DateTime(2026, 12, 11));
      controller.setTime(9, 0);
      expect(await controller.save(), isFalse);
      expect(controller.errorKey, 'reminder_error_past');
      expect(await environment.reminders.all(), isEmpty);
    });

    test('editing loads the saved reminder', () async {
      final id = await environment.reminders.save(
        water.copyWith(body: 'Two glasses', repeat: ReminderRepeat.weekdays, weekdays: {DateTime.monday}),
      );
      final controller = await create(id: id);
      expect(controller.isEditing, isTrue);
      expect(controller.titleController.text, 'Water');
      expect(controller.bodyController.text, 'Two glasses');
      expect(controller.repeat, ReminderRepeat.weekdays);
      expect(controller.weekdays, {DateTime.monday});
      expect(controller.build().id, id);
    });

    test('a missing or unreadable reminder shows an error', () async {
      final missing = await create(id: 404);
      expect(missing.loadErrorKey, 'reminder_not_found');
      final broken = await create(id: 1, reminders: _FailingReminders(environment.reminders));
      expect(broken.loadErrorKey, 'error_database');
      expect(logs.single, contains('ReminderFormController'));
    });
  });
}
