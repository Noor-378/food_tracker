import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/services/app_logger.dart';
import 'package:food_tracker/app/core/utils/body_format.dart';
import 'package:food_tracker/data/models/health.dart';
import 'package:food_tracker/data/repositories/health_repositories.dart';
import 'package:food_tracker/modules/dashboard/dashboard_controller.dart';
import 'package:food_tracker/modules/health/fasting_controller.dart';
import 'package:food_tracker/modules/health/journal_controller.dart';
import 'package:get/get.dart';

import '../helpers/test_app.dart';
import '../helpers/test_environment.dart';

class _FailingJournal extends Fake implements JournalRepository {
  @override
  Future<JournalEntry?> forDay(int dayKey) => Future.error(StateError('db locked'));

  @override
  Future<List<JournalEntry>> range(int startDayKey, int endDayKey) => Future.error(StateError('db locked'));

  @override
  Future<List<JournalEntry>> history({int limit = 30, int offset = 0}) => Future.error(StateError('db locked'));
}

class _FailingFasting extends Fake implements FastingRepository {
  @override
  Future<FastingSession?> active() => Future.error(StateError('db locked'));

  @override
  Future<List<FastingSession>> completedBetween(DateTime from, DateTime to) => Future.error(StateError('db locked'));

  @override
  Future<List<FastingSession>> history({int limit = 30, int offset = 0}) => Future.error(StateError('db locked'));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late TestEnvironment environment;
  late List<String> logs;
  late LogSink originalSink;
  late DateTime clock;

