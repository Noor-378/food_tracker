import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/utils/day_key.dart';
import 'package:food_tracker/app/localization/app_language.dart';
import 'package:food_tracker/app/routes/app_routes.dart';
import 'package:food_tracker/data/models/steps.dart';
import 'package:food_tracker/modules/steps/views/steps_view.dart';
import 'package:get/get.dart';

import '../helpers/test_app.dart';
import '../helpers/test_environment.dart';

void main() {
  setUp(resetGetX);
  tearDown(Get.reset);

  int today() => DayKey.today(now: DateTime.now());

  Future<TestEnvironment> create({
    StepsSettings? stored,
    Map<int, int> device = const {},
    Map<int, int> saved = const {},
    bool permission = true,
  }) async {
    final environment = await TestEnvironment.create();
    environment.stepsClock = DateTime.now;
    environment.stepsGateway
      ..permissionGranted = permission && stored != null && stored.enabled
      ..grantPermission = permission
      ..days = Map.of(device);
    if (stored != null) await environment.steps.saveSettings(stored);
    if (saved.isNotEmpty) await environment.steps.merge(saved);
    return environment;
  }

  Future<void> openSteps(WidgetTester tester, TestEnvironment environment, {AppLanguage language = AppLanguage.english}) async {
    await environment.pumpApp(tester, language: language);
    await environment.pushRoute(tester, AppRoutes.steps);
  }

  String textOf(WidgetTester tester, String key) => tester.widget<Text>(find.byKey(ValueKey(key))).data!;

  Future<void> tapVisible(WidgetTester tester, String key) async {
    final finder = find.byKey(ValueKey(key));
    if (finder.evaluate().isEmpty) {
      await tester.scrollUntilVisible(finder, 200, scrollable: find.byType(Scrollable).last);
    }
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey(key)));
    await tester.pumpAndSettle();
  }

  testWidgets('the steps screen explains the counter is off and turns it on', (tester) async {
    final environment = await create(device: {today(): 3200});
    await openSteps(tester, environment);

    expect(find.byKey(const ValueKey('steps_off_message')), findsOneWidget);
    expect(textOf(tester, 'steps_count'), '0');

    await tapVisible(tester, 'steps_turn_on');

    expect(find.byKey(const ValueKey('steps_off_message')), findsNothing);
    expect(textOf(tester, 'steps_count'), '3,200');
    expect(textOf(tester, 'steps_goal'), '/ 8,000 steps');
    expect(environment.stepsGateway.lastConfig!.enabled, isTrue);
    expect((await environment.steps.settings()).enabled, isTrue);
  });

  testWidgets('a denied permission shows an error and keeps the switch off', (tester) async {
    final environment = await create(permission: false);
    await openSteps(tester, environment);
    await tapVisible(tester, 'steps_enabled_switch');
    expect(find.text('Physical activity permission is needed to count steps'), findsOneWidget);
    expect(tester.widget<SwitchListTile>(find.byKey(const ValueKey('steps_enabled_switch'))).value, isFalse);
  });

  testWidgets('live steps update the screen while walking', (tester) async {
    final environment = await create(stored: const StepsSettings(enabled: true));
    await openSteps(tester, environment);
    environment.stepsGateway.emitLive(4321);
    await tester.pumpAndSettle();
    expect(textOf(tester, 'steps_count'), '4,321');
    environment.stepsGateway.emitLive(8001);
    await tester.pumpAndSettle();
    expect(textOf(tester, 'steps_status'), 'Daily goal reached!');
    await tester.pump(const Duration(seconds: 11));
    await tester.pumpAndSettle();
    expect(await environment.steps.stepsForDay(today()), 8001);
  });

  testWidgets('history shows totals, averages and the best day', (tester) async {
    final day = today();
    final environment = await create(
      stored: const StepsSettings(enabled: true, goal: 5000),
      saved: {DayKey.addDays(day, -1): 6000, DayKey.addDays(day, -2): 2000},
    );
    await openSteps(tester, environment);
    expect(textOf(tester, 'steps_total'), 'Total: 8,000 steps');
    expect(textOf(tester, 'steps_average'), 'Average on active days: 4,000 steps');
    expect(textOf(tester, 'steps_days_summary'), 'Active on 2 of 7 days · goal reached on 1');
    expect(find.byKey(const ValueKey('steps_best_day')), findsOneWidget);
  });

  testWidgets('the daily goal is validated and saved', (tester) async {
    final environment = await create(stored: const StepsSettings(enabled: true));
    await openSteps(tester, environment);
    await tapVisible(tester, 'steps_goal_tile');
    await tester.enterText(find.byKey(const ValueKey('steps_goal_field')), '50');
    await tester.tap(find.byKey(const ValueKey('steps_goal_submit')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a whole number between 100 and 100,000'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('steps_goal_field')), '10000');
    await tester.tap(find.byKey(const ValueKey('steps_goal_submit')));
    await tester.pumpAndSettle();
    expect((await environment.steps.settings()).goal, 10000);
    expect(environment.stepsGateway.lastConfig!.goal, 10000);
    expect(find.text('10,000 steps'), findsOneWidget);
  });

  testWidgets('the live notification switch and custom text reach the device', (tester) async {
    final environment = await create(stored: const StepsSettings(enabled: true));
    await openSteps(tester, environment);

    await tapVisible(tester, 'steps_notification_switch');
    expect(environment.stepsGateway.lastConfig!.notificationEnabled, isTrue);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('steps_notification_title')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.enterText(find.byKey(const ValueKey('steps_notification_title')), 'Morning walk');
    await tester.enterText(find.byKey(const ValueKey('steps_notification_body')), 'One more lap');
    await tapVisible(tester, 'steps_notification_save');
    expect(environment.stepsGateway.lastConfig!.notificationTitle, 'Morning walk');
    expect(environment.stepsGateway.lastConfig!.notificationBody, 'One more lap');

    await tapVisible(tester, 'steps_notification_reset');
    expect(environment.stepsGateway.lastConfig!.notificationTitle, 'Step counter');
    expect((await environment.steps.settings()).notificationTitle, '');
  });

  testWidgets('the goal notification title can be customised and reset', (tester) async {
    final environment = await create(stored: const StepsSettings(enabled: true));
    await openSteps(tester, environment);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('steps_congrats_title')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.enterText(find.byKey(const ValueKey('steps_congrats_title')), 'Champion!');
    await tapVisible(tester, 'steps_congrats_save');
    expect(environment.stepsGateway.lastConfig!.congratsTitle, 'Champion!');
    expect((await environment.steps.settings()).congratsTitle, 'Champion!');

    await tapVisible(tester, 'steps_congrats_reset');
    expect(environment.stepsGateway.lastConfig!.congratsTitle, 'Goal reached! 🎉');
    expect((await environment.steps.settings()).congratsTitle, '');
  });

  testWidgets('manual steps are added for a chosen day and counted in the total', (tester) async {
    final day = today();
    final environment = await create(stored: const StepsSettings(enabled: true), saved: {day: 1000});
    await openSteps(tester, environment);
    expect(find.byKey(const ValueKey('steps_manual_empty')), findsOneWidget);

    await tapVisible(tester, 'steps_manual_open');
    await tester.enterText(find.byKey(const ValueKey('steps_manual_count')), '0');
    await tester.tap(find.byKey(const ValueKey('steps_manual_submit')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a whole number between 1 and 100,000'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('steps_manual_count')), '2500');
    await tester.tap(find.byKey(const ValueKey('steps_manual_submit')));
    await tester.pumpAndSettle();
    expect(await environment.steps.manualStepsForDay(day), 2500);
    expect(find.text('+2,500 steps'), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const ValueKey('steps_count')), -200, scrollable: find.byType(Scrollable).last);
    expect(textOf(tester, 'steps_count'), '3,500');
  });

  testWidgets('a manual record can be added for an earlier day from the date picker', (tester) async {
    final environment = await create(stored: const StepsSettings(enabled: true));
    await openSteps(tester, environment);
    await tapVisible(tester, 'steps_manual_open');
    await tester.tap(find.byKey(const ValueKey('steps_manual_date')));
    await tester.pumpAndSettle();
    final yesterday = DayKey.toDate(DayKey.addDays(today(), -1));
    if (yesterday.month != DateTime.now().month) {
      await tester.tap(find.byTooltip('Previous month'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('${yesterday.day}').last);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('steps_manual_count')), '4000');
    await tester.tap(find.byKey(const ValueKey('steps_manual_submit')));
    await tester.pumpAndSettle();
    expect(await environment.steps.manualStepsForDay(DayKey.addDays(today(), -1)), 4000);
    expect(await environment.steps.manualStepsForDay(today()), 0);
  });

  testWidgets('deleting a manual record can be undone', (tester) async {
    final environment = await create(stored: const StepsSettings(enabled: true));
    final id = await environment.steps.addManual(StepEntry(dayKey: today(), steps: 700));
    await openSteps(tester, environment);
    await tapVisible(tester, 'steps_manual_delete_$id');
    expect(await environment.steps.manualStepsForDay(today()), 0);
    expect(find.byKey(ValueKey('steps_manual_$id')), findsNothing);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(await environment.steps.manualStepsForDay(today()), 700);
    expect(find.byKey(ValueKey('steps_manual_$id')), findsOneWidget);
  });

  testWidgets('turning the counter off disables the notification switch', (tester) async {
    final environment = await create(stored: const StepsSettings(enabled: true, notificationEnabled: true));
    await openSteps(tester, environment);
    await tapVisible(tester, 'steps_enabled_switch');
    expect(environment.stepsGateway.lastConfig!.enabled, isFalse);
    final notification = tester.widget<SwitchListTile>(find.byKey(const ValueKey('steps_notification_switch')));
    expect(notification.value, isFalse);
    expect(notification.onChanged, isNull);
  });

  testWidgets('the dashboard hides steps while the counter is off', (tester) async {
    final environment = await create();
    await environment.pumpApp(tester);
    expect(find.byKey(const ValueKey('dashboard_steps')), findsNothing);
  });

  testWidgets('the dashboard shows today\'s steps and opens the steps screen', (tester) async {
    final environment = await create(stored: const StepsSettings(enabled: true), saved: {today(): 1234});
    await environment.pumpApp(tester);
    await tester.scrollUntilVisible(find.byKey(const ValueKey('dashboard_steps')), 200, scrollable: find.byType(Scrollable).first);
    expect(textOf(tester, 'dashboard_steps_count'), '1,234');
    await tapVisible(tester, 'dashboard_steps_open');
    expect(find.byType(StepsView), findsOneWidget);
  });

  testWidgets('settings opens the steps screen', (tester) async {
    final environment = await create();
    await environment.pumpApp(tester);
    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Settings')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const ValueKey('settings_steps')), 200, scrollable: find.byType(Scrollable).last);
    await tapVisible(tester, 'settings_steps');
    expect(find.byType(StepsView), findsOneWidget);
  });

  testWidgets('reports show the steps of the selected period', (tester) async {
    final day = today();
    final environment = await create(
      stored: const StepsSettings(enabled: true, goal: 5000),
      saved: {day: 5000, DayKey.addDays(day, -1): 3000, DayKey.addDays(day, -8): 1000},
    );
    await environment.pumpApp(tester);
    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Statistics')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const ValueKey('stats_steps')), 200, scrollable: find.byType(Scrollable).last);
    expect(textOf(tester, 'stats_steps_total'), '8,000 steps');
    expect(textOf(tester, 'stats_steps_average'), '4,000 steps');
    expect(textOf(tester, 'stats_steps_goal_days'), '1 of 7');
    expect(textOf(tester, 'stats_steps_vs_previous'), '+7,000 steps');
  });

  testWidgets('reports hide steps when the counter was never used', (tester) async {
    final environment = await create();
    await environment.pumpApp(tester);
    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Statistics')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('stats_steps')), findsNothing);
  });

  testWidgets('the steps screen renders in Arabic right to left', (tester) async {
    final environment = await create(stored: const StepsSettings(enabled: true), saved: {today(): 2500});
    await openSteps(tester, environment, language: AppLanguage.arabic);
    expect(find.text('الخطوات'), findsWidgets);
    expect(Directionality.of(tester.element(find.byKey(const ValueKey('steps_today')))), TextDirection.rtl);
    expect(tester.takeException(), isNull);
  });
}
