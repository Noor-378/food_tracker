import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/utils/day_key.dart';
import 'package:food_tracker/app/localization/app_language.dart';
import 'package:food_tracker/app/routes/app_routes.dart';
import 'package:food_tracker/data/models/steps.dart';
import 'package:food_tracker/data/models/weekly_report.dart';
import 'package:food_tracker/modules/home/home_controller.dart';
import 'package:food_tracker/modules/statistics/views/statistics_view.dart';
import 'package:food_tracker/modules/statistics/views/weekly_report_view.dart';
import 'package:food_tracker/modules/statistics/weekly_report_controller.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../helpers/test_app.dart';
import '../helpers/test_environment.dart';

void main() {
  setUpAll(initializeDateFormatting);
  setUp(resetGetX);
  tearDown(Get.reset);

  int todayKey() => DayKey.today();

  int thisWeekStart() => ReportWeek.containing(todayKey()).startDayKey;

  int lastWeekStart() => ReportWeek.shift(ReportWeek.containing(todayKey()), -1).startDayKey;

  DateTime noonOf(int dayKey) {
    final date = DayKey.toDate(dayKey);
    return DateTime(date.year, date.month, date.day, 12);
  }

  Future<void> seed(TestEnvironment environment) async {
    await environment.entries.add(sampleEntry(at: noonOf(todayKey()), calories: 1800));
    await environment.entries.add(sampleEntry(title: 'Pasta', at: noonOf(lastWeekStart()), calories: 1200));
    environment.stepsClock = DateTime.now;
    await environment.steps.addManual(StepEntry(dayKey: todayKey(), steps: 5000));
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

  Future<void> reveal(WidgetTester tester, String key, String list) async {
    await tester.scrollUntilVisible(
      find.byKey(ValueKey(key)),
      200,
      scrollable: find.descendant(of: find.byKey(ValueKey(list)), matching: find.byType(Scrollable)),
    );
    await tester.pumpAndSettle();
  }

  String textOf(WidgetTester tester, String key) => tester.widget<Text>(find.byKey(ValueKey(key))).data!;

  bool enabled(WidgetTester tester, String key) => tester.widget<IconButton>(find.byKey(ValueKey(key))).onPressed != null;

  testWidgets('the statistics screen shows the weekly card and opens this week', (tester) async {
    await openStatistics(tester, data: seed);
    await reveal(tester, 'weekly_card', 'stats_list');
    expect(find.byKey(const ValueKey('weekly_card_calories')), findsOneWidget);
    expect(find.byKey(ValueKey('weekly_recent_${lastWeekStart()}')), findsOneWidget);
    await tapKey(tester, 'weekly_open_current');
    expect(find.byType(WeeklyReportView), findsOneWidget);
    expect(textOf(tester, 'weekly_relative'), 'This week');
    expect(enabled(tester, 'weekly_next'), isFalse);
    expect(enabled(tester, 'weekly_previous'), isTrue);
    expect(find.byKey(const ValueKey('weekly_today')), findsNothing);
    expect(find.byKey(const ValueKey('weekly_overview')), findsOneWidget);
    await reveal(tester, 'weekly_day_${todayKey()}', 'weekly_list');
    await reveal(tester, 'weekly_steps', 'weekly_list');
    await reveal(tester, 'weekly_plan', 'weekly_list');
    expect(tester.takeException(), isNull);
  });

  testWidgets('the app bar button opens the weekly report', (tester) async {
    await openStatistics(tester);
    await tapKey(tester, 'stats_open_weekly');
    expect(find.byType(WeeklyReportView), findsOneWidget);
    expect(find.byKey(const ValueKey('weekly_empty')), findsOneWidget);
  });

  testWidgets('switching weeks shows older reports and returns to this week', (tester) async {
    await openStatistics(tester, data: seed);
    await tapKey(tester, 'stats_open_weekly');
    final controller = Get.find<WeeklyReportController>();
    await tapKey(tester, 'weekly_previous');
    expect(controller.week.startDayKey, lastWeekStart());
    expect(textOf(tester, 'weekly_relative'), 'Last week');
    expect(enabled(tester, 'weekly_next'), isTrue);
    expect(find.byKey(const ValueKey('weekly_today')), findsOneWidget);
    expect(find.byKey(const ValueKey('weekly_empty')), findsNothing);
    expect(controller.report?.current.trackedDays, 1);
    await tapKey(tester, 'weekly_previous');
    expect(textOf(tester, 'weekly_relative'), '2 weeks ago');
    expect(find.byKey(const ValueKey('weekly_empty')), findsOneWidget);
    await tapKey(tester, 'weekly_next');
    expect(controller.week.startDayKey, lastWeekStart());
    await tapKey(tester, 'weekly_today');
    expect(controller.week.startDayKey, thisWeekStart());
    expect(find.byKey(const ValueKey('weekly_today')), findsNothing);
  });

  testWidgets('a past week opens from the recent list on the card', (tester) async {
    await openStatistics(tester, data: seed);
    await reveal(tester, 'weekly_recent_${lastWeekStart()}', 'stats_list');
    await tapKey(tester, 'weekly_recent_${lastWeekStart()}');
    expect(find.byType(WeeklyReportView), findsOneWidget);
    expect(Get.find<WeeklyReportController>().week.startDayKey, lastWeekStart());
    expect(textOf(tester, 'weekly_relative'), 'Last week');
  });

  testWidgets('a future week argument falls back to this week', (tester) async {
    final environment = await openStatistics(tester);
    await environment.pushRoute(tester, AppRoutes.weeklyReport, arguments: DayKey.addDays(todayKey(), 30));
    expect(Get.find<WeeklyReportController>().week.startDayKey, thisWeekStart());
  });

  testWidgets('a new entry refreshes the open report', (tester) async {
    final environment = await openStatistics(tester);
    await tapKey(tester, 'stats_open_weekly');
    expect(find.byKey(const ValueKey('weekly_empty')), findsOneWidget);
    await environment.entries.add(sampleEntry(at: noonOf(todayKey()), calories: 900));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('weekly_empty')), findsNothing);
    expect(find.byKey(const ValueKey('weekly_overview')), findsOneWidget);
  });

  testWidgets('the report renders right to left in Arabic', (tester) async {
    await openStatistics(tester, data: seed, language: AppLanguage.arabic);
    await tapKey(tester, 'stats_open_weekly');
    expect(find.text('التقرير الأسبوعي'), findsOneWidget);
    expect(Directionality.of(tester.element(find.byKey(const ValueKey('weekly_range')))), TextDirection.rtl);
    await reveal(tester, 'weekly_plan', 'weekly_list');
    expect(tester.takeException(), isNull);
  });
}
