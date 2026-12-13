import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/services/streak_reminder_service.dart';
import 'package:food_tracker/app/core/utils/app_formatters.dart';
import 'package:food_tracker/app/localization/app_language.dart';
import 'package:food_tracker/app/routes/app_routes.dart';
import 'package:food_tracker/data/models/streak_reminder.dart';
import 'package:food_tracker/modules/reminders/streak_reminder_controller.dart';
import 'package:get/get.dart';

import '../helpers/test_app.dart';
import '../helpers/test_environment.dart';

void main() {
  setUp(resetGetX);
  tearDown(Get.reset);

  Future<TestEnvironment> open(
    WidgetTester tester, {
    AppLanguage language = AppLanguage.english,
    bool notificationsAllowed = true,
  }) async {
    final environment = await TestEnvironment.create(language: language);
    environment.scheduler.enabled = notificationsAllowed;
    await environment.pumpApp(tester, language: language);
    await environment.pushRoute(tester, AppRoutes.reminders);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('streak_reminder_save')),
      200,
      scrollable: find.descendant(of: find.byKey(const ValueKey('reminders_list')), matching: find.byType(Scrollable)).first,
    );
    await tester.pumpAndSettle();
    return environment;
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(ValueKey(key)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey(key)));
    await tester.pumpAndSettle();
  }

  Future<StreakReminderSettings> stored(TestEnvironment environment) async =>
      StreakReminderSettings.fromJson(await environment.appSettings.getValue(StreakReminderSettings.storageKey));

  String textOf(WidgetTester tester, String key) => tester.widget<Text>(find.byKey(ValueKey(key))).data!;

  testWidgets('the card sits at the end of the reminders screen with its defaults', (tester) async {
    await open(tester);
    expect(find.byKey(const ValueKey('streak_reminder_card')), findsOneWidget);
    expect(find.text('Streak reminder'), findsOneWidget);
    expect(tester.widget<Switch>(find.byKey(const ValueKey('streak_reminder_switch'))).value, isTrue);
    expect(find.text(AppFormatters.time(DateTime(2024, 1, 1, 20))), findsOneWidget);
    expect(textOf(tester, 'streak_reminder_next'), startsWith('Next'));
    expect(find.text("Don't lose your streak 🔥"), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('custom title and description are saved and reset to default', (tester) async {
    final environment = await open(tester);
    await tester.enterText(find.byKey(const ValueKey('streak_reminder_title_field')), 'Come back!');
    await tester.enterText(find.byKey(const ValueKey('streak_reminder_body_field')), 'Day {streak} is waiting');
    await tapKey(tester, 'streak_reminder_save');
    expect(find.text('Streak reminder saved'), findsOneWidget);
    expect((await stored(environment)).title, 'Come back!');
    expect((await stored(environment)).body, 'Day {streak} is waiting');
    await tapKey(tester, 'streak_reminder_reset');
    expect((await stored(environment)).hasCustomTitle, isFalse);
    expect((await stored(environment)).hasCustomBody, isFalse);
  });

  testWidgets('the switch turns the reminder off and asks for permission to turn it on', (tester) async {
    final environment = await open(tester, notificationsAllowed: false);
    await tapKey(tester, 'streak_reminder_switch');
    expect((await stored(environment)).enabled, isFalse);
    expect(textOf(tester, 'streak_reminder_next'), 'Off');
    expect(tester.widget<FilledButton>(find.byKey(const ValueKey('streak_reminder_save'))).onPressed, isNull);
    await tapKey(tester, 'streak_reminder_switch');
    expect(environment.scheduler.requestCalls, greaterThanOrEqualTo(1));
    expect((await stored(environment)).enabled, isTrue);
  });

  testWidgets('a new time is saved and shown, and the started service reschedules', (tester) async {
    final environment = await open(tester);
    await Get.find<StreakReminderService>().start();
    await tapKey(tester, 'streak_reminder_time');
    expect(find.byType(TimePickerDialog), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await Get.find<StreakReminderController>().setTime(21, 30);
    await tester.pumpAndSettle();
    expect(find.text(AppFormatters.time(DateTime(2024, 1, 1, 21, 30))), findsOneWidget);
    expect((await stored(environment)).hour, 21);
    final pending = environment.scheduler.pending.values.where((item) => StreakReminderPlanner.isStreakId(item.id));
    expect(pending, isNotEmpty);
    expect(pending.every((item) => item.firstAt.hour == 21 && item.firstAt.minute == 30), isTrue);
  });

  testWidgets('the card renders right to left in Arabic', (tester) async {
    await open(tester, language: AppLanguage.arabic);
    expect(find.text('تذكير السلسلة'), findsOneWidget);
    expect(Directionality.of(tester.element(find.byKey(const ValueKey('streak_reminder_card')))), TextDirection.rtl);
    expect(tester.takeException(), isNull);
  });
}
