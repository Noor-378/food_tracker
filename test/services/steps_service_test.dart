import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/services/app_logger.dart';
import 'package:food_tracker/app/core/services/steps_service.dart';
import 'package:food_tracker/app/localization/app_language.dart';
import 'package:food_tracker/app/localization/app_translations.dart';
import 'package:food_tracker/data/models/steps.dart';
import 'package:get/get.dart';

import '../helpers/fake_steps_gateway.dart';
import '../helpers/test_environment.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<String> logs;
  late LogSink originalSink;

  setUp(() {
    Get.addTranslations(AppTranslations().keys);
    Get.locale = const Locale('en', 'US');
    logs = [];
    originalSink = AppLogger.sink;
    AppLogger.sink = logs.add;
  });

  tearDown(() => AppLogger.sink = originalSink);

  Future<(StepsService, FakeStepsGateway, TestEnvironment)> startService({
    FakeStepsGateway? gateway,
    StepsSettings? stored,
    AppLanguage language = AppLanguage.english,
  }) async {
    final environment = await TestEnvironment.create(language: language);
    if (stored != null) await environment.steps.saveSettings(stored);
    final fake = gateway ?? FakeStepsGateway();
    final service = StepsService(
      repository: environment.steps,
      gateway: fake,
      settingsService: environment.settings,
      notifier: environment.notifier,
      clock: () => testNow,
      persistDelay: Duration.zero,
    );
    addTearDown(service.onClose);
    await service.start();
    return (service, fake, environment);
  }

  test('does nothing on the device while the counter is off', () async {
    final (service, gateway, _) = await startService();
    expect(service.settings.enabled, isFalse);
    expect(gateway.configs, isEmpty);
    expect(gateway.liveListeners, 0);
  });

  test('turning on asks for permission, configures the device and imports steps', () async {
    final gateway = FakeStepsGateway()..days = {testToday: 1500, 20261210: 7000};
    final (service, _, environment) = await startService(gateway: gateway);

    expect(await service.setEnabled(true), StepsActionResult.done);

    expect(gateway.permissionRequests, [true]);
    expect(gateway.lastConfig!.enabled, isTrue);
    expect(gateway.lastConfig!.notificationEnabled, isFalse);
    expect((await environment.steps.settings()).enabled, isTrue);
    expect(await environment.steps.stepsForDay(20261210), 7000);
    expect(service.liveStepsFor(testToday), 1500);
    expect(gateway.liveListeners, 1);
  });

  test('a denied permission keeps the counter off', () async {
    final gateway = FakeStepsGateway(grantPermission: false);
    final (service, _, environment) = await startService(gateway: gateway);
    expect(await service.setEnabled(true), StepsActionResult.permissionDenied);
    expect(service.settings.enabled, isFalse);
    expect((await environment.steps.settings()).enabled, isFalse);
    expect(gateway.configs, isEmpty);
  });

  test('a device without a step sensor reports unsupported', () async {
    final (service, _, _) = await startService(gateway: FakeStepsGateway(supported: false));
    expect(await service.setEnabled(true), StepsActionResult.unsupported);
    expect(service.settings.enabled, isFalse);
  });

  test('live steps update immediately and are saved for today', () async {
    final (service, gateway, environment) = await startService();
    await service.setEnabled(true);
    gateway.emitLive(2345);
    await pumpEventQueue();
    expect(service.liveStepsFor(testToday), 2345);
    expect(service.liveStepsFor(20261210), isNull);
    expect(await environment.steps.stepsForDay(testToday), 2345);
  });

  test('turning off stops the device counter and live updates', () async {
    final (service, gateway, environment) = await startService();
    await service.setEnabled(true);
    expect(await service.setEnabled(false), StepsActionResult.done);
    expect(gateway.lastConfig!.enabled, isFalse);
    expect(gateway.liveListeners, 0);
    expect(service.liveStepsFor(testToday), isNull);
    expect((await environment.steps.settings()).enabled, isFalse);
  });

  test('starting with the counter on configures and syncs right away', () async {
    final gateway = FakeStepsGateway(permissionGranted: true)..days = {testToday: 900};
    final (service, _, environment) = await startService(
      gateway: gateway,
      stored: const StepsSettings(enabled: true),
    );
    expect(gateway.lastConfig!.enabled, isTrue);
    expect(await environment.steps.stepsForDay(testToday), 900);
    expect(service.isActive, isTrue);
  });

  test('the live notification needs notification permission', () async {
    final gateway = FakeStepsGateway(grantNotifications: false);
    final (service, _, _) = await startService(gateway: gateway);
    await service.setEnabled(true);
    expect(await service.setNotificationEnabled(true), StepsActionResult.notificationDenied);
    expect(service.settings.notificationEnabled, isFalse);

    gateway.grantNotifications = true;
    expect(await service.setNotificationEnabled(true), StepsActionResult.done);
    expect(gateway.lastConfig!.notificationEnabled, isTrue);
    expect(service.status.serviceRunning, isTrue);
  });

  test('empty notification text uses translated defaults and custom text is kept', () async {
    final (service, gateway, _) = await startService();
    await service.setEnabled(true);
    expect(gateway.lastConfig!.notificationTitle, 'Step counter');
    expect(gateway.lastConfig!.notificationBody, 'Keep moving, every step counts!');

    await service.saveNotificationText(title: '  Daily walk ', body: 'Almost there');
    expect(gateway.lastConfig!.notificationTitle, 'Daily walk');
    expect(gateway.lastConfig!.notificationBody, 'Almost there');
    expect(gateway.lastConfig!.labels['unit'], 'steps');
  });

  test('the widget is told the app language direction and goal', () async {
    Get.locale = const Locale('ar', 'SA');
    final (service, gateway, _) = await startService(language: AppLanguage.arabic);
    await service.setEnabled(true);
    await service.saveGoal(12000);
    expect(gateway.lastConfig!.rtl, isTrue);
    expect(gateway.lastConfig!.goal, 12000);
    expect(gateway.lastConfig!.labels['title'], 'الخطوات');
  });

  test('the goal notification uses a default title until a custom one is saved', () async {
    final (service, gateway, environment) = await startService();
    await service.setEnabled(true);
    expect(gateway.lastConfig!.congratsTitle, 'Goal reached! 🎉');
    expect(gateway.lastConfig!.congratsBody, 'You walked 8,000 steps today. Great job!');

    expect(await service.saveCongratsTitle('  You did it '), StepsActionResult.done);
    expect(gateway.lastConfig!.congratsTitle, 'You did it');
    expect((await environment.steps.settings()).congratsTitle, 'You did it');

    await service.saveGoal(12000);
    expect(gateway.lastConfig!.congratsBody, 'You walked 12,000 steps today. Great job!');
    expect(gateway.lastConfig!.toMap()['congratsTitle'], 'You did it');
  });

  test('today\'s manual steps are sent to the device for the widget and notification', () async {
    final (service, gateway, environment) = await startService();
    await service.setEnabled(true);
    expect(gateway.lastConfig!.manualSteps, 0);
    await environment.steps.addManual(const StepEntry(dayKey: testToday, steps: 2500));
    await environment.steps.addManual(const StepEntry(dayKey: 20261210, steps: 999));
    await pumpEventQueue();
    expect(gateway.lastConfig!.manualDay, testToday);
    expect(gateway.lastConfig!.manualSteps, 2500);
    expect(gateway.lastConfig!.toMap()['manualSteps'], 2500);
  });

  test('an invalid goal is refused', () async {
    final (service, _, _) = await startService();
    expect(await service.saveGoal(10), StepsActionResult.failed);
    expect(service.settings.goal, StepsSettings.defaultGoal);
  });

  test('a sensor read failure is logged and never breaks the app', () async {
    final gateway = FakeStepsGateway()..failOnRead = true;
    final (service, _, _) = await startService(gateway: gateway);
    expect(await service.setEnabled(true), StepsActionResult.done);
    expect(logs.single, contains('Service: StepsService'));
    expect(logs.single, contains('Function: sync'));
  });
}
