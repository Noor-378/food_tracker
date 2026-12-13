import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/utils/day_key.dart';
import 'package:food_tracker/app/localization/app_language.dart';
import 'package:food_tracker/app/routes/app_routes.dart';
import 'package:food_tracker/modules/home/home_controller.dart';
import 'package:food_tracker/modules/statistics/views/achievements_view.dart';
import 'package:food_tracker/modules/statistics/views/statistics_view.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../helpers/test_app.dart';
import '../helpers/test_environment.dart';

void main() {
  setUpAll(initializeDateFormatting);
  setUp(resetGetX);
  tearDown(Get.reset);

  int today() => DayKey.today();

  int daysAgo(int days) => DayKey.addDays(today(), -days);

  DateTime noonOf(int dayKey) {
    final date = DayKey.toDate(dayKey);
    return DateTime(date.year, date.month, date.day, 12);
  }

  Future<void> logFood(TestEnvironment environment, List<int> days) async {
    for (final day in days) {
      await environment.entries.add(sampleEntry(at: noonOf(day), calories: 500));
    }
  }

  Future<TestEnvironment> openStatistics(
    WidgetTester tester, {
    Future<void> Function(TestEnvironment environment)? data,
    AppLanguage language = AppLanguage.english,
  }) async {
    final environment = await TestEnvironment.create(language: language);
    if (data != null) await data(environment);
    await environment.pumpApp(tester, language: language);
    Get.find<HomeController>().selectTab(2);
    await tester.pumpAndSettle();
    expect(find.byType(StatisticsView), findsOneWidget);
    return environment;
  }

  Future<void> reveal(WidgetTester tester, String key, String list) async {
    await tester.scrollUntilVisible(
      find.byKey(ValueKey(key)),
      200,
      scrollable: find.descendant(of: find.byKey(ValueKey(list)), matching: find.byType(Scrollable)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(ValueKey(key)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey(key)));
    await tester.pumpAndSettle();
  }

  String textOf(WidgetTester tester, String key) => tester.widget<Text>(find.byKey(ValueKey(key))).data!;

  testWidgets('the statistics streak card shows only the values and the week dots', (tester) async {
    await openStatistics(tester, data: (environment) => logFood(environment, [today(), daysAgo(2), daysAgo(3)]));
    await reveal(tester, 'streak_current', 'stats_list');
    expect(textOf(tester, 'streak_current'), '3 d');
    expect(find.byKey(ValueKey('streak_dot_${today()}_done')), findsOneWidget);
    expect(find.byKey(ValueKey('streak_dot_${daysAgo(1)}_frozen')), findsOneWidget);
    expect(find.byKey(const ValueKey('streak_at_risk')), findsNothing);
    expect(find.byKey(const ValueKey('streak_freeze')), findsNothing);
    expect(find.byKey(const ValueKey('streak_chip_water')), findsNothing);
    expect(find.byKey(const ValueKey('streak_chip_calories')), findsNothing);
    await tapKey(tester, 'stats_streak_calendar');
    await reveal(tester, 'streak_freeze', 'cal_list');
    expect(textOf(tester, 'streak_freeze'), startsWith('Freeze used on'));
    expect(textOf(tester, 'streak_current'), '3 d');
    expect(tester.takeException(), isNull);
  });

  testWidgets('a streak waiting for today shows the reminder in the calendar only', (tester) async {
    await openStatistics(tester, data: (environment) => logFood(environment, [daysAgo(1), daysAgo(2)]));
    await reveal(tester, 'streak_current', 'stats_list');
    expect(textOf(tester, 'streak_current'), '2 d');
    expect(find.byKey(ValueKey('streak_dot_${today()}_pending')), findsOneWidget);
    expect(find.byKey(const ValueKey('streak_at_risk')), findsNothing);
    await tapKey(tester, 'stats_streak_calendar');
    await reveal(tester, 'streak_at_risk', 'cal_list');
    expect(find.byKey(const ValueKey('streak_at_risk')), findsOneWidget);
  });

  testWidgets('the badges card opens achievements and clears new badges', (tester) async {
    await openStatistics(tester, data: (environment) => logFood(environment, [today(), daysAgo(1), daysAgo(2)]));
    await reveal(tester, 'badges_card', 'stats_list');
    expect(textOf(tester, 'badges_earned_count'), startsWith('2 of'));
    expect(find.byKey(const ValueKey('badges_new_count')), findsOneWidget);
    expect(find.byKey(const ValueKey('badge_foodStreak_3')), findsOneWidget);
    expect(find.byKey(const ValueKey('badges_next')), findsOneWidget);
    await tapKey(tester, 'badges_open');
    expect(find.byType(AchievementsView), findsOneWidget);
    expect(textOf(tester, 'achievements_food_streak'), '3 d');
    await reveal(tester, 'tracker_streak_food_current', 'achievements_list');
    expect(textOf(tester, 'tracker_streak_food_current'), '3 d');
    await reveal(tester, 'tracker_streak_journal', 'achievements_list');
    await reveal(tester, 'badge_foodStreak_7', 'achievements_list');
    expect(textOf(tester, 'badge_foodStreak_7_status'), '3/7');
    expect(find.byKey(const ValueKey('badge_new_foodStreak_3')), findsOneWidget);
    await tapKey(tester, 'badge_foodStreak_7');
    expect(find.byKey(const ValueKey('badge_sheet')), findsOneWidget);
    expect(find.text('3 of 7'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    await tapKey(tester, 'badge_foodStreak_3');
    expect(find.byKey(const ValueKey('badge_sheet_earned')), findsOneWidget);
    Get.back<void>();
    await tester.pumpAndSettle();
    await reveal(tester, 'badge_new_entries_1', 'achievements_list');
    Get.back<void>();
    await tester.pumpAndSettle();
    expect(find.byType(StatisticsView), findsOneWidget);
    await reveal(tester, 'badges_card', 'stats_list');
    expect(find.byKey(const ValueKey('badges_new_count')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('without data the badges card invites the first log', (tester) async {
    await openStatistics(tester);
    await reveal(tester, 'badges_card', 'stats_list');
    expect(find.byKey(const ValueKey('badges_none')), findsOneWidget);
    expect(textOf(tester, 'badges_earned_count'), startsWith('0 of'));
  });

  testWidgets('the calendar marks the frozen day', (tester) async {
    final environment = await openStatistics(
      tester,
      data: (environment) => logFood(environment, [today(), daysAgo(2)]),
    );
    if (DayKey.toDate(daysAgo(1)).month != DayKey.toDate(today()).month) return;
    await environment.pushRoute(tester, AppRoutes.calendar);
    expect(find.byKey(const ValueKey('cal_legend_frozen')), findsOneWidget);
    expect(
      find.descendant(of: find.byKey(ValueKey('cal_day_${daysAgo(1)}')), matching: find.byIcon(Icons.ac_unit)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: find.byKey(ValueKey('cal_day_${today()}')), matching: find.byIcon(Icons.ac_unit)),
      findsNothing,
    );
  });

  testWidgets('achievements render right to left in Arabic', (tester) async {
    final environment = await openStatistics(
      tester,
      data: (environment) => logFood(environment, [today(), daysAgo(1), daysAgo(2)]),
      language: AppLanguage.arabic,
    );
    await environment.pushRoute(tester, AppRoutes.achievements);
    expect(find.text('الإنجازات'), findsOneWidget);
    expect(Directionality.of(tester.element(find.byKey(const ValueKey('achievements_header')))), TextDirection.rtl);
    await reveal(tester, 'badge_category_journal', 'achievements_list');
    expect(tester.takeException(), isNull);
  });
}
