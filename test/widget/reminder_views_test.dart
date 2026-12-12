import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/core/utils/day_key.dart';
import 'package:food_tracker/app/localization/app_language.dart';
import 'package:food_tracker/app/routes/app_routes.dart';
import 'package:food_tracker/data/models/reminder.dart';
import 'package:food_tracker/modules/body/views/water_view.dart';
import 'package:food_tracker/modules/home/home_controller.dart';
import 'package:food_tracker/modules/reminders/reminder_navigation.dart';
import 'package:food_tracker/modules/reminders/views/reminder_form_view.dart';
import 'package:food_tracker/modules/reminders/views/reminders_view.dart';
import 'package:get/get.dart';

import '../helpers/test_app.dart';
import '../helpers/test_environment.dart';

void main() {
  setUp(resetGetX);
  tearDown(Get.reset);

  Future<TestEnvironment> open(
    WidgetTester tester, {
    Future<void> Function(TestEnvironment environment)? seed,
    AppLanguage language = AppLanguage.english,
    bool notificationsAllowed = true,
  }) async {
    final environment = await TestEnvironment.create(language: language);
    environment.scheduler.enabled = notificationsAllowed;
    if (seed != null) await seed(environment);
    await environment.pumpApp(tester, language: language);
    await environment.pushRoute(tester, AppRoutes.reminders);
    return environment;
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    final formList = find.byKey(const ValueKey('reminder_form_list'));
    if (find.byKey(ValueKey(key)).evaluate().isEmpty && formList.evaluate().isNotEmpty) {
      await tester.dragUntilVisible(find.byKey(ValueKey(key)), formList, const Offset(0, -200));
    }
    await tester.ensureVisible(find.byKey(ValueKey(key)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey(key)), warnIfMissed: !key.startsWith('reminder_repeat_'));
    await tester.pumpAndSettle();
  }

  String textOf(WidgetTester tester, String key) => tester.widget<Text>(find.byKey(ValueKey(key))).data!;

  const water = Reminder(title: 'Water', hour: 9, minute: 0, repeat: ReminderRepeat.daily, kind: ReminderKind.water);

  testWidgets('settings opens reminders, which explains an empty list', (tester) async {
    final environment = await TestEnvironment.create();
    await environment.pumpApp(tester);
    Get.find<HomeController>().selectTab(3);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const ValueKey('settings_reminders')), 200);
    await tapKey(tester, 'settings_reminders');
    expect(find.byType(RemindersView), findsOneWidget);
    expect(find.byKey(const ValueKey('reminders_empty')), findsOneWidget);
    expect(find.byKey(const ValueKey('reminders_permission')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the permission banner asks for notifications and disappears once allowed', (tester) async {
    final environment = await open(tester, notificationsAllowed: false);
    expect(find.byKey(const ValueKey('reminders_permission')), findsOneWidget);
    await tapKey(tester, 'reminders_allow');
    expect(environment.scheduler.requestCalls, 1);
    expect(find.byKey(const ValueKey('reminders_permission')), findsNothing);
  });

  testWidgets('a denied permission keeps the banner and says how to fix it', (tester) async {
    final environment = await open(tester, notificationsAllowed: false);
    environment.scheduler.grantOnRequest = false;
    await tapKey(tester, 'reminders_allow');
    expect(find.byKey(const ValueKey('reminders_permission')), findsOneWidget);
    expect(find.text('Notifications are not allowed. Turn them on in the phone settings.'), findsOneWidget);
  });

  testWidgets('adding a reminder on chosen days schedules it', (tester) async {
    final environment = await open(tester);
    await tapKey(tester, 'reminders_add');
    expect(find.byType(ReminderFormView), findsOneWidget);
    expect(find.text('Time to drink water'), findsOneWidget);
    await tapKey(tester, 'reminder_kind_weight');
    expect(find.text('Time to record your weight'), findsOneWidget);
    await tapKey(tester, 'reminder_time');
    expect(find.byType(Dialog), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
    final chosenDay = DateTime.now().weekday == DateTime.saturday ? DateTime.sunday : DateTime.saturday;
    await tapKey(tester, 'reminder_repeat_weekdays');
    await tapKey(tester, 'reminder_day_$chosenDay');
    await tapKey(tester, 'reminder_save');
    expect(find.byType(RemindersView), findsOneWidget);
    final saved = (await environment.reminders.all()).single;
    expect(saved.kind, ReminderKind.weight);
    expect(saved.weekdays, containsAll([chosenDay, DateTime.now().weekday]));
    expect(find.text('Time to record your weight'), findsOneWidget);
    expect(environment.scheduler.pending.length, saved.weekdays.length);
    expect(textOf(tester, 'reminder_status_${saved.id}'), contains('Next:'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the form shows what is wrong instead of saving', (tester) async {
    final environment = await open(tester);
    await tapKey(tester, 'reminders_add');
    await tester.enterText(find.byKey(const ValueKey('reminder_title_field')), '   ');
    await tapKey(tester, 'reminder_save');
    expect(textOf(tester, 'reminder_form_error'), 'Enter a title.');
    expect(await environment.reminders.all(), isEmpty);
  });

  testWidgets('a one-time reminder is edited, switched off, deleted and restored', (tester) async {
    final tomorrow = DayKey.addDays(DayKey.today(), 1);
    late int id;
    final environment = await open(tester, seed: (environment) async => id = await environment.reminders.save(water));
    expect(find.byKey(ValueKey('reminder_$id')), findsOneWidget);
    await tapKey(tester, 'reminder_$id');
    expect(find.text('Edit reminder'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('reminder_body_field')), 'Two glasses');
    await tapKey(tester, 'reminder_repeat_once');
    expect(find.byKey(const ValueKey('reminder_date')), findsOneWidget);
    await tapKey(tester, 'reminder_save');
    final edited = (await environment.reminders.getById(id))!;
    expect(edited.repeat, ReminderRepeat.once);
    expect(edited.body, 'Two glasses');
    expect(edited.onceDayKey, anyOf(DayKey.today(), tomorrow));
    expect(environment.scheduler.pending.values.single.match, NotificationMatch.none);

    await tapKey(tester, 'reminder_switch_$id');
    expect((await environment.reminders.getById(id))!.enabled, isFalse);
    expect(environment.scheduler.pending, isEmpty);
    expect(textOf(tester, 'reminder_status_$id'), contains('Off'));

    await tapKey(tester, 'reminder_menu_$id');
    await tester.tap(find.byKey(const ValueKey('reminder_delete')));
    await tester.pumpAndSettle();
    expect(await environment.reminders.all(), isEmpty);
    expect(find.byKey(const ValueKey('reminders_empty')), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey('reminder_$id')), findsOneWidget);
  });

  testWidgets('the menu also opens the editor', (tester) async {
    late int id;
    await open(tester, seed: (environment) async => id = await environment.reminders.save(water));
    await tapKey(tester, 'reminder_menu_$id');
    await tester.tap(find.byKey(const ValueKey('reminder_edit')));
    await tester.pumpAndSettle();
    expect(find.byType(ReminderFormView), findsOneWidget);
    expect(find.text('Water'), findsOneWidget);
  });

  testWidgets('tapping a notification opens the matching screen', (tester) async {
    final environment = await TestEnvironment.create();
    await environment.pumpApp(tester);
    ReminderNavigation.open(ReminderKind.water);
    await tester.pumpAndSettle();
    expect(find.byType(WaterView), findsOneWidget);
    ReminderNavigation.open(ReminderKind.meal);
    await tester.pumpAndSettle();
    expect(find.byType(WaterView), findsNothing);
    expect(Get.find<HomeController>().currentIndex, ReminderNavigation.diaryTabIndex);
    expect(ReminderNavigation.routeFor(ReminderKind.custom), isNull);
    expect(ReminderNavigation.routeFor(ReminderKind.mealPrep), AppRoutes.planner);
  });

  testWidgets('reminders render right to left in Arabic', (tester) async {
    await open(
      tester,
      language: AppLanguage.arabic,
      notificationsAllowed: false,
      seed: (environment) => environment.reminders.save(
        water.copyWith(title: 'حان وقت شرب الماء', repeat: ReminderRepeat.weekdays, weekdays: {DateTime.saturday, DateTime.sunday}),
      ),
    );
    expect(Directionality.of(tester.element(find.byType(RemindersView))), TextDirection.rtl);
    expect(find.text('التذكيرات'), findsOneWidget);
    expect(find.text('السماح بالإشعارات'), findsOneWidget);
    await tapKey(tester, 'reminders_add');
    expect(find.text('تذكير جديد'), findsOneWidget);
    await tapKey(tester, 'reminder_repeat_weekdays');
    await tester.drag(find.byKey(const ValueKey('reminder_form_list')), const Offset(0, -1000));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
