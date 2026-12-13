import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/core/services/app_logger.dart';
import 'package:food_tracker/app/core/services/health_widget_gateway.dart';
import 'package:food_tracker/app/core/services/health_widget_service.dart';
import 'package:food_tracker/app/core/utils/app_formatters.dart';
import 'package:food_tracker/app/localization/app_language.dart';
import 'package:food_tracker/app/localization/app_translations.dart';
import 'package:food_tracker/data/models/body_tracking.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../helpers/test_environment.dart';

class _FakeHealthWidgetGateway implements HealthWidgetGateway {
  _FakeHealthWidgetGateway({this.isSupported = true});

  @override
  final bool isSupported;

  final List<FastingWidgetState> fasting = [];
  final List<WeightWidgetState> weight = [];
  final List<StreakWidgetState> streak = [];
  bool fail = false;

  @override
  Future<void> syncFasting(FastingWidgetState state) async {
    if (fail) throw StateError('widget storage unavailable');
    fasting.add(state);
  }

  @override
  Future<void> syncWeight(WeightWidgetState state) async {
    if (fail) throw StateError('widget storage unavailable');
    weight.add(state);
  }

  @override
  Future<void> syncStreak(StreakWidgetState state) async {
    if (fail) throw StateError('widget storage unavailable');
    streak.add(state);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<String> logs;
  late LogSink originalSink;

  setUpAll(() => initializeDateFormatting());

  setUp(() {
    Get.addTranslations(AppTranslations().keys);
    Get.locale = const Locale('en', 'US');
    logs = [];
    originalSink = AppLogger.sink;
    AppLogger.sink = logs.add;
  });

  tearDown(() => AppLogger.sink = originalSink);

  Future<TestEnvironment> environment({AppLanguage language = AppLanguage.english}) async {
    final environment = await TestEnvironment.create(language: language);
    environment.healthClock = () => testNow;
    return environment;
  }

  HealthWidgetService create(TestEnvironment environment, _FakeHealthWidgetGateway gateway) {
    final service = HealthWidgetService(
      fasting: environment.fasting,
      weight: environment.weight,
      profile: environment.profile,
      appSettings: environment.appSettings,
      settings: environment.settings,
      notifier: environment.notifier,
      gateway: gateway,
      statistics: environment.statistics,
      clock: () => testNow,
    );
    addTearDown(service.onClose);
    return service;
  }

  Future<void> logWeights(TestEnvironment environment, List<double> values) async {
    for (var index = 0; index < values.length; index++) {
      await environment.weight.add(
        WeightLog.at(weightKg: values[index], loggedAt: testNow.subtract(Duration(days: values.length - index))),
      );
    }
  }

  group('fasting widget', () {
    test('without a fast it shows the idle state and a hint to start', () async {
      final env = await environment();
      final gateway = _FakeHealthWidgetGateway();
      await create(env, gateway).start();

      final state = gateway.fasting.single;
      expect(state.active, isFalse);
      expect(state.startMillis, isNull);
      expect(state.labels['title'], 'Fasting');
      expect(state.labels['idle'], 'Not fasting');
      expect(state.labels['hint'], 'Open the app to start a fast');
      expect(state.labels.containsKey('goal'), isFalse);
      expect(state.rtl, isFalse);
      expect(logs, isEmpty);
    });

    test('an active fast sends its start, target and end time', () async {
      final env = await environment();
      final start = testNow.subtract(const Duration(hours: 2));
      await env.fasting.start(targetMinutes: 16 * 60, at: start);
      final gateway = _FakeHealthWidgetGateway();
      await create(env, gateway).start();

      final state = gateway.fasting.single;
      expect(state.active, isTrue);
      expect(state.startMillis, start.millisecondsSinceEpoch);
      expect(state.targetMinutes, 960);
      expect(state.labels['goal'], 'of 16 h');
      expect(state.labels['ends'], 'Ends at ${AppFormatters.time(start.add(const Duration(hours: 16)))}');
      expect(state.labels['reached'], 'Target reached');
      expect(state.toMap()['active'], isTrue);
      expect(state.toMap()['startMillis'], start.millisecondsSinceEpoch);
    });

    test('starting and ending a fast in the app updates the widget', () async {
      final env = await environment();
      final gateway = _FakeHealthWidgetGateway();
      await create(env, gateway).start();

      final id = await env.fasting.start(targetMinutes: 12 * 60, at: testNow.subtract(const Duration(hours: 3)));
      await pumpEventQueue();
      expect(gateway.fasting.last.active, isTrue);

      await env.fasting.finish(id, at: testNow.subtract(const Duration(hours: 1)));
      await pumpEventQueue();
      expect(gateway.fasting.last.active, isFalse);
      expect(gateway.fasting.last.labels['hint'], 'Last fast: 2 h');
      expect(gateway.fasting, hasLength(3));
    });
  });

  group('weight widget', () {
    test('without weigh-ins it shows a hint to log', () async {
      final env = await environment();
      final gateway = _FakeHealthWidgetGateway();
      await create(env, gateway).start();

      final state = gateway.weight.single;
      expect(state.hasData, isFalse);
      expect(state.value, isNull);
      expect(state.progress, isNull);
      expect(state.status, 'Open the app to log your weight');
      expect(state.labels['title'], 'Weight');
      expect(state.toMap()['hasData'], isFalse);
    });

    test('progress, change and remaining amount are measured toward the target', () async {
      final env = await environment();
      await logWeights(env, [80, 79, 78.5]);
      await env.profile.save(const UserProfile(targetWeightKg: 75));
      final gateway = _FakeHealthWidgetGateway();
      await create(env, gateway).start();

      final state = gateway.weight.single;
      expect(state.value, '78.5');
      expect(state.unit, 'kg');
      expect(state.change, '-0.5 kg');
      expect(state.trend, WeightTrend.good);
      expect(state.progress, 30);
      expect(state.status, '3.5 kg to target');
      expect(state.reached, isFalse);
      expect(state.toMap()['trend'], 'good');
    });

    test('moving away from the target is marked as a bad trend', () async {
      final env = await environment();
      await logWeights(env, [80, 79, 79.6]);
      await env.profile.save(const UserProfile(targetWeightKg: 75));
      final gateway = _FakeHealthWidgetGateway();
      await create(env, gateway).start();

      expect(gateway.weight.single.trend, WeightTrend.bad);
      expect(gateway.weight.single.change, '+0.6 kg');
      expect(gateway.weight.single.progress, 8);
    });

    test('passing the target shows it as reached', () async {
      final env = await environment();
      await logWeights(env, [80, 78.5]);
      await env.profile.save(const UserProfile(targetWeightKg: 79));
      final gateway = _FakeHealthWidgetGateway();
      await create(env, gateway).start();

      final state = gateway.weight.single;
      expect(state.reached, isTrue);
      expect(state.progress, 100);
      expect(state.status, 'Target weight reached!');
    });

    test('a gain target counts progress upward', () async {
      final env = await environment();
      await logWeights(env, [60, 62]);
      await env.profile.save(const UserProfile(targetWeightKg: 65));
      final gateway = _FakeHealthWidgetGateway();
      await create(env, gateway).start();

      final state = gateway.weight.single;
      expect(state.progress, 40);
      expect(state.trend, WeightTrend.good);
      expect(state.status, '3 kg to target');
    });

    test('without a target it shows when the weight was logged', () async {
      final env = await environment();
      await logWeights(env, [70]);
      final gateway = _FakeHealthWidgetGateway();
      await create(env, gateway).start();

      final state = gateway.weight.single;
      expect(state.value, '70');
      expect(state.change, isNull);
      expect(state.progress, isNull);
      expect(state.trend, WeightTrend.neutral);
      expect(state.status, 'Logged ${AppFormatters.date(testNow.subtract(const Duration(days: 1)))}');
    });

    test('pounds are shown when chosen and a unit change resyncs the widget', () async {
      final env = await environment();
      await logWeights(env, [100]);
      final gateway = _FakeHealthWidgetGateway();
      await create(env, gateway).start();
      expect(gateway.weight.last.unit, 'kg');

      await env.appSettings.setWeightUnit(WeightUnit.pound);
      await pumpEventQueue();

      expect(gateway.weight.last.unit, 'lb');
      expect(gateway.weight.last.value, '220.5');
    });

    test('a new weigh-in updates the widget', () async {
      final env = await environment();
      final gateway = _FakeHealthWidgetGateway();
      await create(env, gateway).start();

      await env.weight.add(WeightLog.at(weightKg: 72.3, loggedAt: testNow));
      await pumpEventQueue();

      expect(gateway.weight.last.value, '72.3');
    });
  });

  test('unchanged widgets are not sent again', () async {
    final env = await environment();
    final gateway = _FakeHealthWidgetGateway();
    final service = create(env, gateway);
    await service.start();
    await service.refresh();
    await service.refresh();
    expect(gateway.fasting, hasLength(1));
    expect(gateway.weight, hasLength(1));
  });

  test('Arabic sends right to left labels', () async {
    final env = await environment(language: AppLanguage.arabic);
    Get.locale = const Locale('ar', 'SA');
    final gateway = _FakeHealthWidgetGateway();
    await create(env, gateway).start();
    expect(gateway.fasting.single.rtl, isTrue);
    expect(gateway.fasting.single.labels['title'], 'الصيام');
    expect(gateway.fasting.single.labels['idle'], 'لا يوجد صيام');
    expect(gateway.weight.single.rtl, isTrue);
    expect(gateway.weight.single.labels['title'], 'الوزن');
    expect(gateway.streak.single.rtl, isTrue);
    expect(gateway.streak.single.labels['title'], 'السلسلة');
  });

  test('nothing happens where widgets are not supported', () async {
    final env = await environment();
    final gateway = _FakeHealthWidgetGateway(isSupported: false);
    await create(env, gateway).start();
    expect(gateway.fasting, isEmpty);
    expect(gateway.weight, isEmpty);
    expect(gateway.streak, isEmpty);
  });

  test('a widget failure is logged and never breaks the app', () async {
    final env = await environment();
    final gateway = _FakeHealthWidgetGateway()..fail = true;
    final service = create(env, gateway);
    await service.start();
    expect(service.lastFasting, isNull);
    expect(service.lastWeight, isNull);
    expect(service.lastStreak, isNull);
    expect(logs, hasLength(3));
    expect(logs.join(), contains('Function: refreshStreak'));
    expect(logs.join(), contains('Service: HealthWidgetService'));
    expect(logs.join(), contains('Function: refreshFasting'));
    expect(logs.join(), contains('Function: refreshWeight'));
  });

  group('streak widget', () {
    test('sends today and the next two days with the weekly freeze', () async {
      final env = await environment();
      for (final day in [8, 9, 11]) {
        await env.entries.add(sampleEntry(at: DateTime(2026, 12, day, 12), calories: 500));
      }
      final gateway = _FakeHealthWidgetGateway();
      await create(env, gateway).start();

      final state = gateway.streak.single;
      expect(state.dayKey, 20261211);
      expect(state.longest, 3);
      expect(state.days, hasLength(3));
      final today = state.days[0];
      expect(today.current, 3);
      expect(today.done, isTrue);
      expect(today.atRisk, isFalse);
      expect(today.dots, 'mmmddfd');
      expect(today.weekdays, ['S', 'S', 'M', 'T', 'W', 'T', 'F']);
      expect(today.status, 'Logged today — streak safe');
      final tomorrow = state.days[1];
      expect(tomorrow.current, 3);
      expect(tomorrow.atRisk, isTrue);
      expect(tomorrow.dots, 'mmddfdp');
      expect(tomorrow.status, 'Log today to keep your streak going!');
      final later = state.days[2];
      expect(later.current, 3);
      expect(later.dots, 'mddfdfp');
      expect(state.labels['best'], 'Best 3 d');
      expect(state.labels['unit'], 'days');
      final map = state.toMap();
      expect(map['dayKey'], 20261211);
      expect(map['days'], isA<String>());
      expect(map['days'] as String, contains('"dots":"mmmddfd"'));
    });

    test('without logs it invites the first food', () async {
      final env = await environment();
      final gateway = _FakeHealthWidgetGateway();
      await create(env, gateway).start();
      final state = gateway.streak.single;
      expect(state.longest, 0);
      expect(state.days.first.current, 0);
      expect(state.days.first.dots, 'mmmmmmp');
      expect(state.days.first.status, isEmpty);
    });

    test('a new food entry updates the streak widget', () async {
      final env = await environment();
      final gateway = _FakeHealthWidgetGateway();
      await create(env, gateway).start();
      await env.entries.add(sampleEntry(at: DateTime(2026, 12, 11, 9), calories: 400));
      await pumpEventQueue();
      expect(gateway.streak, hasLength(2));
      expect(gateway.streak.last.days.first.current, 1);
      expect(gateway.streak.last.days.first.done, isTrue);
    });
  });
}
