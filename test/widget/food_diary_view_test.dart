import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/localization/app_language.dart';
import 'package:food_tracker/modules/food/views/food_detail_view.dart';
import 'package:food_tracker/modules/food/views/food_form_view.dart';
import 'package:food_tracker/modules/food/views/food_picker_view.dart';
import 'package:food_tracker/modules/food_diary/food_diary_controller.dart';
import 'package:get/get.dart';

import '../helpers/test_app.dart';
import '../helpers/test_environment.dart';

void main() {
  setUp(resetGetX);
  tearDown(Get.reset);

  DateTime todayAt(int hour) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, hour);
  }

  Future<TestEnvironment> openDiary(
    WidgetTester tester, {
    Future<void> Function(TestEnvironment environment)? seed,
    AppLanguage language = AppLanguage.english,
  }) async {
    final environment = await TestEnvironment.create(language: language);
    if (seed != null) await seed(environment);
    await environment.pumpApp(tester, language: language);
    await tester.tap(find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(language == AppLanguage.arabic ? 'اليوميات' : 'Diary'),
    ));
    await tester.pumpAndSettle();
    return environment;
  }

  testWidgets('shows the empty state when nothing was recorded', (tester) async {
    await openDiary(tester);
    expect(find.text('No food recorded'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
  });

  testWidgets('groups entries under meal headers with totals', (tester) async {
    await openDiary(tester, seed: (environment) async {
      await environment.entries.add(sampleEntry(title: 'Eggs', mealType: MealType.breakfast, calories: 200, at: todayAt(8)));
      await environment.entries.add(sampleEntry(title: 'Kebab', mealType: MealType.dinner, calories: 600, at: todayAt(20)));
    });
    expect(find.text('Breakfast'), findsWidgets);
    expect(find.text('Dinner'), findsWidgets);
    expect(find.text('Eggs'), findsOneWidget);
    expect(find.text('Kebab'), findsOneWidget);
    expect(
      find.descendant(of: find.byKey(const ValueKey('diary_day_totals')), matching: find.text('800 kcal')),
      findsOneWidget,
    );
  });

  testWidgets('marks totals as incomplete when some entries lack values', (tester) async {
    await openDiary(tester, seed: (environment) async {
      await environment.entries.add(sampleEntry(title: 'Known', calories: 300, at: todayAt(9)));
      await environment.entries.add(sampleEntry(title: 'Unknown', calories: null, at: todayAt(10)));
    });
    final totals = find.byKey(const ValueKey('diary_day_totals'));
    expect(find.descendant(of: totals, matching: find.text('300 kcal')), findsOneWidget);
    expect(find.descendant(of: totals, matching: find.byIcon(Icons.info_outline)), findsWidgets);
    expect(find.text('Not recorded'), findsWidgets);
  });

  testWidgets('date navigation moves to the previous day and back to today', (tester) async {
    await openDiary(tester, seed: (environment) async {
      final yesterday = todayAt(12).subtract(const Duration(days: 1));
      await environment.entries.add(sampleEntry(title: 'Old meal', at: yesterday));
    });
    expect(find.text('Old meal'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('diary_previous_day')));
    await tester.pumpAndSettle();
    expect(find.text('Old meal'), findsOneWidget);
    expect(find.byKey(const ValueKey('diary_go_today')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('diary_go_today')));
    await tester.pumpAndSettle();
    expect(find.text('Old meal'), findsNothing);
  });

  testWidgets('meal filter chips narrow the list', (tester) async {
    await openDiary(tester, seed: (environment) async {
      await environment.entries.add(sampleEntry(title: 'Eggs', mealType: MealType.breakfast, at: todayAt(8)));
      await environment.entries.add(sampleEntry(title: 'Salad', mealType: MealType.lunch, at: todayAt(13)));
    });
    await tester.tap(find.byKey(const ValueKey('filter_meal_lunch')));
    await tester.pumpAndSettle();
    expect(find.text('Salad'), findsOneWidget);
    expect(find.text('Eggs'), findsNothing);
  });

  testWidgets('search shows matching entries from any day', (tester) async {
    await openDiary(tester, seed: (environment) async {
      await environment.entries.add(sampleEntry(title: 'Mansaf', at: DateTime(2025, 5, 1, 13)));
      await environment.entries.add(sampleEntry(title: 'Bread', at: todayAt(8)));
    });
    await tester.enterText(find.byKey(const ValueKey('diary_search_field')), 'mansaf');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('diary_search_results')), findsOneWidget);
    expect(find.text('Mansaf'), findsOneWidget);
    expect(find.text('Bread'), findsNothing);

    await tester.enterText(find.byKey(const ValueKey('diary_search_field')), 'zzz');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.text('No matching entries found.'), findsOneWidget);
  });

  testWidgets('deleting asks for confirmation and offers undo', (tester) async {
    final environment = await openDiary(tester, seed: (environment) async {
      await environment.entries.add(sampleEntry(title: 'Cake', at: todayAt(16)));
    });
    await tester.tap(find.byTooltip('More options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete item?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Cake'), findsNothing);
    expect(find.text('Undo'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Cake'), findsOneWidget);
    expect(await environment.entries.search('Cake'), hasLength(1));
  });

  testWidgets('cancelling the delete keeps the entry', (tester) async {
    await openDiary(tester, seed: (environment) async {
      await environment.entries.add(sampleEntry(title: 'Cake', at: todayAt(16)));
    });
    await tester.tap(find.byTooltip('More options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Cake'), findsOneWidget);
  });

  testWidgets('the list refreshes when entries are added through the repository', (tester) async {
    final environment = await openDiary(tester);
    expect(find.text('No food recorded'), findsOneWidget);
    await environment.entries.add(sampleEntry(title: 'Late snack', at: todayAt(22)));
    await tester.pumpAndSettle();
    expect(find.text('Late snack'), findsOneWidget);
  });

  testWidgets('add button offers new food and saved foods', (tester) async {
    await openDiary(tester);
    await tester.tap(find.byKey(const ValueKey('diary_add_food')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('add_option_saved')));
    await tester.pumpAndSettle();
    expect(find.byType(FoodPickerView), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('picker_create_new')));
    await tester.pumpAndSettle();
    expect(find.byType(FoodFormView), findsOneWidget);
  });

  testWidgets('tapping an entry opens its details', (tester) async {
    await openDiary(tester, seed: (environment) async {
      await environment.entries.add(sampleEntry(title: 'Hummus', calories: 170, protein: null, at: todayAt(12)));
    });
    await tester.tap(find.text('Hummus'));
    await tester.pumpAndSettle();
    expect(find.byType(FoodDetailView), findsOneWidget);
    expect(find.text('170 kcal'), findsWidgets);
    expect(find.text('Not recorded'), findsWidgets);
  });

  testWidgets('diary renders right to left in Arabic', (tester) async {
    await openDiary(tester, language: AppLanguage.arabic, seed: (environment) async {
      await environment.entries.add(sampleEntry(title: 'فلافل', at: todayAt(9)));
    });
    expect(find.text('فلافل'), findsOneWidget);
    expect(find.text('الفطور'), findsWidgets);
    final context = tester.element(find.byKey(const ValueKey('diary_list')));
    expect(Directionality.of(context), TextDirection.rtl);
    expect(Get.find<FoodDiaryController>().dayEntries, hasLength(1));
  });
}