  setUp(() async {
    resetGetX();
    environment = await TestEnvironment.create();
    clock = testNow;
    environment.healthClock = () => clock;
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

  group('JournalController', () {
    Future<JournalController> create({JournalRepository? journal, int pageSize = 30}) => started(
          JournalController(
            journal: journal ?? environment.journal,
            notifier: environment.notifier,
            clock: () => clock,
            pageSize: pageSize,
          ),
        );

    test('starts on today with an empty draft', () async {
      final controller = await create();
      expect(controller.dayKey, testToday);
      expect(controller.isLoading, isFalse);
      expect(controller.saved, isNull);
      expect(controller.canGoNext, isFalse);
      expect(controller.rating(JournalMetric.mood), isNull);
    });

    test('loads an existing day into the draft', () async {
      await environment.journal.save(
        const JournalEntry(dayKey: testToday, hunger: 2, mood: 4, sleepHours: 7.5, notes: 'good'),
      );
      final controller = await create();
      expect(controller.rating(JournalMetric.hunger), 2);
      expect(controller.rating(JournalMetric.mood), 4);
      expect(controller.sleepController.text, '7.5');
      expect(controller.notesController.text, 'good');
    });

    test('ratings toggle off when tapped again and ignore bad values', () async {
      final controller = await create();
      controller.setRating(JournalMetric.energy, 3);
      expect(controller.rating(JournalMetric.energy), 3);
      controller.setRating(JournalMetric.energy, 3);
      expect(controller.rating(JournalMetric.energy), isNull);
      controller.setRating(JournalMetric.energy, 9);
      controller.setRating(JournalMetric.sleepHours, 3);
      expect(controller.rating(JournalMetric.energy), isNull);
      expect(controller.rating(JournalMetric.sleepHours), isNull);
    });

    test('saves the draft and updates trends and history', () async {
      final controller = await create();
      controller.setRating(JournalMetric.mood, 5);
      controller.sleepController.text = '٧٫٥';
      controller.notesController.text = '  calm day ';
      expect(await controller.save(), isTrue);
      await pumpEventQueue();
      final saved = await environment.journal.forDay(testToday);
      expect(saved!.mood, 5);
      expect(saved.sleepHours, 7.5);
      expect(saved.notes, 'calm day');
      expect(controller.history.single.dayKey, testToday);
      expect(controller.trends.loggedDays, 1);
      expect(controller.trends.average(JournalMetric.mood).average, 5);
    });

    test('refuses invalid sleep and an empty first save', () async {
      final controller = await create();
      controller.sleepController.text = '25';
      expect(controller.validateSleep('25'), 'validation_sleep_hours');
      expect(controller.validateSleep('abc'), 'validation_invalid_number');
      expect(controller.validateSleep(''), isNull);
      expect(await controller.save(), isFalse);
      controller.sleepController.text = '';
      expect(await controller.save(), isFalse);
      expect(await environment.journal.forDay(testToday), isNull);
    });

    test('clearing every value of a saved day removes it', () async {
      await environment.journal.save(const JournalEntry(dayKey: testToday, mood: 3));
      final controller = await create();
      controller.setRating(JournalMetric.mood, 3);
      expect(await controller.save(), isTrue);
      expect(controller.saved, isNull);
      expect(await environment.journal.forDay(testToday), isNull);
    });

    test('moves between days but never into the future', () async {
      await environment.journal.save(const JournalEntry(dayKey: 20261210, energy: 2));
      final controller = await create();
      controller.nextDay();
      expect(controller.dayKey, testToday);
      controller.previousDay();
      await pumpEventQueue();
      expect(controller.dayKey, 20261210);
      expect(controller.rating(JournalMetric.energy), 2);
      expect(controller.canGoNext, isTrue);
      controller.setDay(20261212);
      expect(controller.dayKey, 20261210);
      controller.nextDay();
      await pumpEventQueue();
      expect(controller.dayKey, testToday);
      expect(controller.rating(JournalMetric.energy), isNull);
    });

    test('changing the day only rebuilds the date and entry sections', () async {
      final controller = await create();
      var historyUpdates = 0;
      controller.addListenerId(JournalController.historyId, () => historyUpdates++);
      controller.previousDay();
      await pumpEventQueue();
      expect(historyUpdates, 0);
    });

    test('delete clears the open day and undo restores it', () async {
      await environment.journal.save(const JournalEntry(dayKey: testToday, mood: 4, notes: 'ok'));
      final controller = await create();
      final deleted = await controller.deleteDay(testToday);
      expect(deleted!.mood, 4);
      expect(controller.saved, isNull);
      expect(controller.notesController.text, isEmpty);
      await pumpEventQueue();
      expect(controller.history, isEmpty);
      await controller.undoDelete(deleted);
      await pumpEventQueue();
      expect(controller.rating(JournalMetric.mood), 4);
      expect(controller.history, hasLength(1));
      expect(await controller.deleteDay(20200101), isNull);
    });

    test('range and metric selection drive the chart', () async {
      await environment.journal.save(const JournalEntry(dayKey: 20261201, mood: 2, sleepHours: 6));
      await environment.journal.save(const JournalEntry(dayKey: 20261001, mood: 5));
      final controller = await create();
      expect(controller.rangeStart, 20261112);
      expect(controller.chartPoints, hasLength(1));
      controller.setMetric(JournalMetric.sleepHours);
      expect(controller.chartPoints.single.value, 6);
      controller.setMetric(JournalMetric.sleepHours);
      controller.setRange(ChartRange.quarter);
      await pumpEventQueue();
      expect(controller.trends.loggedDays, 2);
      controller.setRange(ChartRange.quarter);
    });

    test('history pages through older entries', () async {
      for (var day = 1; day <= 5; day++) {
        await environment.journal.save(JournalEntry(dayKey: 20261200 + day, mood: 3));
      }
      final controller = await create(pageSize: 2);
      expect(controller.history.map((entry) => entry.dayKey), [20261205, 20261204]);
      expect(controller.hasMore, isTrue);
      await controller.loadMore();
      await controller.loadMore();
      expect(controller.history, hasLength(5));
      expect(controller.hasMore, isFalse);
      await controller.loadMore();
    });

    test('load failures are logged', () async {
      final controller = await create(journal: _FailingJournal());
      expect(controller.errorKey, 'error_database');
      expect(logs.first, contains('Controller: JournalController'));
    });
  });

  group('FastingController', () {
    Future<FastingController> create({
      FastingRepository? fasting,
      Duration tickInterval = const Duration(hours: 1),
      int pageSize = 30,
    }) =>
        started(
          FastingController(
            fasting: fasting ?? environment.fasting,
            notifier: environment.notifier,
            clock: () => clock,
            tickInterval: tickInterval,
            pageSize: pageSize,
          ),
        );

    test('starts idle with the default target and no ticker', () async {
      final controller = await create();
      expect(controller.active, isNull);
      expect(controller.isLoading, isFalse);
      expect(controller.selectedTargetMinutes, 960);
      expect(controller.isTicking, isFalse);
      expect(controller.isCustomTarget, isFalse);
    });

    test('starting a fast saves it and starts the ticker', () async {
      final controller = await create();
      controller.selectPreset(18);
      expect(await controller.start(), isTrue);
      expect(controller.active!.targetMinutes, 18 * 60);
      expect(controller.active!.start, testNow);
      expect(controller.isTicking, isTrue);
      expect(await controller.start(), isFalse);
    });

    test('tick updates only the timer section', () async {
      await environment.fasting.start(targetMinutes: 60, at: DateTime(2026, 12, 11, 13));
      final controller = await create();
      var timerUpdates = 0;
      var activeUpdates = 0;
      controller.addListenerId(FastingController.timerId, () => timerUpdates++);
      controller.addListenerId(FastingController.activeId, () => activeUpdates++);
      clock = DateTime(2026, 12, 11, 13, 45);
      controller.tick();
      expect(controller.now, clock);
      expect(controller.active!.elapsed(controller.now), const Duration(minutes: 45));
      expect(timerUpdates, 1);
      expect(activeUpdates, 0);
    });

    test('the periodic ticker refreshes the elapsed time', () async {
      await environment.fasting.start(targetMinutes: 60, at: DateTime(2026, 12, 11, 13));
      final controller = await create(tickInterval: const Duration(milliseconds: 5));
      var timerUpdates = 0;
      controller.addListenerId(FastingController.timerId, () => timerUpdates++);
      clock = DateTime(2026, 12, 11, 14, 30);
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(timerUpdates, greaterThanOrEqualTo(2));
      expect(controller.active!.reachedTarget(controller.now), isTrue);
    });

    test('a running fast is picked up again by a new controller', () async {
      await environment.fasting.start(targetMinutes: 14 * 60, at: DateTime(2026, 12, 11, 6));
      clock = DateTime(2026, 12, 11, 20);
      final controller = await create();
      expect(controller.active!.start, DateTime(2026, 12, 11, 6));
      expect(controller.selectedTargetMinutes, 14 * 60);
      expect(controller.active!.elapsed(controller.now), const Duration(hours: 14));
      expect(controller.isTicking, isTrue);
    });

    test('pausing the app stops the ticker and resuming reloads', () async {
      final controller = await create();
      await controller.start();
      controller.didChangeAppLifecycleState(AppLifecycleState.paused);
      expect(controller.isTicking, isFalse);
      clock = DateTime(2026, 12, 11, 18);
      controller.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await pumpEventQueue();
      expect(controller.isTicking, isTrue);
      expect(controller.now, clock);
      controller.didChangeAppLifecycleState(AppLifecycleState.inactive);
      expect(controller.isTicking, isTrue);
    });

    test('stopping saves the fast, updates summary and history', () async {
      final controller = await create();
      controller.selectPreset(12);
      await controller.start(at: DateTime(2026, 12, 10, 20));
      clock = DateTime(2026, 12, 11, 9);
      final finished = await controller.stop();
      expect(finished!.end, clock);
      expect(finished.reachedTarget(clock), isTrue);
      await pumpEventQueue();
      expect(controller.active, isNull);
      expect(controller.isTicking, isFalse);
      expect(controller.history.single.id, finished.id);
      expect(controller.summary.count, 1);
      expect(controller.summary.reachedCount, 1);
      expect(await controller.stop(), isNull);
    });

    test('stopping in the same instant as the start is refused', () async {
      final controller = await create();
      await controller.start();
      expect(await controller.stop(), isNull);
      expect(controller.active, isNotNull);
    });

    test('custom targets are validated', () async {
      final controller = await create();
      expect(controller.validateCustomHours(''), 'validation_required');
      expect(controller.validateCustomHours('0.5'), 'validation_fasting_target');
      expect(controller.validateCustomHours('200'), 'validation_fasting_target');
      expect(controller.validateCustomHours('x'), 'validation_invalid_number');
      expect(controller.setCustomTarget('0.5'), isFalse);
      expect(controller.setCustomTarget('36.5'), isTrue);
      expect(controller.selectedTargetMinutes, 36 * 60 + 30);
      expect(controller.isCustomTarget, isTrue);
      controller.selectPreset(16);
      expect(controller.isCustomTarget, isFalse);
    });

    test('start times in the future or too far back are refused', () async {
      final controller = await create();
      expect(controller.validateStart(DateTime(2026, 12, 11, 14)), 'validation_future_date');
      expect(controller.validateStart(DateTime(2026, 12, 1)), 'validation_fasting_start');
      expect(controller.validateStart(DateTime(2026, 12, 11, 6)), isNull);
      expect(await controller.start(at: DateTime(2026, 12, 11, 14)), isFalse);
      expect(controller.active, isNull);
    });

    test('a fast started on another screen shows a friendly error', () async {
      final controller = await create();
      await environment.fasting.start(targetMinutes: 60, at: DateTime(2026, 12, 11, 12));
      controller.active = null;
      expect(await controller.start(), isFalse);
      expect(controller.active, isNotNull);
    });

    test('editing the start time keeps the fast running', () async {
      final controller = await create();
      await controller.start();
      expect(await controller.updateActive(start: DateTime(2026, 12, 11, 5)), isTrue);
      expect(controller.active!.start, DateTime(2026, 12, 11, 5));
      expect((await environment.fasting.active())!.start, DateTime(2026, 12, 11, 5));
      expect(await controller.updateActive(start: DateTime(2026, 12, 11, 15)), isFalse);
      expect(await controller.updateActive(targetMinutes: 20 * 60), isTrue);
      expect(controller.selectedTargetMinutes, 1200);
    });

    test('discarding the active fast can be undone', () async {
      final controller = await create();
      await controller.start(at: DateTime(2026, 12, 11, 8));
      final discarded = await controller.discardActive();
      expect(discarded!.isActive, isTrue);
      expect(controller.active, isNull);
      expect(controller.isTicking, isFalse);
      expect(controller.history, isEmpty);
      await controller.undoDelete(discarded);
      await pumpEventQueue();
      expect(controller.active!.start, DateTime(2026, 12, 11, 8));
      expect(await controller.discardActive(), isNotNull);
    });

    test('undo of a discarded fast fails gracefully when a new one started', () async {
      final controller = await create();
      await controller.start(at: DateTime(2026, 12, 11, 8));
      final discarded = await controller.discardActive();
      await controller.start();
      await controller.undoDelete(discarded!);
      await pumpEventQueue();
      expect(controller.active!.start, testNow);
      expect(logs, isEmpty);
    });

    test('deleting a past fast removes it from history and summary', () async {
      final id = await environment.fasting.start(targetMinutes: 60, at: DateTime(2026, 12, 9, 8));
      await environment.fasting.finish(id, at: DateTime(2026, 12, 9, 20));
      final controller = await create();
      expect(controller.summary.count, 1);
      expect(controller.summary.dailyHours().single.value, 12);
      final deleted = await controller.deleteSession(controller.history.single);
      await pumpEventQueue();
      expect(deleted!.id, id);
      expect(controller.history, isEmpty);
      expect(controller.summary.count, 0);
      expect(await controller.deleteSession(FastingSession(start: testNow, targetMinutes: 60)), isNull);
    });

    test('summary only covers the last 30 days and history pages', () async {
      for (final day in [DateTime(2026, 11, 1), DateTime(2026, 12, 1), DateTime(2026, 12, 5), DateTime(2026, 12, 8)]) {
        final id = await environment.fasting.start(targetMinutes: 60, at: day.add(const Duration(hours: 8)));
        await environment.fasting.finish(id, at: day.add(const Duration(hours: 20)));
      }
      final controller = await create(pageSize: 2);
      expect(controller.summaryStart, 20261112);
      expect(controller.summary.count, 3);
      expect(controller.history, hasLength(2));
      expect(controller.hasMore, isTrue);
      await controller.loadMore();
      await controller.loadMore();
      expect(controller.history, hasLength(4));
      expect(controller.hasMore, isFalse);
    });

    test('load failures are logged and shown', () async {
      final controller = await create(fasting: _FailingFasting());
      expect(controller.errorKey, 'error_database');
      expect(logs.first, contains('Controller: FastingController'));
    });

    test('closing the controller stops the ticker', () async {
      final controller = FastingController(
        fasting: environment.fasting,
        notifier: environment.notifier,
        clock: () => clock,
      );
      await environment.fasting.start(targetMinutes: 60, at: DateTime(2026, 12, 11, 12));
      controller.onInit();
      await pumpEventQueue();
      expect(controller.isTicking, isTrue);
      controller.onClose();
      expect(controller.isTicking, isFalse);
    });
  });

  group('DashboardController fasting', () {
    test('shows the active fast and follows changes', () async {
      final controller = await started(
        DashboardController(
          entries: environment.entries,
          goals: environment.goals,
          water: environment.water,
          settings: environment.appSettings,
          plans: environment.plans,
          weight: environment.weight,
          fasting: environment.fasting,
          notifier: environment.notifier,
          clock: () => testNow,
        ),
      );
      expect(controller.activeFast, isNull);
      var fastingUpdates = 0;
      var nutritionUpdates = 0;
      controller.addListenerId(DashboardController.fastingId, () => fastingUpdates++);
      controller.addListenerId(DashboardController.nutritionId, () => nutritionUpdates++);
      final id = await environment.fasting.start(targetMinutes: 960, at: DateTime(2026, 12, 11, 8));
      await pumpEventQueue();
      expect(controller.activeFast!.id, id);
      expect(fastingUpdates, 1);
      expect(nutritionUpdates, 0);
      await environment.fasting.finish(id, at: DateTime(2026, 12, 11, 13));
      await pumpEventQueue();
      expect(controller.activeFast, isNull);
      controller.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await pumpEventQueue();
      expect(fastingUpdates, 3);
    });
  });
}
