import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/services/app_logger.dart';
import 'package:food_tracker/app/core/services/water_widget_gateway.dart';
import 'package:food_tracker/app/core/services/water_widget_service.dart';
import 'package:food_tracker/app/core/utils/day_key.dart';
import 'package:food_tracker/app/localization/app_language.dart';
import 'package:food_tracker/app/localization/app_translations.dart';
import 'package:get/get.dart';

import '../helpers/test_environment.dart';

class _FakeWaterWidgetGateway implements WaterWidgetGateway {
  _FakeWaterWidgetGateway({this.isSupported = true});

  @override
  final bool isSupported;

  final List<WaterWidgetEntry> queue = [];
  final List<WaterWidgetState> synced = [];
  bool failSync = false;

  WaterWidgetState get last => synced.last;

  @override
  Future<List<WaterWidgetEntry>> pending() async => List.of(queue);

  @override
  Future<void> sync(WaterWidgetState state) async {
    if (failSync) throw StateError('widget storage unavailable');
    queue.removeWhere((entry) => state.consumed.contains(entry.id));
    synced.add(state);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<String> logs;
  late LogSink originalSink;
  final today = DayKey.fromDate(testNow);

  setUp(() {
    Get.addTranslations(AppTranslations().keys);
    Get.locale = const Locale('en', 'US');
    logs = [];
    originalSink = AppLogger.sink;
    AppLogger.sink = logs.add;
  });

  tearDown(() => AppLogger.sink = originalSink);

  WaterWidgetService create(TestEnvironment environment, _FakeWaterWidgetGateway gateway) {
    final service = WaterWidgetService(
      water: environment.water,
      appSettings: environment.appSettings,
      settings: environment.settings,
      notifier: environment.notifier,
      gateway: gateway,
      clock: () => testNow,
    );
    addTearDown(service.onClose);
    return service;
  }

  test('the widget shows today\'s water against the goal with labels', () async {
    final environment = await TestEnvironment.create();
    await environment.appSettings.setWaterGoalMl(2500);
    await environment.water.add(750, at: testNow);
    await environment.water.add(300, at: testNow.subtract(const Duration(days: 1)));
    final gateway = _FakeWaterWidgetGateway();

    await create(environment, gateway).start();

    final state = gateway.last;
    expect(state.dayKey, today);
    expect(state.totalMl, 750);
    expect(state.goalMl, 2500);
    expect(state.amounts, WaterWidgetService.quickAmounts);
    expect(state.rtl, isFalse);
    expect(state.labels['title'], 'Water');
    expect(state.labels['unit'], 'ml');
    expect(state.labels['remaining'], '{amount} to go');
    expect(state.labels['reached'], 'Daily goal reached!');
    expect(state.consumed, isEmpty);
    expect(state.toMap()['totalMl'], 750);
    expect(logs, isEmpty);
  });

  test('glasses added from the widget are saved with their time and cleared', () async {
    final environment = await TestEnvironment.create();
    final gateway = _FakeWaterWidgetGateway();
    final earlier = testNow.subtract(const Duration(hours: 2));
    final yesterday = testNow.subtract(const Duration(days: 1));
    gateway.queue.addAll([
      WaterWidgetEntry(id: 1, at: earlier, amountMl: 250),
      WaterWidgetEntry(id: 2, at: earlier.add(const Duration(minutes: 1)), amountMl: 500),
      WaterWidgetEntry(id: 3, at: yesterday, amountMl: 250),
    ]);
    final service = create(environment, gateway);

    await service.start();

    expect(await environment.water.totalForDay(today), 750);
    expect(await environment.water.totalForDay(DayKey.fromDate(yesterday)), 250);
    final logged = await environment.water.logsForDay(today);
    expect(logged.map((log) => log.loggedAt), containsAll([earlier, earlier.add(const Duration(minutes: 1))]));
    expect(gateway.synced.first.consumed, [1, 2, 3]);
    expect(gateway.last.totalMl, 750);
    expect(gateway.queue, isEmpty);
    expect(service.imported, 3);
  });

  test('a second refresh never imports the same glass twice', () async {
    final environment = await TestEnvironment.create();
    final gateway = _FakeWaterWidgetGateway()
      ..queue.add(WaterWidgetEntry(id: 9, at: testNow, amountMl: 250));
    final service = create(environment, gateway);
    await service.start();
    await service.refresh();
    await pumpEventQueue();
    expect(await environment.water.totalForDay(today), 250);
    expect(service.imported, 1);
  });

  test('invalid amounts are dropped and future times are clamped to now', () async {
    final environment = await TestEnvironment.create();
    final gateway = _FakeWaterWidgetGateway()
      ..queue.addAll([
        WaterWidgetEntry(id: 1, at: testNow, amountMl: 0),
        WaterWidgetEntry(id: 2, at: testNow, amountMl: 99999),
        WaterWidgetEntry(id: 3, at: testNow.add(const Duration(hours: 3)), amountMl: 200),
      ]);

    await create(environment, gateway).start();

    final logged = await environment.water.logsForDay(today);
    expect(logged.single.amountMl, 200);
    expect(logged.single.loggedAt, testNow);
    expect(gateway.synced.first.consumed, [1, 2, 3]);
  });

  test('water added in the app updates the widget', () async {
    final environment = await TestEnvironment.create();
    final gateway = _FakeWaterWidgetGateway();
    await create(environment, gateway).start();
    expect(gateway.last.totalMl, 0);

    await environment.water.add(400, at: testNow);
    await pumpEventQueue();

    expect(gateway.last.totalMl, 400);
  });

  test('Arabic sends right to left labels', () async {
    final environment = await TestEnvironment.create(language: AppLanguage.arabic);
    Get.locale = const Locale('ar', 'SA');
    final gateway = _FakeWaterWidgetGateway();
    await create(environment, gateway).start();
    expect(gateway.last.rtl, isTrue);
    expect(gateway.last.labels['title'], 'الماء');
    expect(gateway.last.labels['remaining'], 'متبقٍ {amount}');
  });

  test('nothing happens where widgets are not supported', () async {
    final environment = await TestEnvironment.create();
    final gateway = _FakeWaterWidgetGateway(isSupported: false)
      ..queue.add(WaterWidgetEntry(id: 1, at: testNow, amountMl: 250));
    await create(environment, gateway).start();
    expect(gateway.synced, isEmpty);
    expect(await environment.water.totalForDay(today), 0);
  });

  test('a widget failure is logged and never breaks the app', () async {
    final environment = await TestEnvironment.create();
    final gateway = _FakeWaterWidgetGateway()..failSync = true;
    final service = create(environment, gateway);
    await service.start();
    expect(service.lastState, isNull);
    expect(logs.single, contains('Service: WaterWidgetService'));
    expect(logs.single, contains('Function: refresh'));
  });

  test('entries from the device channel are read from their map form', () {
    final entry = WaterWidgetEntry.fromMap({'id': 5, 'at': testNow.millisecondsSinceEpoch, 'ml': 250});
    expect(entry.id, 5);
    expect(entry.at, testNow);
    expect(entry.amountMl, 250);
  });

  test('an unchanged widget is not sent again', () async {
    final environment = await TestEnvironment.create();
    final gateway = _FakeWaterWidgetGateway();
    final service = create(environment, gateway);
    await service.start();
    await service.refresh();
    await service.refresh();
    expect(gateway.synced, hasLength(1));
  });

  test('many glasses from the widget are saved together with one change notice', () async {
    final environment = await TestEnvironment.create();
    final gateway = _FakeWaterWidgetGateway();
    for (var index = 0; index < 12; index++) {
      gateway.queue.add(WaterWidgetEntry(id: index, at: testNow.subtract(Duration(minutes: index)), amountMl: 250));
    }
    final notices = <Object>[];
    final subscription = environment.notifier.changes.listen(notices.add);
    addTearDown(subscription.cancel);

    await create(environment, gateway).start();
    await pumpEventQueue();

    expect(await environment.water.totalForDay(today), 3000);
    expect(notices, hasLength(1));
  });

  test('the repository rejects a bad amount in a batch without saving any of it', () async {
    final environment = await TestEnvironment.create();
    expect(() => environment.water.addAll([(250, testNow), (0, testNow)]), throwsArgumentError);
    expect(await environment.water.totalForDay(today), 0);
    expect(await environment.water.addAll(const []), 0);
  });
}
