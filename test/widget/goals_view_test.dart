import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/utils/day_key.dart';
import 'package:food_tracker/app/routes/app_routes.dart';
import 'package:food_tracker/data/models/nutrition_goal.dart';
import 'package:food_tracker/modules/nutrition/views/goals_view.dart';
import 'package:get/get.dart';

import '../helpers/test_app.dart';
import '../helpers/test_environment.dart';

void main() {
  setUp(resetGetX);
  tearDown(Get.reset);

  Future<TestEnvironment> openGoals(WidgetTester tester, {Future<void> Function(TestEnvironment)? seed}) async {
    final environment = await TestEnvironment.create();
    if (seed != null) await seed(environment);
    await environment.pumpApp(tester);
    await environment.pushRoute(tester, AppRoutes.goals);
    return environment;
  }

  EditableText field(WidgetTester tester, String key) => tester.widget<EditableText>(
        find.descendant(of: find.byKey(ValueKey(key)), matching: find.byType(EditableText)),
      );

  testWidgets('opens from settings', (tester) async {
    final environment = await TestEnvironment.create();
    await environment.pumpApp(tester);
    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings_goals')));
    await tester.pumpAndSettle();
    expect(find.byType(GoalsView), findsOneWidget);
  });

  testWidgets('shows empty targets, the default water goal and the history note', (tester) async {
    await openGoals(tester);
    expect(field(tester, 'goal_calories').controller.text, isEmpty);
    expect(field(tester, 'goal_water').controller.text, '2000');
    expect(find.textContaining('Past days keep'), findsOneWidget);
    expect(find.text('Goal history'), findsNothing);
  });

  testWidgets('prefills the active goal and lists history newest first', (tester) async {
    await openGoals(tester, seed: (environment) async {
      await environment.goals.saveFrom(const NutritionGoal(effectiveFromDayKey: 20200101, calories: 2400));
      await environment.goals.saveFrom(const NutritionGoal(effectiveFromDayKey: 20210101, calories: 2100, fat: 70));
    });
    expect(field(tester, 'goal_calories').controller.text, '2100');
    expect(field(tester, 'goal_fat').controller.text, '70');
    await tester.scrollUntilVisible(find.text('2,400 kcal'), 200, scrollable: find.byType(Scrollable).first);
    final newer = tester.getTopLeft(find.text('2,100 kcal')).dy;
    final older = tester.getTopLeft(find.text('2,400 kcal')).dy;
    expect(newer, lessThan(older));
  });

  testWidgets('invalid values show errors and nothing is saved', (tester) async {
    final environment = await openGoals(tester);
    await tester.enterText(find.byKey(const ValueKey('goal_water')), '100');
    await tester.ensureVisible(find.byKey(const ValueKey('goals_save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('goals_save')));
    await tester.pumpAndSettle();
    expect(find.text('Water goal must be at least 250 ml'), findsOneWidget);
    expect(await environment.goals.history(), isEmpty);
  });

  testWidgets('saving stores the goal from today and shows it in history', (tester) async {
    final environment = await openGoals(tester);
    await tester.enterText(find.byKey(const ValueKey('goal_calories')), '1900');
    await tester.enterText(find.byKey(const ValueKey('goal_protein')), '110');
    await tester.enterText(find.byKey(const ValueKey('goal_water')), '2500');
    await tester.ensureVisible(find.byKey(const ValueKey('goals_save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('goals_save')));
    await tester.pumpAndSettle();

    final saved = await environment.goals.goalFor(DayKey.today());
    expect(saved!.calories, 1900);
    expect(saved.protein, 110);
    expect(saved.effectiveFromDayKey, DayKey.today());
    expect(await environment.appSettings.waterGoalMl(), 2500);
    expect(find.text('Saved successfully'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Goal history'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('1,900 kcal'), findsOneWidget);
  });
}
