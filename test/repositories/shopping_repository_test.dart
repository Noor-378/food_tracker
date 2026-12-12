import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/data/local/data_change_notifier.dart';
import 'package:food_tracker/data/models/food_category.dart';
import 'package:food_tracker/data/models/food_template.dart';
import 'package:food_tracker/data/models/meal_plan.dart';
import 'package:food_tracker/data/models/nutrients.dart';
import 'package:food_tracker/data/models/nutrition_reference.dart';
import 'package:food_tracker/data/models/shopping.dart';

import '../helpers/test_environment.dart';

void main() {
  late TestEnvironment environment;
  late List<DataChange> changes;

  setUp(() async {
    environment = await TestEnvironment.create();
    changes = [];
    final subscription = environment.notifier.changes.listen(changes.add);
    addTearDown(subscription.cancel);
  });

  Future<FoodTemplate> template(
    String title, {
    int? categoryId,
    double? defaultQuantity = 150,
    List<TemplateIngredient> ingredients = const [],
  }) async {
    final id = await environment.templates.save(
      FoodTemplate(
        title: title,
        categoryId: categoryId,
        reference: const NutritionReference(amount: 100, unit: NutritionUnit.gram),
        perReference: const Nutrients(calories: 100),
        defaultQuantity: defaultQuantity,
        defaultUnit: defaultQuantity == null ? null : NutritionUnit.gram,
        ingredients: ingredients,
      ),
    );
    return (await environment.templates.getById(id))!;
  }

  Future<int> plan(FoodTemplate food, int dayKey, {double? quantity}) => environment.plans.addItem(
        MealPlanItem.fromTemplate(food, dayKey: dayKey, mealType: MealType.lunch, quantity: quantity, unit: NutritionUnit.gram),
      );

  group('lists and items', () {
    test('creates, renames and counts lists newest first', () async {
      final shopping = environment.shopping;
      final first = await shopping.createList('  Weekly  ');
      final second = await shopping.createList('Party');
      await shopping.addItem(ShoppingItem(listId: first, name: 'Milk'));
      final bread = await shopping.addItem(ShoppingItem(listId: first, name: 'Bread'));
      await shopping.setPurchased(bread, true);
      await shopping.renameList(second, 'Birthday');
      final lists = await shopping.lists();
      expect(lists.map((list) => list.name), ['Birthday', 'Weekly']);
      expect(lists.last.itemCount, 2);
      expect(lists.last.purchasedCount, 1);
      expect(lists.first.itemCount, 0);
      final loaded = await shopping.getList(first);
      expect(loaded!.purchasedCount, 1);
      expect(await shopping.getList(999), isNull);
      await pumpEventQueue();
      expect(changes.toSet(), {DataChange.shopping});
    });

    test('rejects empty or too long names and missing lists', () async {
      final shopping = environment.shopping;
      expect(() => shopping.createList('  '), throwsArgumentError);
      expect(() => shopping.createList('x' * 101), throwsArgumentError);
      expect(() => shopping.renameList(999, 'Name'), throwsStateError);
      final id = await shopping.createList('List');
      expect(() => shopping.addItem(ShoppingItem(listId: id, name: 'Milk', quantity: -1)), throwsArgumentError);
    });

    test('items keep insertion order with bought items last', () async {
      final shopping = environment.shopping;
      final listId = await shopping.createList('List');
      final milk = await shopping.addItem(ShoppingItem(listId: listId, name: 'Milk', quantity: 2, unit: ' l '));
      await shopping.addItem(ShoppingItem(listId: listId, name: 'Eggs', categoryLabel: '  '));
      await shopping.addItem(ShoppingItem(listId: listId, name: 'Rice'));
      await shopping.setPurchased(milk, true);
      final items = await shopping.items(listId);
      expect(items.map((item) => item.name), ['Eggs', 'Rice', 'Milk']);
      expect(items.map((item) => item.sortOrder), [1, 2, 0]);
      expect(items.last.unit, 'l');
      expect(items.first.categoryLabel, isNull);
      await shopping.setAllPurchased(listId, false);
      expect((await shopping.items(listId)).every((item) => !item.purchased), isTrue);
    });

    test('updates an item without moving it', () async {
      final shopping = environment.shopping;
      final listId = await shopping.createList('List');
      await shopping.addItem(ShoppingItem(listId: listId, name: 'Milk'));
      final id = await shopping.addItem(ShoppingItem(listId: listId, name: 'Bread'));
      await shopping.updateItem(ShoppingItem(id: id, listId: listId, name: 'Rye bread', quantity: 1, unit: 'loaf'));
      final updated = (await shopping.items(listId)).last;
      expect(updated.name, 'Rye bread');
      expect(updated.quantity, 1);
      expect(updated.sortOrder, 1);
      expect(() => shopping.updateItem(ShoppingItem(id: 999, listId: listId, name: 'x')), throwsStateError);
      expect(() => shopping.updateItem(ShoppingItem(listId: listId, name: 'x')), throwsArgumentError);
    });

    test('deleting an item or bought items can be restored', () async {
      final shopping = environment.shopping;
      final listId = await shopping.createList('List');
      final milk = await shopping.addItem(ShoppingItem(listId: listId, name: 'Milk'));
      final eggs = await shopping.addItem(ShoppingItem(listId: listId, name: 'Eggs'));
      await shopping.addItem(ShoppingItem(listId: listId, name: 'Rice'));
      final deleted = await shopping.deleteItem(milk);
      expect(deleted!.name, 'Milk');
      expect(await shopping.deleteItem(milk), isNull);
      await shopping.restoreItems([deleted]);
      expect((await shopping.items(listId)).first.id, milk);
      await shopping.setPurchased(milk, true);
      await shopping.setPurchased(eggs, true);
      final removed = await shopping.clearPurchased(listId);
      expect(removed.map((item) => item.name), containsAll(['Milk', 'Eggs']));
      expect((await shopping.items(listId)).single.name, 'Rice');
      expect(await shopping.clearPurchased(listId), isEmpty);
      await shopping.restoreItems(removed);
      await shopping.restoreItems(removed);
      await shopping.restoreItems(const []);
      expect(await shopping.items(listId), hasLength(3));
    });

    test('deleting a list removes its items and undo restores both with their ids', () async {
      final shopping = environment.shopping;
      final listId = await shopping.createList('List');
      final milk = await shopping.addItem(ShoppingItem(listId: listId, name: 'Milk'));
      await shopping.setPurchased(milk, true);
      final snapshot = await shopping.deleteList(listId);
      expect(snapshot!.items.single.purchased, isTrue);
      expect(await shopping.lists(), isEmpty);
      expect(
        await environment.database.select(environment.database.shoppingListItems).get(),
        isEmpty,
      );
      expect(await shopping.deleteList(listId), isNull);
      await shopping.restoreList(snapshot);
      final restored = await shopping.getList(listId);
      expect(restored!.name, 'List');
      expect((await shopping.items(listId)).single.id, milk);
    });
  });

  group('generateFromPlan', () {
    test('builds a merged list from planned foods only, inside the range', () async {
      final vegetables = await environment.categories.add(const FoodCategory(nameEn: 'Vegetables', nameAr: 'خضروات'));
      final salad = await template(
        'Salad',
        categoryId: vegetables,
        ingredients: const [
          TemplateIngredient(name: 'Tomato', quantity: 2, unit: 'pcs'),
          TemplateIngredient(name: 'Cucumber', quantity: 1, unit: 'pcs'),
        ],
      );
      final omelette = await template(
        'Omelette',
        ingredients: const [TemplateIngredient(name: 'Eggs', quantity: 2, unit: 'pcs'), TemplateIngredient(name: 'Tomato', quantity: 1, unit: 'pcs')],
      );
      final apple = await template('Apple');
      await plan(salad, 20261212, quantity: 300);
      await plan(salad, 20261213);
      await plan(omelette, 20261214);
      await plan(apple, 20261214);
      final eaten = await plan(omelette, 20261211);
      await environment.plans.markConsumed(eaten, consumedAt: testNow);
      await plan(omelette, 20261220);
      await environment.plans.addItem(const MealPlanItem(dayKey: 20261213, mealType: MealType.snack, title: 'Snack bar'));

      final result = await environment.shopping.generateFromPlan(
        name: 'Week',
        startDayKey: 20261211,
        endDayKey: 20261217,
      );
      expect(result.created, isTrue);
      expect(result.itemCount, 3);
      expect(result.skippedTitles, ['Snack bar', 'Apple']);
      final items = await environment.shopping.items(result.listId!);
      expect(items.map((item) => item.name), ['Cucumber', 'Tomato', 'Eggs']);
      expect(items[0].quantity, 3);
      expect(items[0].categoryLabel, 'Vegetables');
      expect(items[1].quantity, 7);
      expect(items[2].quantity, 2);
      expect(items[2].categoryLabel, isNull);
      final list = await environment.shopping.getList(result.listId!);
      expect(list!.startDayKey, 20261211);
      expect(list.endDayKey, 20261217);
    });

    test('uses Arabic section names when asked', () async {
      final dairy = await environment.categories.add(const FoodCategory(nameEn: 'Dairy', nameAr: 'ألبان'));
      final yogurt = await template('Yogurt bowl', categoryId: dairy, ingredients: const [TemplateIngredient(name: 'Yogurt')]);
      await plan(yogurt, testToday);
      final result = await environment.shopping.generateFromPlan(
        name: 'قائمة',
        startDayKey: testToday,
        endDayKey: testToday,
        arabicLabels: true,
      );
      final item = (await environment.shopping.items(result.listId!)).single;
      expect(item.categoryLabel, 'ألبان');
      expect(item.quantity, isNull);
    });

    test('creates nothing when no planned food has ingredients', () async {
      final apple = await template('Apple');
      await plan(apple, testToday);
      final result = await environment.shopping.generateFromPlan(name: 'Week', startDayKey: testToday, endDayKey: testToday);
      expect(result.created, isFalse);
      expect(result.skippedTitles, ['Apple']);
      final empty = await environment.shopping.generateFromPlan(name: 'Week', startDayKey: 20200101, endDayKey: 20200107);
      expect(empty.skippedTitles, isEmpty);
      expect(await environment.shopping.lists(), isEmpty);
      await pumpEventQueue();
      expect(changes, isNot(contains(DataChange.shopping)));
    });

    test('a deleted saved food is skipped by its planned title', () async {
      final soup = await template('Soup', ingredients: const [TemplateIngredient(name: 'Lentils', quantity: 200, unit: 'g')]);
      await plan(soup, testToday);
      await environment.templates.delete(soup.id!);
      final sources = await environment.shopping.plannedSources(testToday, testToday);
      expect(sources.single.templateId, isNull);
      final result = await environment.shopping.generateFromPlan(name: 'Week', startDayKey: testToday, endDayKey: testToday);
      expect(result.skippedTitles, ['Soup']);
    });

    test('validates the name and range', () async {
      expect(
        () => environment.shopping.generateFromPlan(name: ' ', startDayKey: testToday, endDayKey: testToday),
        throwsArgumentError,
      );
      expect(
        () => environment.shopping.generateFromPlan(name: 'x', startDayKey: testToday, endDayKey: 20261201),
        throwsArgumentError,
      );
    });
  });
}
