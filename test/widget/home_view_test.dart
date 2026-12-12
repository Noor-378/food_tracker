import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/database/app_database.dart';
import 'package:food_tracker/modules/food_diary/food_diary_controller.dart';
import 'package:food_tracker/modules/food_diary/views/food_diary_view.dart';
import 'package:food_tracker/modules/home/home_controller.dart';
import 'package:food_tracker/modules/settings/settings_controller.dart';
import 'package:food_tracker/modules/settings/views/settings_view.dart';
import 'package:food_tracker/modules/statistics/views/statistics_view.dart';
import 'package:get/get.dart';

import '../helpers/test_app.dart';
import '../helpers/test_environment.dart';

void main() {
  setUp(resetGetX);
  tearDown(Get.reset);

  testWidgets('route binding registers the home controllers', (tester) async {
    final environment = await TestEnvironment.create();
    await environment.pumpApp(tester);
    expect(Get.isRegistered<HomeController>(), isTrue);
    expect(Get.isRegistered<SettingsController>(), isTrue);
    expect(Get.isRegistered<FoodDiaryController>(), isTrue);
    expect(Get.find<AppDatabase>(), same(environment.database));
  });

  testWidgets('shows the four main destinations', (tester) async {
    final environment = await TestEnvironment.create();
    await environment.pumpApp(tester);
    expect(find.byType(NavigationDestination), findsNWidgets(4));
    for (final label in ['Dashboard', 'Diary', 'Statistics', 'Settings']) {
      expect(find.descendant(of: find.byType(NavigationBar), matching: find.text(label)), findsOneWidget);
    }
  });

  testWidgets('tabs are built only when first visited and keep their state', (tester) async {
    final environment = await TestEnvironment.create();
    await environment.pumpApp(tester);
    expect(find.byType(SettingsView, skipOffstage: false), findsNothing);
    expect(find.byType(StatisticsView, skipOffstage: false), findsNothing);
    expect(Get.isPrepared<FoodDiaryController>(), isTrue);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsView), findsOneWidget);
    expect(Get.find<HomeController>().currentIndex, 3);

    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Diary')));
    await tester.pumpAndSettle();
    expect(find.byType(FoodDiaryView), findsOneWidget);
    expect(find.byType(SettingsView), findsNothing);
    expect(find.byType(SettingsView, skipOffstage: false), findsOneWidget);
    expect(find.byType(StatisticsView, skipOffstage: false), findsNothing);
  });

  testWidgets('controller update refreshes the navigation bar selection', (tester) async {
    final environment = await TestEnvironment.create();
    await environment.pumpApp(tester);
    Get.find<HomeController>().selectTab(2);
    await tester.pumpAndSettle();
    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(bar.selectedIndex, 2);
    expect(find.byType(StatisticsView), findsOneWidget);
  });
}
