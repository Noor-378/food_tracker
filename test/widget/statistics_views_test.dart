import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/utils/day_key.dart';
import 'package:food_tracker/app/localization/app_language.dart';
import 'package:food_tracker/app/routes/app_routes.dart';
import 'package:food_tracker/data/models/nutrition_goal.dart';
import 'package:food_tracker/modules/food_diary/food_diary_controller.dart';
import 'package:food_tracker/modules/home/home_controller.dart';
import 'package:food_tracker/modules/statistics/views/calendar_view.dart';
import 'package:food_tracker/modules/statistics/views/statistics_view.dart';
import 'package:get/get.dart';

import '../helpers/test_app.dart';
import '../helpers/test_environment.dart';

void main() {
  setUp(resetGetX);
  tearDown(Get.reset);

  DateTime daysAgo(int days, {int hour = 12}) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day - days, hour);
  }

  Future<void> seed(TestEnvironment environment) async {
    await environment.goals.saveFrom(NutritionGoal(effectiveFromDayKey: DayKey.addDays(DayKey.today(), -60), calories: 2000));
    await environment.entries.add(sampleEntry(title: 'Oatmeal', at: daysAgo(0, hour: 8), calories: 2000, protein: 80));
    await environment.entries.add(sampleEntry(title: 'Oatmeal', at: daysAgo(1, hour: 8), calories: 1000, protein: 40));
    await environment.entries.add(sampleEntry(title: 'Mystery', mealType: null, at: daysAgo(1, hour: 9), calories: null));
    await environment.entries.add(sampleEntry(title: 'Pasta', at: daysAgo(8), calories: 1500, protein: 50));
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

  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(ValueKey(key)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey(key)));
    await tester.pumpAndSettle();
  }

  String textOf(WidgetTester tester, String key) => tester.widget<Text>(find.byKey(ValueKey(key))).data!;

  Future<void> reveal(WidgetTester tester, String key, {String list = 'stats_list'}) async {
    await tester.scrollUntilVisible(
      find.byKey(ValueKey(key)),
      200,
      scrollable: find.descendant(of: find.byKey(ValueKey(list)), matching: find.byType(Scrollable)),
    );
    await tester.ensureVisible(find.byKey(ValueKey(key)));
    await tester.pumpAndSettle();
  }

  testWidgets('an empty week explains that nothing was logged', (tester) async {
    await openStatistics(tester);
    expect(textOf(tester, 'stats_tracked_days'), '0 of 7');
    expect(find.byKey(const ValueKey('stats_empty')), findsOneWidget);
    expect(find.byKey(const ValueKey('stats_calories_chart')), findsNothing);
    expect(find.byKey(const ValueKey('stats_meals')), findsNothing);
    await reveal(tester, 'streak_current');
    expect(textOf(tester, 'streak_current'), '0 d');
    expect(tester.takeException(), isNull);
  });

  testWidgets('the week summary never treats missing calories as zero', (tester) async {
    await openStatistics(tester, data: seed);
    expect(textOf(tester, 'stats_tracked_days'), '2 of 7');
    expect(textOf(tester, 'stats_entries'), '3');
    expect(textOf(tester, 'stats_avg_calories'), contains('2,000'));
    expect(textOf(tester, 'stats_incomplete'), contains('1'));
    expect(textOf(tester, 'stats_goal_days'), '1 of 1');
    expect(find.byKey(const ValueKey('stats_calories_chart')), findsOneWidget);
    await reveal(tester, 'stats_avg_protein');
    expect(textOf(tester, 'stats_avg_protein'), contains('62.5'));
    await reveal(tester, 'stats_compare_calories');
    expect(textOf(tester, 'stats_compare_days'), '+1');
    expect(textOf(tester, 'stats_compare_calories'), contains('+500'));
    await reveal(tester, 'stats_meal_none');
    expect(textOf(tester, 'stats_meal_breakfast'), contains('100%'));
    expect(textOf(tester, 'stats_meal_none'), isNot(contains('%')));
    await reveal(tester, 'stats_top_0');
    expect(find.text('1. Oatmeal'), findsOneWidget);
    expect(textOf(tester, 'stats_top_0'), '2×');
    await reveal(tester, 'streak_current');
    expect(textOf(tester, 'streak_current'), '2 d');
    expect(tester.takeException(), isNull);
  });

  testWidgets('switching to 30 days includes older entries', (tester) async {
    await openStatistics(tester, data: seed);
    await tester.tap(find.text('30 days'));
    await tester.pumpAndSettle();
    expect(textOf(tester, 'stats_tracked_days'), '3 of 30');
    expect(textOf(tester, 'stats_goal_days'), '1 of 2');
  });

  testWidgets('without a calorie goal the summary asks for one', (tester) async {
    await openStatistics(tester, data: (environment) => environment.entries.add(sampleEntry(at: DateTime.now())));
    expect(find.byKey(const ValueKey('stats_no_goal')), findsOneWidget);
    expect(find.byKey(const ValueKey('stats_goal_days')), findsNothing);
  });

  testWidgets('a new entry refreshes the statistics', (tester) async {
    final environment = await openStatistics(tester, data: seed);
    await environment.entries.add(sampleEntry(at: daysAgo(2), calories: 1900));
    await tester.pumpAndSettle();
    expect(textOf(tester, 'stats_tracked_days'), '3 of 7');
  });

  testWidgets('the calendar shows day statuses and opens the diary on the chosen day', (tester) async {
    await openStatistics(tester, data: seed);
    await tapKey(tester, 'stats_open_calendar');
    expect(find.byType(CalendarView), findsOneWidget);
    final today = DayKey.today();
    expect(find.byKey(ValueKey('cal_dot_${today}_achieved')), findsOneWidget);
    expect(textOf(tester, 'streak_current'), '2 d');
    await reveal(tester, 'cal_open_diary', list: 'cal_list');
    expect(find.text('Today'), findsWidgets);
    expect(textOf(tester, 'cal_status'), 'Goal met');
    expect(find.byKey(const ValueKey('cal_goal')), findsOneWidget);

    final yesterday = DayKey.addDays(today, -1);
    final target = yesterday ~/ 100 == today ~/ 100 ? yesterday : today;
    if (target == yesterday) {
      expect(find.byKey(ValueKey('cal_dot_${yesterday}_incomplete')), findsOneWidget);
      await tapKey(tester, 'cal_day_$yesterday');
      await reveal(tester, 'cal_open_diary', list: 'cal_list');
      expect(textOf(tester, 'cal_status'), 'Calories incomplete');
      expect(textOf(tester, 'cal_entries'), '2');
      expect(find.byKey(const ValueKey('cal_missing')), findsOneWidget);
    }

    await tapKey(tester, 'cal_open_diary');
    expect(find.byType(CalendarView), findsNothing);
    expect(Get.find<HomeController>().currentIndex, 1);
    expect(Get.find<FoodDiaryController>().selectedDayKey, target);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the calendar moves between months and back to today', (tester) async {
    final environment = await TestEnvironment.create();
    await environment.pumpApp(tester);
    await environment.pushRoute(tester, AppRoutes.calendar);
    final label = textOf(tester, 'cal_month_label');
    final nextButton = find.byKey(const ValueKey('cal_next'));
    expect(tester.widget<IconButton>(nextButton).onPressed, isNull);
    await tapKey(tester, 'cal_prev');
    expect(textOf(tester, 'cal_month_label'), isNot(label));
    expect(find.byKey(const ValueKey('cal_nothing')), findsOneWidget);
    expect(tester.widget<IconButton>(nextButton).onPressed, isNotNull);
    await tester.tap(find.byKey(const ValueKey('cal_today')));
    await tester.pumpAndSettle();
    expect(textOf(tester, 'cal_month_label'), label);
    expect(find.byKey(ValueKey('cal_day_${DayKey.today()}')), findsOneWidget);
  });

  testWidgets('statistics and calendar render right to left in Arabic', (tester) async {
    await openStatistics(tester, data: seed, language: AppLanguage.arabic);
    expect(Directionality.of(tester.element(find.byType(StatisticsView))), TextDirection.rtl);
    expect(find.text('الإحصائيات'), findsWidgets);
    await tester.drag(find.byKey(const ValueKey('stats_list')), const Offset(0, -3000));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const ValueKey('stats_open_calendar')));
    await tester.pumpAndSettle();
    expect(Directionality.of(tester.element(find.byType(CalendarView))), TextDirection.rtl);
    expect(find.text('التقويم'), findsWidgets);
    await reveal(tester, 'cal_status', list: 'cal_list');
    expect(textOf(tester, 'cal_status'), 'تم تحقيق الهدف');
    expect(tester.takeException(), isNull);
  });
}
