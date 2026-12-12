import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/services/app_logger.dart';
import 'package:food_tracker/data/models/food_category.dart';
import 'package:food_tracker/modules/categories/categories_controller.dart';
import 'package:food_tracker/modules/food/food_detail_controller.dart';
import 'package:food_tracker/modules/food/food_picker_controller.dart';
import 'package:food_tracker/modules/templates/templates_controller.dart';
import 'package:get/get.dart';

import '../helpers/test_app.dart';
import '../helpers/test_environment.dart';

void main() {
  late TestEnvironment environment;
  late List<String> logs;
  late LogSink originalSink;

  setUp(() async {
    resetGetX();
    environment = await TestEnvironment.create();
    logs = [];
    originalSink = AppLogger.sink;
    AppLogger.sink = logs.add;
  });

  tearDown(() {
    AppLogger.sink = originalSink;
    Get.reset();
  });

  group('FoodDetailController', () {
    Future<FoodDetailController> create(int id) async {
      final controller = FoodDetailController(
        entryId: id,
        entries: environment.entries,
        templates: environment.templates,
        categories: environment.categories,
        notifier: environment.notifier,
        clock: () => DateTime(2026, 12, 12, 8),
      );
      controller.onInit();
      await pumpEventQueue();
      addTearDown(controller.onClose);
      return controller;
    }

    test('loads the entry with its category', () async {
      final category = (await environment.categories.getAll()).first;
      final id = await environment.entries.add(sampleEntry(categoryId: category.id));
      final controller = await create(id);
      expect(controller.entry!.id, id);
      expect(controller.category, category);
      expect(controller.isFavorite, isFalse);
    });

    test('a missing entry shows an error', () async {
      final controller = await create(999);
      expect(controller.entry, isNull);
      expect(controller.errorKey, 'error_entry_missing');
    });

    test('toggling favorite creates a favorite template and refreshes', () async {
      final id = await environment.entries.add(sampleEntry());
      final controller = await create(id);
      await controller.toggleFavorite();
      await pumpEventQueue();
      expect(controller.isFavorite, isTrue);
      await controller.toggleFavorite();
      await pumpEventQueue();
      expect(controller.isFavorite, isFalse);
    });

    test('duplicate keeps the day and log again uses now', () async {
      final id = await environment.entries.add(sampleEntry());
      final controller = await create(id);
      await controller.duplicate();
      await controller.logAgainNow();
      expect(await environment.entries.entriesForDay(testToday), hasLength(2));
      expect(await environment.entries.entriesForDay(20261212), hasLength(1));
    });
  });

  group('FoodPickerController', () {
    Future<FoodPickerController> create() async {
      final controller = FoodPickerController(
        args: const FoodPickerArgs(),
        entries: environment.entries,
        templates: environment.templates,
        debounce: Duration.zero,
      );
      controller.onInit();
      await pumpEventQueue();
      addTearDown(controller.onClose);
      return controller;
    }

    test('loads favorites, templates and recent entries per tab', () async {
      await environment.templates.save(sampleTemplate(title: 'Fav', isFavorite: true));
      await environment.templates.save(sampleTemplate(title: 'Plain'));
      await environment.entries.add(sampleEntry(title: 'Logged'));
      final controller = await create();

      expect(controller.templates.map((t) => t.title), ['Fav']);
      controller.selectTab(FoodPickerTab.templates);
      await pumpEventQueue();
      expect(controller.templates.map((t) => t.title), ['Fav', 'Plain']);
      controller.selectTab(FoodPickerTab.recent);
      await pumpEventQueue();
      expect(controller.recentEntries.single.title, 'Logged');
    });

    test('search filters the current tab', () async {
      await environment.templates.save(sampleTemplate(title: 'Apple pie', isFavorite: true));
      await environment.templates.save(sampleTemplate(title: 'Banana bread', isFavorite: true));
      final controller = await create();
      controller.onQueryChanged('banana');
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await pumpEventQueue();
      expect(controller.templates.single.title, 'Banana bread');
    });
  });

  group('CategoriesController', () {
    Future<CategoriesController> create() async {
      final controller = CategoriesController(environment.categories, environment.notifier);
      controller.onInit();
      await pumpEventQueue();
      addTearDown(controller.onClose);
      return controller;
    }

    test('loads the default categories', () async {
      final controller = await create();
      expect(controller.categories, hasLength(8));
    });

    test('editor requires both names before saving', () async {
      final controller = await create();
      controller.startEditing();
      controller.nameEnController.text = 'Seafood';
      expect(await controller.saveEditor(), isFalse);
      expect(controller.showEditorErrors, isTrue);

      controller.nameArController.text = 'مأكولات بحرية';
      controller.setEditorIcon('seafood');
      controller.setEditorColor(CategoriesController.palette[3]);
      expect(await controller.saveEditor(), isTrue);
      await pumpEventQueue();
      final added = controller.categories.last;
      expect(added.nameEn, 'Seafood');
      expect(added.iconKey, 'seafood');
      expect(added.colorValue, CategoriesController.palette[3]);
    });

    test('editing prefills and updates the category', () async {
      final controller = await create();
      final first = controller.categories.first;
      controller.startEditing(first);
      expect(controller.nameEnController.text, first.nameEn);
      controller.nameEnController.text = 'Burgers';
      expect(await controller.saveEditor(), isTrue);
      await pumpEventQueue();
      expect(controller.categories.first.nameEn, 'Burgers');
      expect(controller.categories, hasLength(8));
    });

    test('delete removes the category but not its entries', () async {
      final controller = await create();
      final category = controller.categories.first;
      final entryId = await environment.entries.add(sampleEntry(categoryId: category.id));
      expect(await controller.delete(category, confirm: false), isTrue);
      await pumpEventQueue();
      expect(controller.categories, hasLength(7));
      expect((await environment.entries.getById(entryId))!.categoryId, isNull);
      expect(await controller.delete(const FoodCategory(nameEn: 'x', nameAr: 'y'), confirm: false), isFalse);
    });
  });

  group('TemplatesController', () {
    Future<TemplatesController> create() async {
      final controller = TemplatesController(environment.templates, environment.notifier, debounce: Duration.zero);
      controller.onInit();
      await pumpEventQueue();
      addTearDown(controller.onClose);
      return controller;
    }

    test('lists templates and filters favorites', () async {
      await environment.templates.save(sampleTemplate(title: 'A'));
      await environment.templates.save(sampleTemplate(title: 'B', isFavorite: true));
      final controller = await create();
      expect(controller.templates, hasLength(2));
      controller.setFavoritesOnly(true);
      await pumpEventQueue();
      expect(controller.templates.single.title, 'B');
    });

    test('toggle favorite and delete refresh the list', () async {
      await environment.templates.save(sampleTemplate(title: 'A'));
      final controller = await create();
      await controller.toggleFavorite(controller.templates.single);
      await pumpEventQueue();
      expect(controller.templates.single.isFavorite, isTrue);
      expect(await controller.delete(controller.templates.single, confirm: false), isTrue);
      await pumpEventQueue();
      expect(controller.templates, isEmpty);
    });

    test('search narrows results', () async {
      await environment.templates.save(sampleTemplate(title: 'Hummus'));
      await environment.templates.save(sampleTemplate(title: 'Falafel'));
      final controller = await create();
      controller.onQueryChanged('hum');
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await pumpEventQueue();
      expect(controller.templates.single.title, 'Hummus');
    });
  });
}
