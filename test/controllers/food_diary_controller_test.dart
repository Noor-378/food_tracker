import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/core/services/app_logger.dart';
import 'package:food_tracker/data/models/food_entry.dart';
import 'package:food_tracker/data/models/nutrients.dart';
import 'package:food_tracker/data/repositories/food_entry_repository.dart';
import 'package:food_tracker/modules/food_diary/food_diary_controller.dart';
import 'package:get/get.dart';

import '../helpers/test_app.dart';
import '../helpers/test_environment.dart';

class _FailingEntries extends Fake implements FoodEntryRepository {
  @override
  Future<List<FoodEntry>> entriesForDay(int dayKey) => Future.error(StateError('db locked'));
}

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

  Future<FoodDiaryController> createController({FoodEntryRepository? entries}) async {
    final controller = FoodDiaryController(
      entries: entries ?? environment.entries,
      categories: environment.categories,
      notifier: environment.notifier,
      clock: () => testNow,
      debounce: Duration.zero,
      searchPageSize: 2,
    );
    controller.onInit();
    await pumpEventQueue();
    addTearDown(controller.onClose);
    return controller;
  }

  test('starts on today and groups entries by meal in a fixed order', () async {
    await environment.entries.add(sampleEntry(title: 'Pasta', mealType: MealType.dinner, at: DateTime(2026, 12, 11, 19)));
    await environment.entries.add(sampleEntry(title: 'Eggs', mealType: MealType.breakfast, at: DateTime(2026, 12, 11, 8)));
    await environment.entries.add(sampleEntry(title: 'Gum', mealType: null, at: DateTime(2026, 12, 11, 10)));
    await environment.entries.add(sampleEntry(title: 'Toast', mealType: MealType.breakfast, at: DateTime(2026, 12, 11, 9)));

    final controller = await createController();

    expect(controller.selectedDayKey, testToday);
    expect(controller.isToday, isTrue);
    expect(controller.isLoading, isFalse);
    expect(controller.groups.map((group) => group.mealType), [MealType.breakfast, MealType.dinner, null]);
    expect(controller.groups.first.entries.map((entry) => entry.title), ['Eggs', 'Toast']);
    expect(controller.rows, hasLength(7));
    expect(controller.rows.first, isA<DiaryHeaderRow>());
  });

  test('day totals skip unknown values and report completeness', () async {
    await environment.entries.add(sampleEntry(calories: 200, protein: 10));
    await environment.entries.add(sampleEntry(calories: null, protein: null));
    final controller = await createController();
    final calories = controller.daySummary[NutrientKey.calories];
    expect(calories.sum, 200);
    expect(calories.knownCount, 1);
    expect(calories.entryCount, 2);
    expect(calories.isComplete, isFalse);
    expect(controller.groups.single.summary[NutrientKey.calories].sum, 200);
  });

  test('changing the day loads that day and updates only date and list sections', () async {
    await environment.entries.add(sampleEntry(title: 'Yesterday food', at: DateTime(2026, 12, 10, 12)));
    final controller = await createController();
    expect(controller.dayEntries, isEmpty);
    var dateUpdates = 0;
    var filterUpdates = 0;
    controller.addListenerId(FoodDiaryController.dateId, () => dateUpdates++);
    controller.addListenerId(FoodDiaryController.filtersId, () => filterUpdates++);

    controller.changeDay(-1);
    await pumpEventQueue();

    expect(controller.selectedDayKey, 20261210);
    expect(controller.isToday, isFalse);
    expect(controller.dayEntries.single.title, 'Yesterday food');
    expect(dateUpdates, 1);
    expect(filterUpdates, 0);

    controller.goToToday();
    await pumpEventQueue();
    expect(controller.selectedDayKey, testToday);
  });

  test('selecting a date jumps to it', () async {
    final controller = await createController();
    controller.selectDate(DateTime(2026, 1, 15, 22));
    expect(controller.selectedDayKey, 20260115);
  });

  test('meal and category filters narrow the list and toggle off', () async {
    final categories = await environment.categories.getAll();
    await environment.entries.add(sampleEntry(title: 'A', mealType: MealType.lunch, categoryId: categories[0].id));
    await environment.entries.add(sampleEntry(title: 'B', mealType: MealType.lunch, categoryId: categories[1].id));
    await environment.entries.add(sampleEntry(title: 'C', mealType: MealType.dinner, categoryId: categories[0].id));
    final controller = await createController();

    controller.setMealFilter(MealType.lunch);
    expect(controller.visibleEntryCount, 2);
    controller.setCategoryFilter(categories[0].id);
    expect(controller.visibleEntryCount, 1);
    expect(controller.hasFilters, isTrue);
    expect(controller.daySummary.entryCount, 3);

    controller.setMealFilter(MealType.lunch);
    expect(controller.visibleEntryCount, 2);
    controller.clearFilters();
    expect(controller.visibleEntryCount, 3);
    expect(controller.hasFilters, isFalse);
  });

  test('search looks across all days and pages results', () async {
    for (var day = 1; day <= 3; day++) {
      await environment.entries.add(sampleEntry(title: 'Banana $day', at: DateTime(2026, 12, day, 9)));
    }
    final controller = await createController();

    await controller.applyQuery('banana');
    expect(controller.isSearchMode, isTrue);
    expect(controller.searchResults.map((entry) => entry.title), ['Banana 3', 'Banana 2']);
    expect(controller.hasMoreSearchResults, isTrue);

    await controller.loadMoreSearchResults();
    expect(controller.searchResults, hasLength(3));
    expect(controller.hasMoreSearchResults, isFalse);

    controller.clearSearch();
    await pumpEventQueue();
    expect(controller.isSearchMode, isFalse);
    expect(controller.searchResults, isEmpty);
  });

  test('typing debounces the search', () async {
    await environment.entries.add(sampleEntry(title: 'Kiwi'));
    final controller = await createController();
    controller.onQueryChanged('ki');
    controller.onQueryChanged('kiwi');
    await Future<void>.delayed(const Duration(milliseconds: 10));
    await pumpEventQueue();
    expect(controller.query, 'kiwi');
    expect(controller.searchResults.single.title, 'Kiwi');
  });

  test('delete without confirmation removes the entry and undo restores it', () async {
    final id = await environment.entries.add(sampleEntry());
    final controller = await createController();
    final deleted = await controller.deleteEntry(id, confirm: false);
    await pumpEventQueue();
    expect(deleted, isNotNull);
    expect(controller.dayEntries, isEmpty);

    await controller.undoDelete(deleted!);
    await pumpEventQueue();
    expect(controller.dayEntries.single.id, id);
  });

  test('duplicate adds a copy on the same day', () async {
    final id = await environment.entries.add(sampleEntry());
    final controller = await createController();
    await controller.duplicateEntry(id);
    await pumpEventQueue();
    expect(controller.dayEntries, hasLength(2));
  });

  test('reloads when entries change elsewhere', () async {
    final controller = await createController();
    var listUpdates = 0;
    controller.addListenerId(FoodDiaryController.listId, () => listUpdates++);
    await environment.entries.add(sampleEntry());
    await pumpEventQueue();
    expect(controller.dayEntries, hasLength(1));
    expect(listUpdates, greaterThan(0));
  });

  test('a deleted category clears its filter and lookup', () async {
    final category = (await environment.categories.getAll()).first;
    await environment.entries.add(sampleEntry(categoryId: category.id));
    final controller = await createController();
    controller.setCategoryFilter(category.id);
    expect(controller.categoryFor(controller.dayEntries.single), isNotNull);

    await environment.categories.delete(category.id!);
    await pumpEventQueue();

    expect(controller.categoryFilter, isNull);
    expect(controller.categoryFor(controller.dayEntries.single), isNull);
  });

  test('repository failure shows an error state and logs it', () async {
    final controller = await createController(entries: _FailingEntries());
    expect(controller.errorKey, 'error_database');
    expect(controller.isLoading, isFalse);
    expect(logs.single, contains('Function: loadDay'));
  });

  test('controller holds plain Dart state', () async {
    final controller = await createController();
    expect(controller.dayEntries, isA<List<FoodEntry>>());
    expect(controller.daySummary[NutrientKey.calories].hasData, isFalse);
    expect(Nutrients.empty.isEmpty, isTrue);
  });
}
