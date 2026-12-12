import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/core/services/app_logger.dart';
import 'package:food_tracker/app/core/utils/date_range.dart';
import 'package:food_tracker/app/localization/app_translations.dart';
import 'package:food_tracker/data/models/food_template.dart';
import 'package:food_tracker/data/models/meal_plan.dart';
import 'package:food_tracker/data/models/shopping.dart';
import 'package:food_tracker/data/repositories/shopping_repository.dart';
import 'package:food_tracker/modules/shopping/shopping_list_controller.dart';
import 'package:food_tracker/modules/shopping/shopping_lists_controller.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../helpers/test_app.dart';
import '../helpers/test_environment.dart';

class _FailingShopping extends Fake implements ShoppingRepository {
  @override
  Future<List<ShoppingList>> lists() => Future.error(StateError('db locked'));

  @override
  Future<ShoppingList?> getList(int id) => Future.error(StateError('db locked'));

  @override
  Future<void> setPurchased(int id, bool purchased) => Future.error(StateError('db locked'));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => initializeDateFormatting());
  late TestEnvironment environment;
  late List<String> logs;
  late LogSink originalSink;

  setUp(() async {
    resetGetX();
    Get.addTranslations(AppTranslations().keys);
    Get.locale = const Locale('en', 'US');
    environment = await TestEnvironment.create();
    logs = [];
    originalSink = AppLogger.sink;
    AppLogger.sink = logs.add;
  });

  tearDown(() {
    AppLogger.sink = originalSink;
    Get.reset();
  });

  Future<T> started<T extends GetxController>(T controller) async {
    controller.onInit();
    await pumpEventQueue();
    addTearDown(() async {
      await pumpEventQueue();
      controller.onClose();
    });
    return controller;
  }

  group('ShoppingListsController', () {
    Future<ShoppingListsController> create({
      ShoppingRepository? shopping,
      DayRange? initialRange,
      bool arabic = false,
    }) =>
        started(
          ShoppingListsController(
            shopping: shopping ?? environment.shopping,
            notifier: environment.notifier,
            initialRange: initialRange,
            clock: () => testNow,
            useArabicLabels: () => arabic,
          ),
        );

    test('loads lists and follows changes', () async {
      await environment.shopping.createList('First');
      final controller = await create();
      expect(controller.isLoading, isFalse);
      expect(controller.lists.single.name, 'First');
      await environment.shopping.createList('Second');
      await pumpEventQueue();
      expect(controller.lists, hasLength(2));
    });

    test('creates a list after validating the name', () async {
      final controller = await create();
      expect(await controller.createList('  '), isNull);
      expect(controller.validateName(''), 'validation_required');
      final id = await controller.createList('Groceries');
      expect(id, isNotNull);
      await pumpEventQueue();
      expect(controller.lists.single.name, 'Groceries');
    });

    test('date presets follow the Saturday week', () async {
      final controller = await create();
      final week = controller.rangeFor(ShoppingRangePreset.thisWeek);
      expect((week.startDayKey, week.endDayKey), (20261205, 20261211));
      final next = controller.rangeFor(ShoppingRangePreset.nextWeek);
      expect((next.startDayKey, next.endDayKey), (20261212, 20261218));
      final days = controller.rangeFor(ShoppingRangePreset.next7Days);
      expect((days.startDayKey, days.endDayKey), (20261211, 20261217));
      expect(controller.rangeFor(ShoppingRangePreset.custom).startDayKey, 20261205);
      expect(controller.defaultName(), 'Shopping Dec 11, 2026');
    });

    test('a range passed from the planner is handed out once', () async {
      final controller = await create(initialRange: DayRange(20261212, 20261218));
      expect(controller.takePendingRange()!.startDayKey, 20261212);
      expect(controller.takePendingRange(), isNull);
    });

    test('generates a list from the plan', () async {
      final templateId = await environment.templates.save(
        sampleTemplate(ingredients: const [TemplateIngredient(name: 'Yogurt', quantity: 500, unit: 'g')]),
      );
      final template = (await environment.templates.getById(templateId))!;
      await environment.plans.addItem(MealPlanItem.fromTemplate(template, dayKey: testToday, mealType: MealType.breakfast));
      await environment.plans.addItem(const MealPlanItem(dayKey: testToday, mealType: MealType.snack, title: 'Banana'));
      final controller = await create();
      final result = await controller.generate(
        ShoppingGenerateRequest(name: 'Week', range: DayRange.single(testToday)),
      );
      expect(result!.itemCount, 1);
      expect(result.skippedTitles, ['Banana']);
      await pumpEventQueue();
      expect(controller.lists.single.itemCount, 1);
      expect(controller.isGenerating, isFalse);
    });

    test('generation with nothing to add does not create a list', () async {
      await environment.plans.addItem(const MealPlanItem(dayKey: testToday, mealType: MealType.snack, title: 'Banana'));
      final controller = await create();
      final skipped = await controller.generate(ShoppingGenerateRequest(name: 'Week', range: DayRange.single(testToday)));
      expect(skipped!.created, isFalse);
      final empty = await controller.generate(ShoppingGenerateRequest(name: 'Week', range: DayRange.single(20200101)));
      expect(empty!.skippedTitles, isEmpty);
      expect(await controller.generate(ShoppingGenerateRequest(name: '', range: DayRange.single(testToday))), isNull);
      await pumpEventQueue();
      expect(controller.lists, isEmpty);
    });

    test('renames and deletes with undo', () async {
      final id = await environment.shopping.createList('Old');
      await environment.shopping.addItem(ShoppingItem(listId: id, name: 'Milk'));
      final controller = await create();
      final list = controller.lists.single;
      expect(await controller.renameList(list, ' '), isFalse);
      expect(await controller.renameList(list, 'New'), isTrue);
      await pumpEventQueue();
      expect(controller.lists.single.name, 'New');
      final snapshot = await controller.deleteList(controller.lists.single);
      await pumpEventQueue();
      expect(controller.lists, isEmpty);
      await controller.undoDelete(snapshot!);
      await pumpEventQueue();
      expect(controller.lists.single.itemCount, 1);
      expect(await controller.deleteList(const ShoppingList(name: 'x')), isNull);
    });

    test('load failures are logged', () async {
      final controller = await create(shopping: _FailingShopping());
      expect(controller.errorKey, 'error_database');
      expect(logs.first, contains('Controller: ShoppingListsController'));
    });
  });

  group('ShoppingListController', () {
    late int listId;

    Future<ShoppingListController> create({ShoppingRepository? shopping, int? id}) => started(
          ShoppingListController(
            listId: id ?? listId,
            shopping: shopping ?? environment.shopping,
            notifier: environment.notifier,
          ),
        );

    setUp(() async {
      listId = await environment.shopping.createList('Weekly');
      await environment.shopping.addItem(ShoppingItem(listId: listId, name: 'Milk', quantity: 2, unit: 'l', categoryLabel: 'Dairy'));
      await environment.shopping.addItem(ShoppingItem(listId: listId, name: 'Bread'));
    });

    test('loads the list, rows and known sections', () async {
      final controller = await create();
      expect(controller.list!.name, 'Weekly');
      expect(controller.items, hasLength(2));
      expect(controller.rows.first.label, 'Dairy');
      expect(controller.categories, ['Dairy']);
      expect(controller.progress, 0);
    });

    test('a missing list shows not found', () async {
      final controller = await create(id: 999);
      expect(controller.notFound, isTrue);
      expect(controller.items, isEmpty);
    });

    test('checking an item updates right away and is saved', () async {
      final controller = await create();
      var itemUpdates = 0;
      controller.addListenerId(ShoppingListController.itemsId, () => itemUpdates++);
      final milk = controller.items.firstWhere((item) => item.name == 'Milk');
      final pending = controller.togglePurchased(milk);
      expect(controller.purchasedCount, 1);
      expect(controller.rows.last.item!.name, 'Milk');
      expect(controller.rows[controller.rows.length - 2].purchasedSection, isTrue);
      await pending;
      await pumpEventQueue();
      expect((await environment.shopping.items(listId)).firstWhere((item) => item.name == 'Milk').purchased, isTrue);
      expect(controller.progress, 0.5);
      expect(itemUpdates, greaterThanOrEqualTo(1));
    });

    test('a failed check is rolled back', () async {
      final controller = await create();
      final failing = ShoppingListController(listId: listId, shopping: _FailingShopping(), notifier: environment.notifier)
        ..items = controller.items;
      await failing.togglePurchased(controller.items.first);
      expect(failing.purchasedCount, 0);
      expect(logs.single, contains('Function: togglePurchased'));
    });

    test('adds and edits items with validation', () async {
      final controller = await create();
      expect(await controller.saveItem(const ShoppingItemInput(name: ' ')), isFalse);
      expect(await controller.saveItem(const ShoppingItemInput(name: 'Rice', quantity: '-1')), isFalse);
      expect(await controller.saveItem(ShoppingItemInput(name: 'Rice', unit: 'x' * 31)), isFalse);
      expect(controller.validateQuantity('abc'), 'validation_invalid_number');
      expect(await controller.saveItem(const ShoppingItemInput(name: ' Rice ', quantity: '١٫٥', unit: 'kg', category: 'Grains')), isTrue);
      await pumpEventQueue();
      final rice = controller.items.firstWhere((item) => item.name == 'Rice');
      expect(rice.quantity, 1.5);
      expect(rice.categoryLabel, 'Grains');
      await controller.togglePurchased(rice);
      expect(
        await controller.saveItem(ShoppingItemInput(id: rice.id, name: 'Brown rice', quantity: '2', unit: 'kg')),
        isTrue,
      );
      await pumpEventQueue();
      final edited = controller.items.firstWhere((item) => item.id == rice.id);
      expect(edited.name, 'Brown rice');
      expect(edited.purchased, isTrue);
      expect(edited.categoryLabel, isNull);
    });

    test('deletes an item with undo', () async {
      final controller = await create();
      final bread = controller.items.firstWhere((item) => item.name == 'Bread');
      final deleted = await controller.deleteItem(bread);
      await pumpEventQueue();
      expect(controller.items, hasLength(1));
      await controller.restore([deleted!]);
      await pumpEventQueue();
      expect(controller.items, hasLength(2));
      expect(await controller.deleteItem(const ShoppingItem(listId: 1, name: 'x')), isNull);
    });

    test('removes bought items with undo and unchecks everything', () async {
      final controller = await create();
      for (final item in controller.items) {
        await controller.togglePurchased(item);
      }
      await pumpEventQueue();
      expect(controller.hasPurchased, isTrue);
      await controller.uncheckAll();
      await pumpEventQueue();
      expect(controller.hasPurchased, isFalse);
      await controller.uncheckAll();
      await controller.togglePurchased(controller.items.first);
      await pumpEventQueue();
      final removed = await controller.clearPurchased();
      await pumpEventQueue();
      expect(removed, hasLength(1));
      expect(controller.items, hasLength(1));
      await controller.restore(removed);
      await pumpEventQueue();
      expect(controller.items, hasLength(2));
    });

    test('renames the list', () async {
      final controller = await create();
      expect(await controller.rename(''), isFalse);
      expect(await controller.rename('Party'), isTrue);
      await pumpEventQueue();
      expect(controller.list!.name, 'Party');
    });

    test('share text lists sections and checkboxes', () async {
      final controller = await create();
      await controller.togglePurchased(controller.items.firstWhere((item) => item.name == 'Bread'));
      await pumpEventQueue();
      expect(controller.shareText(), 'Weekly\n\nDairy\n[ ] Milk - 2 l\n\nBought\n[x] Bread');
    });

    test('load failures are logged', () async {
      final controller = await create(shopping: _FailingShopping());
      expect(controller.errorKey, 'error_database');
      expect(logs.first, contains('Controller: ShoppingListController'));
    });
  });
}
