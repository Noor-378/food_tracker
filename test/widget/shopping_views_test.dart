import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/core/utils/app_formatters.dart';
import 'package:food_tracker/app/core/utils/date_range.dart';
import 'package:food_tracker/app/core/utils/day_key.dart';
import 'package:food_tracker/app/localization/app_language.dart';
import 'package:food_tracker/app/routes/app_routes.dart';
import 'package:food_tracker/data/models/food_template.dart';
import 'package:food_tracker/data/models/meal_plan.dart';
import 'package:food_tracker/data/models/shopping.dart';
import 'package:food_tracker/modules/shopping/views/shopping_list_view.dart';
import 'package:food_tracker/modules/shopping/views/shopping_lists_view.dart';
import 'package:get/get.dart';

import '../helpers/test_app.dart';
import '../helpers/test_environment.dart';

void main() {
  setUp(resetGetX);
  tearDown(Get.reset);

  Future<TestEnvironment> open(
    WidgetTester tester,
    String route, {
    Future<void> Function(TestEnvironment environment)? seed,
    AppLanguage language = AppLanguage.english,
    Object? arguments,
  }) async {
    final environment = await TestEnvironment.create(language: language);
    if (seed != null) await seed(environment);
    await environment.pumpApp(tester, language: language);
    await environment.pushRoute(tester, route, arguments: arguments);
    return environment;
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(ValueKey(key)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey(key)));
    await tester.pumpAndSettle();
  }

  Future<void> planWithIngredients(TestEnvironment environment) async {
    final id = await environment.templates.save(
      sampleTemplate(
        title: 'Overnight oats',
        ingredients: const [
          TemplateIngredient(name: 'Rolled oats', quantity: 50, unit: 'g'),
          TemplateIngredient(name: 'Milk', quantity: 200, unit: 'ml'),
        ],
      ),
    );
    final template = (await environment.templates.getById(id))!;
    final today = DayKey.today();
    await environment.plans.addItem(MealPlanItem.fromTemplate(template, dayKey: today, mealType: MealType.breakfast));
    await environment.plans.addItem(MealPlanItem(dayKey: today, mealType: MealType.snack, title: 'Banana'));
  }

  testWidgets('settings opens shopping lists', (tester) async {
    final environment = await TestEnvironment.create();
    await environment.pumpApp(tester);
    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings_shopping')));
    await tester.pumpAndSettle();
    expect(find.byType(ShoppingListsView), findsOneWidget);
    expect(find.byKey(const ValueKey('shopping_lists_empty')), findsOneWidget);
  });

  testWidgets('creates an empty list, adds an item and checks it off', (tester) async {
    final environment = await open(tester, AppRoutes.shopping);
    await tapKey(tester, 'shopping_new');
    await tapKey(tester, 'shopping_new_empty');
    await tester.enterText(find.byKey(const ValueKey('shopping_name_field')), 'Groceries');
    await tapKey(tester, 'shopping_name_submit');
    expect(find.byType(ShoppingListView), findsOneWidget);
    expect(find.byKey(const ValueKey('shopping_items_empty')), findsOneWidget);

    await tapKey(tester, 'shopping_add_item');
    await tapKey(tester, 'shopping_item_submit');
    expect(find.text('This field is required'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('shopping_item_name')), 'Tomatoes');
    await tester.enterText(find.byKey(const ValueKey('shopping_item_quantity')), '1.5');
    await tester.enterText(find.byKey(const ValueKey('shopping_item_unit')), 'kg');
    await tester.enterText(find.byKey(const ValueKey('shopping_item_category')), 'Vegetables');
    await tapKey(tester, 'shopping_item_submit');
    final list = (await environment.shopping.lists()).single;
    final item = (await environment.shopping.items(list.id!)).single;
    expect(find.text('Tomatoes'), findsOneWidget);
    expect(find.text('1.5 kg'), findsOneWidget);
    expect(find.text('Vegetables'), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const ValueKey('shopping_progress'))).data, '0 of 1 bought');

    await tapKey(tester, 'shopping_check_${item.id}');
    expect(tester.widget<Checkbox>(find.byKey(ValueKey('shopping_check_${item.id}'))).value, isTrue);
    expect(find.text('Bought'), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const ValueKey('shopping_progress'))).data, '1 of 1 bought');
    expect((await environment.shopping.items(list.id!)).single.purchased, isTrue);

    Get.back<void>();
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(ValueKey('shopping_list_progress_${list.id}'))).data,
      '1 of 1 bought',
    );
  });

  testWidgets('generates a list from the meal plan and reports skipped foods', (tester) async {
    final environment = await open(tester, AppRoutes.shopping, seed: planWithIngredients);
    await tapKey(tester, 'shopping_new');
    await tapKey(tester, 'shopping_new_from_plan');
    expect(find.byKey(const ValueKey('shopping_generate_range')), findsOneWidget);
    await tapKey(tester, 'shopping_range_next7Days');
    final today = DayKey.today();
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('shopping_generate_range'))).data,
      '${AppFormatters.dayKey(today)} – ${AppFormatters.dayKey(DayKey.addDays(today, 6))}',
    );
    await tapKey(tester, 'shopping_generate_submit');
    expect(find.byType(ShoppingListView), findsOneWidget);
    expect(find.text('Rolled oats'), findsOneWidget);
    expect(find.text('50 g'), findsOneWidget);
    expect(find.text('200 ml'), findsOneWidget);
    expect(find.text('Items added: 2. Planned foods without ingredients: 1.'), findsOneWidget);
    expect((await environment.shopping.lists()).single.isFromPlan, isTrue);
  });

  testWidgets('the planner opens the generator for the visible week', (tester) async {
    await open(tester, AppRoutes.planner, seed: planWithIngredients);
    await tester.tap(find.byKey(const ValueKey('planner_shopping')));
    await tester.pumpAndSettle();
    expect(find.byType(ShoppingListsView), findsOneWidget);
    final week = DayRange.thisWeek();
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('shopping_generate_range'))).data,
      '${AppFormatters.dayKey(week.startDayKey)} – ${AppFormatters.dayKey(week.endDayKey)}',
    );
    expect(tester.widget<ChoiceChip>(find.byKey(const ValueKey('shopping_range_custom'))).selected, isTrue);
    await tapKey(tester, 'shopping_generate_submit');
    expect(find.byType(ShoppingListView), findsOneWidget);
  });

  testWidgets('nothing planned shows a message and creates no list', (tester) async {
    final environment = await open(tester, AppRoutes.shopping);
    await tapKey(tester, 'shopping_new');
    await tapKey(tester, 'shopping_new_from_plan');
    await tapKey(tester, 'shopping_generate_submit');
    expect(find.text('Nothing is planned in this period.'), findsOneWidget);
    expect(find.byType(ShoppingListView), findsNothing);
    expect(await environment.shopping.lists(), isEmpty);
  });

  testWidgets('edits, deletes and restores items, and clears bought items', (tester) async {
    late int listId;
    late int milkId;
    late int breadId;
    final environment = await open(
      tester,
      AppRoutes.shoppingList,
      seed: (environment) async {
        listId = await environment.shopping.createList('Weekly');
        milkId = await environment.shopping.addItem(ShoppingItem(listId: listId, name: 'Milk', quantity: 1, unit: 'l'));
        breadId = await environment.shopping.addItem(ShoppingItem(listId: listId, name: 'Bread', purchased: true));
      },
      arguments: 0,
    );
    expect(find.byKey(const ValueKey('shopping_not_found')), findsOneWidget);
    Get.back<void>();
    await tester.pumpAndSettle();
    await environment.pushRoute(tester, AppRoutes.shoppingList, arguments: listId);

    await tester.longPress(find.byKey(ValueKey('shopping_item_$milkId')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('shopping_item_quantity')), '2');
    await tapKey(tester, 'shopping_item_submit');
    expect(find.text('2 l'), findsOneWidget);

    await tapKey(tester, 'shopping_item_menu_$milkId');
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Milk'), findsNothing);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Milk'), findsOneWidget);

    await tapKey(tester, 'shopping_list_actions');
    await tester.tap(find.text('Remove bought items').last);
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Remove bought items')));
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey('shopping_item_$breadId')), findsNothing);
    expect(await environment.shopping.items(listId), hasLength(1));
  });

  testWidgets('copies the list as text and renames it', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    late int listId;
    await open(
      tester,
      AppRoutes.shoppingList,
      seed: (environment) async {
        listId = await environment.shopping.createList('Weekly');
        await environment.shopping.addItem(ShoppingItem(listId: listId, name: 'Milk'));
      },
      arguments: 1,
    );
    await tapKey(tester, 'shopping_list_actions');
    await tester.tap(find.text('Copy as text'));
    await tester.pumpAndSettle();
    expect(copied, 'Weekly\n[ ] Milk');
    expect(find.text('List copied'), findsOneWidget);

    await tapKey(tester, 'shopping_list_actions');
    await tester.tap(find.text('Rename list'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('shopping_name_field')), 'Party');
    await tapKey(tester, 'shopping_name_submit');
    expect(find.descendant(of: find.byType(AppBar), matching: find.text('Party')), findsOneWidget);
  });

  testWidgets('deleting a list asks first and can be undone', (tester) async {
    final environment = await open(
      tester,
      AppRoutes.shopping,
      seed: (environment) => environment.shopping.createList('Weekly'),
    );
    final id = (await environment.shopping.lists()).single.id;
    await tapKey(tester, 'shopping_list_menu_$id');
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('The list and all its items will be deleted.'), findsOneWidget);
    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Delete')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('shopping_lists_empty')), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey('shopping_list_$id')), findsOneWidget);
  });

  testWidgets('renders right to left in Arabic', (tester) async {
    late int listId;
    await open(
      tester,
      AppRoutes.shoppingList,
      language: AppLanguage.arabic,
      seed: (environment) async {
        listId = await environment.shopping.createList('أسبوعية');
        await environment.shopping.addItem(ShoppingItem(listId: listId, name: 'حليب', categoryLabel: 'ألبان'));
      },
      arguments: 1,
    );
    expect(find.text('ألبان'), findsOneWidget);
    expect(find.text('تم شراء 0 من 1'), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(ShoppingListView))), TextDirection.rtl);
    expect(tester.takeException(), isNull);
  });
}
