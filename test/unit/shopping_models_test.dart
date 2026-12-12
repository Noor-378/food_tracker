import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/localization/app_translations.dart';
import 'package:food_tracker/data/models/food_template.dart';
import 'package:food_tracker/data/models/shopping.dart';
import 'package:food_tracker/modules/shopping/shopping_list_controller.dart';
import 'package:get/get.dart';

PlannedFoodSource source(
  String title, {
  int? templateId = 1,
  String? category,
  double? planned,
  NutritionUnit? plannedUnit,
  double? base,
  NutritionUnit? baseUnit,
  List<TemplateIngredient> ingredients = const [],
}) =>
    PlannedFoodSource(
      title: title,
      templateId: templateId,
      categoryLabel: category,
      plannedQuantity: planned,
      plannedUnit: plannedUnit,
      defaultQuantity: base,
      defaultUnit: baseUnit,
      ingredients: ingredients,
    );

void main() {
  setUpAll(() {
    Get.addTranslations(AppTranslations().keys);
    Get.locale = const Locale('en', 'US');
  });

  group('PlannedFoodSource scale', () {
    test('scales by the planned portion only when units match', () {
      expect(source('a', planned: 300, plannedUnit: NutritionUnit.gram, base: 150, baseUnit: NutritionUnit.gram).scale, 2);
      expect(source('a', planned: 300, plannedUnit: NutritionUnit.gram, base: 1, baseUnit: NutritionUnit.serving).scale, 1);
      expect(source('a', planned: 300, plannedUnit: NutritionUnit.gram).scale, 1);
      expect(source('a', base: 100, baseUnit: NutritionUnit.gram).scale, 1);
      expect(source('a', planned: 2, base: 0, plannedUnit: NutritionUnit.serving, baseUnit: NutritionUnit.serving).scale, 1);
    });
  });

  group('ShoppingGenerator', () {
    test('merges the same ingredient and unit across planned foods', () {
      final draft = ShoppingGenerator.build([
        source('Omelette', ingredients: const [
          TemplateIngredient(name: 'Eggs', quantity: 2, unit: 'pcs'),
          TemplateIngredient(name: 'Milk', quantity: 50, unit: 'ml'),
        ]),
        source('Omelette', ingredients: const [TemplateIngredient(name: ' eggs ', quantity: 3, unit: 'PCS')]),
      ]);
      expect(draft.items, hasLength(2));
      final eggs = draft.items.firstWhere((item) => item.name == 'Eggs');
      expect(eggs.quantity, 5);
      expect(eggs.unit, 'pcs');
      expect(draft.skippedTitles, isEmpty);
      expect(draft.sourceCount, 2);
    });

    test('keeps different units apart and never turns a missing amount into a number', () {
      final draft = ShoppingGenerator.build([
        source('Salad', ingredients: const [
          TemplateIngredient(name: 'Olive oil', quantity: 1, unit: 'tbsp'),
          TemplateIngredient(name: 'Olive oil', quantity: 10, unit: 'ml'),
          TemplateIngredient(name: 'Salt'),
          TemplateIngredient(name: 'Salt', quantity: 0),
        ]),
      ]);
      expect(draft.items.where((item) => item.name == 'Olive oil'), hasLength(2));
      final salt = draft.items.where((item) => item.name == 'Salt').toList();
      expect(salt, hasLength(1));
      expect(salt.single.quantity, isNull);
    });

    test('scales ingredient amounts to the planned portion', () {
      final draft = ShoppingGenerator.build([
        source(
          'Oats',
          planned: 75,
          plannedUnit: NutritionUnit.gram,
          base: 50,
          baseUnit: NutritionUnit.gram,
          ingredients: const [TemplateIngredient(name: 'Rolled oats', quantity: 50, unit: 'g')],
        ),
      ]);
      expect(draft.items.single.quantity, 75);
    });

    test('skips planned foods without a saved food or without ingredients, once per title', () {
      final draft = ShoppingGenerator.build([
        source('Apple', templateId: null),
        source('Apple', templateId: null),
        source('Toast', ingredients: const [TemplateIngredient(name: '  ')]),
        source('Soup', ingredients: const [TemplateIngredient(name: 'Lentils', quantity: 200, unit: 'g')]),
      ]);
      expect(draft.skippedTitles, ['Apple', 'Toast']);
      expect(draft.items.single.name, 'Lentils');
      expect(ShoppingGenerator.build(const []).isEmpty, isTrue);
    });

    test('sorts by section with unlabeled items last, then by name, and rounds amounts', () {
      final draft = ShoppingGenerator.build([
        source('A', category: 'Vegetables', ingredients: const [TemplateIngredient(name: 'Onion', quantity: 1)]),
        source('B', ingredients: const [TemplateIngredient(name: 'Bread', quantity: 1)]),
        source('C', category: 'Dairy', ingredients: const [
          TemplateIngredient(name: 'Yogurt', quantity: 1 / 3, unit: 'cup'),
          TemplateIngredient(name: 'Cheese', quantity: 100, unit: 'g'),
        ]),
      ]);
      expect(draft.items.map((item) => item.name), ['Cheese', 'Yogurt', 'Onion', 'Bread']);
      expect(draft.items.map((item) => item.sortOrder), [0, 1, 2, 3]);
      expect(draft.items[1].quantity, 0.33);
      expect(draft.items.first.sourceTemplateId, 1);
    });
  });

  group('Shopping models', () {
    test('list progress helpers', () {
      const list = ShoppingList(id: 1, name: 'Week', itemCount: 4, purchasedCount: 4, startDayKey: 1, endDayKey: 2);
      expect(list.isComplete, isTrue);
      expect(list.isFromPlan, isTrue);
      expect(list.remainingCount, 0);
      expect(const ShoppingList(name: 'Empty').isComplete, isFalse);
      expect(const ShoppingList(name: 'Empty').isFromPlan, isFalse);
    });

    test('item validation', () {
      expect(const ShoppingItem(listId: 1, name: 'Milk', quantity: 1).isValid, isTrue);
      expect(const ShoppingItem(listId: 1, name: ' ').isValid, isFalse);
      expect(const ShoppingItem(listId: 1, name: 'Milk', quantity: 0).isValid, isFalse);
      expect(ShoppingItem(listId: 1, name: 'x' * 201).isValid, isFalse);
      final copy = const ShoppingItem(id: 3, listId: 1, name: 'Milk', unit: 'l').copyWith(purchased: true, listId: 2);
      expect(copy.purchased, isTrue);
      expect(copy.listId, 2);
      expect(copy.unit, 'l');
    });
  });

  group('ShoppingListController rows', () {
    test('groups open items by section, unlabeled under Other, and bought items last', () {
      final rows = ShoppingListController.buildRows(const [
        ShoppingItem(id: 1, listId: 1, name: 'Bread'),
        ShoppingItem(id: 2, listId: 1, name: 'Milk', categoryLabel: 'dairy'),
        ShoppingItem(id: 3, listId: 1, name: 'Apples', categoryLabel: 'Fruit'),
        ShoppingItem(id: 4, listId: 1, name: 'Cheese', categoryLabel: 'dairy', purchased: true),
      ]);
      expect(rows.map((row) => row.isHeader ? 'H:${row.purchasedSection ? 'bought' : row.label}' : row.item!.name), [
        'H:dairy',
        'Milk',
        'H:Fruit',
        'Apples',
        'H:null',
        'Bread',
        'H:bought',
        'Cheese',
      ]);
    });

    test('a list without sections has no headers', () {
      final rows = ShoppingListController.buildRows(const [ShoppingItem(id: 1, listId: 1, name: 'Bread')]);
      expect(rows.single.item!.name, 'Bread');
      expect(ShoppingListController.buildRows(const []), isEmpty);
    });

    test('amount text shows only what is known', () {
      expect(ShoppingListController.amountText(const ShoppingItem(listId: 1, name: 'a', quantity: 1.5, unit: 'kg')), '1.5 kg');
      expect(ShoppingListController.amountText(const ShoppingItem(listId: 1, name: 'a', quantity: 2)), '2');
      expect(ShoppingListController.amountText(const ShoppingItem(listId: 1, name: 'a', unit: 'bunch')), 'bunch');
      expect(ShoppingListController.amountText(const ShoppingItem(listId: 1, name: 'a')), '');
    });
  });
}
