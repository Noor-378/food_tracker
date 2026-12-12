import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/core/database/app_database.dart';
import 'package:food_tracker/data/local/data_change_notifier.dart';
import 'package:food_tracker/data/local/food_mappers.dart';
import 'package:food_tracker/data/models/food_category.dart';
import 'package:food_tracker/data/models/food_template.dart';
import 'package:food_tracker/data/models/nutrients.dart';
import 'package:food_tracker/data/models/nutrition_reference.dart';

import '../helpers/test_environment.dart';

void main() {
  late TestEnvironment environment;

  setUp(() async => environment = await TestEnvironment.create());

  group('FoodEntryRepository', () {
    test('round trips every field and keeps unknown nutrients null', () async {
      final id = await environment.entries.add(
        sampleEntry(calories: 210, protein: null, notes: 'note', imagePath: 'images/a.jpg').copyWith(),
      );
      final loaded = (await environment.entries.getById(id))!;
      expect(loaded.title, 'Oatmeal');
      expect(loaded.totals.calories, 210);
      expect(loaded.totals.protein, isNull);
      expect(loaded.totals.fat, isNull);
      expect(loaded.notes, 'note');
      expect(loaded.imagePath, 'images/a.jpg');
      expect(loaded.consumedAt, testNow);
      expect(loaded.dayKey, testToday);
      expect(loaded.mealType, MealType.breakfast);
    });

    test('blank optional text is stored as null and titles are trimmed', () async {
      final entry = sampleEntry(title: '  Toast  ', notes: '   ');
      final id = await environment.entries.add(entry);
      final loaded = (await environment.entries.getById(id))!;
      expect(loaded.title, 'Toast');
      expect(loaded.notes, isNull);
    });

    test('entriesForDay returns only that day in time order', () async {
      await environment.entries.add(sampleEntry(title: 'Dinner', at: DateTime(2026, 12, 11, 20)));
      await environment.entries.add(sampleEntry(title: 'Breakfast', at: DateTime(2026, 12, 11, 7)));
      await environment.entries.add(sampleEntry(title: 'Yesterday', at: DateTime(2026, 12, 10, 12)));
      final day = await environment.entries.entriesForDay(testToday);
      expect(day.map((entry) => entry.title), ['Breakfast', 'Dinner']);
    });

    test('adding from a template increments its usage', () async {
      final templateId = await environment.templates.save(sampleTemplate());
      await environment.entries.add(sampleEntry(templateId: templateId));
      await environment.entries.add(sampleEntry(templateId: templateId));
      final row = await (environment.database.select(environment.database.foodTemplates)
            ..where((table) => table.id.equals(templateId)))
          .getSingle();
      expect(row.useCount, 2);
      expect(row.lastUsedAt, toEpochMillis(testNow));
    });

    test('saving as favorite creates a linked favorite template', () async {
      final id = await environment.entries.add(sampleEntry(title: 'Smoothie'), saveAsFavoriteTemplate: true);
      final entry = (await environment.entries.getById(id))!;
      final template = (await environment.templates.getById(entry.templateId!))!;
      expect(template.title, 'Smoothie');
      expect(template.isFavorite, isTrue);
      expect(template.useCount, 1);
    });

    test('saving as favorite from an existing template marks that template', () async {
      final templateId = await environment.templates.save(sampleTemplate());
      await environment.entries.add(sampleEntry(templateId: templateId), saveAsFavoriteTemplate: true);
      expect((await environment.templates.getById(templateId))!.isFavorite, isTrue);
      expect(await environment.templates.getTemplates(), hasLength(1));
    });

    test('update changes content and rejects missing entries', () async {
      final id = await environment.entries.add(sampleEntry());
      final loaded = (await environment.entries.getById(id))!;
      await environment.entries.update(loaded.copyWith(mealType: MealType.dinner));
      expect((await environment.entries.getById(id))!.mealType, MealType.dinner);
      await expectLater(environment.entries.update(loaded.copyWith(id: 999)), throwsStateError);
    });

    test('delete then restore brings back the same entry and its plan link', () async {
      final id = await environment.entries.add(sampleEntry());
      final database = environment.database;
      final planId = await database.into(database.mealPlans).insert(
            MealPlansCompanion.insert(dayKey: testToday, createdAt: 0, updatedAt: 0),
          );
      final itemId = await database.into(database.mealPlanItems).insert(
            MealPlanItemsCompanion.insert(
              planId: planId,
              mealType: MealType.breakfast,
              title: 'Oatmeal',
              status: const Value(MealPlanItemStatus.consumed),
              consumedEntryId: Value(id),
              createdAt: 0,
              updatedAt: 0,
            ),
          );

      final deleted = (await environment.entries.delete(id))!;
      expect(await environment.entries.getById(id), isNull);
      expect(deleted.linkedPlanItemIds, [itemId]);

      await environment.entries.restore(deleted);
      final restored = (await environment.entries.getById(id))!;
      expect(restored.title, 'Oatmeal');
      final item = await (database.select(database.mealPlanItems)..where((table) => table.id.equals(itemId)))
          .getSingle();
      expect(item.consumedEntryId, id);
    });

    test('restore drops references that were deleted meanwhile', () async {
      final categoryId = await environment.categories.add(const FoodCategory(nameEn: 'Temp', nameAr: 'مؤقت'));
      final id = await environment.entries.add(sampleEntry(categoryId: categoryId));
      final deleted = (await environment.entries.delete(id))!;
      await environment.categories.delete(categoryId);
      await environment.entries.restore(deleted);
      expect((await environment.entries.getById(id))!.categoryId, isNull);
    });

    test('deleting a missing entry returns null', () async {
      expect(await environment.entries.delete(12345), isNull);
    });

    test('duplicate keeps the time by default or moves it to a new day', () async {
      final id = await environment.entries.add(sampleEntry());
      final sameId = await environment.entries.duplicate(id);
      final movedId = await environment.entries.duplicate(id, consumedAt: DateTime(2026, 12, 12, 9));
      expect(sameId, isNot(id));
      expect((await environment.entries.getById(sameId))!.consumedAt, testNow);
      final moved = (await environment.entries.getById(movedId))!;
      expect(moved.dayKey, 20261212);
      expect(moved.totals, (await environment.entries.getById(id))!.totals);
      await expectLater(environment.entries.duplicate(999), throwsStateError);
    });

    test('search matches title, description and notes newest first with paging', () async {
      await environment.entries.add(sampleEntry(title: 'Chicken salad', at: DateTime(2026, 12, 1)));
      await environment.entries.add(sampleEntry(title: 'Soup', notes: 'with chicken', at: DateTime(2026, 12, 5)));
      await environment.entries.add(sampleEntry(title: 'Bread', at: DateTime(2026, 12, 6)));
      final results = await environment.entries.search('chicken');
      expect(results.map((entry) => entry.title), ['Soup', 'Chicken salad']);
      expect(await environment.entries.search('chicken', limit: 1, offset: 1), hasLength(1));
      expect(await environment.entries.search('   '), isEmpty);
    });

    test('search treats wildcard characters literally', () async {
      await environment.entries.add(sampleEntry(title: '100% juice'));
      await environment.entries.add(sampleEntry(title: '100 grams'));
      expect((await environment.entries.search('100%')).map((entry) => entry.title), ['100% juice']);
      expect(await environment.entries.search('_'), isEmpty);
    });

    test('recentDistinct returns the newest entry for each title', () async {
      await environment.entries.add(sampleEntry(title: 'Coffee', calories: 5, at: DateTime(2026, 12, 1)));
      await environment.entries.add(sampleEntry(title: 'coffee ', calories: 10, at: DateTime(2026, 12, 3)));
      await environment.entries.add(sampleEntry(title: 'Tea', at: DateTime(2026, 12, 2)));
      final recent = await environment.entries.recentDistinct();
      expect(recent.map((entry) => entry.title), ['coffee', 'Tea']);
      expect(recent.first.totals.calories, 10);
      expect((await environment.entries.recentDistinct(query: 'te')).single.title, 'Tea');
    });

    test('referencedImagePaths includes entries and templates', () async {
      await environment.entries.add(sampleEntry(imagePath: 'images/a.jpg'));
      await environment.templates.save(
        const FoodTemplate(title: 'T', imagePath: 'images/b.jpg'),
      );
      expect(await environment.entries.referencedImagePaths(), {'images/a.jpg', 'images/b.jpg'});
    });

    test('writes notify listeners', () async {
      final changes = <DataChange>[];
      final subscription = environment.notifier.changes.listen(changes.add);
      addTearDown(subscription.cancel);
      final id = await environment.entries.add(sampleEntry());
      await environment.entries.delete(id);
      await pumpEventQueue();
      expect(changes, [DataChange.entries, DataChange.entries]);
    });

    test('day queries stay fast with thousands of entries', () async {
      final database = environment.database;
      final now = toEpochMillis(testNow);
      await database.batch((batch) {
        for (var index = 0; index < 5000; index++) {
          final at = testNow.subtract(Duration(hours: index * 3));
          batch.insert(
            database.foodEntries,
            entryToCompanion(sampleEntry(title: 'Food $index', at: at), nowMillis: now),
          );
        }
      });
      final stopwatch = Stopwatch()..start();
      final day = await environment.entries.entriesForDay(testToday);
      final search = await environment.entries.search('Food 4', limit: 30);
      stopwatch.stop();
      expect(day, isNotEmpty);
      expect(search, hasLength(30));
      expect(stopwatch.elapsedMilliseconds, lessThan(500));
    });
  });

  group('FoodTemplateRepository', () {
    test('saves ingredients and replaces them on update', () async {
      final id = await environment.templates.save(
        sampleTemplate(ingredients: const [
          TemplateIngredient(name: 'Milk', quantity: 200, unit: 'ml'),
          TemplateIngredient(name: 'Oats'),
        ]),
      );
      final saved = (await environment.templates.getById(id))!;
      expect(saved.ingredients.map((ingredient) => ingredient.name), ['Milk', 'Oats']);
      expect(saved.reference, const NutritionReference(amount: 100, unit: NutritionUnit.gram));

      await environment.templates.save(saved.copyWith(ingredients: const [TemplateIngredient(name: 'Water')]));
      expect((await environment.templates.getById(id))!.ingredients.single.name, 'Water');
    });

    test('updating a deleted template fails without side effects', () async {
      await expectLater(environment.templates.save(sampleTemplate().copyWith(id: 77)), throwsStateError);
      expect(await environment.templates.getTemplates(), isEmpty);
    });

    test('lists favorites first and filters by favorite and query', () async {
      await environment.templates.save(sampleTemplate(title: 'Apple'));
      await environment.templates.save(sampleTemplate(title: 'Banana', isFavorite: true));
      await environment.templates.save(sampleTemplate(title: 'Cherry'));
      expect((await environment.templates.getTemplates()).map((t) => t.title), ['Banana', 'Apple', 'Cherry']);
      expect((await environment.templates.getTemplates(favoritesOnly: true)).single.title, 'Banana');
      expect((await environment.templates.getTemplates(query: 'err')).single.title, 'Cherry');
    });

    test('setFavorite and delete', () async {
      final id = await environment.templates.save(sampleTemplate());
      await environment.templates.setFavorite(id, true);
      expect((await environment.templates.getById(id))!.isFavorite, isTrue);
      await environment.templates.delete(id);
      expect(await environment.templates.getById(id), isNull);
    });

    test('toggleEntryFavorite creates a template once and then toggles it', () async {
      final entryId = await environment.entries.add(sampleEntry(title: 'Wrap'));
      final entry = (await environment.entries.getById(entryId))!;
      final templateId = await environment.templates.toggleEntryFavorite(entry);
      final linked = (await environment.entries.getById(entryId))!;
      expect(linked.templateId, templateId);
      expect((await environment.templates.getById(templateId))!.isFavorite, isTrue);

      final again = await environment.templates.toggleEntryFavorite(linked);
      expect(again, templateId);
      expect((await environment.templates.getById(templateId))!.isFavorite, isFalse);
      expect(await environment.templates.getTemplates(), hasLength(1));
    });

    test('toggleEntryFavorite requires a saved entry', () async {
      await expectLater(environment.templates.toggleEntryFavorite(sampleEntry()), throwsArgumentError);
    });
  });

  group('CategoryRepository', () {
    test('new categories are appended after the defaults', () async {
      final before = await environment.categories.getAll();
      final id = await environment.categories.add(
        const FoodCategory(nameEn: ' Seafood ', nameAr: 'مأكولات بحرية', iconKey: 'seafood'),
      );
      final after = await environment.categories.getAll();
      expect(after.length, before.length + 1);
      expect(after.last.id, id);
      expect(after.last.nameEn, 'Seafood');
      expect(after.last.sortOrder, before.last.sortOrder + 1);
      expect(after.last.isDefault, isFalse);
    });

    test('update renames a category', () async {
      final category = (await environment.categories.getAll()).first;
      await environment.categories.update(category.copyWith(nameEn: 'Burgers'));
      expect((await environment.categories.getAll()).first.nameEn, 'Burgers');
      await expectLater(
        environment.categories.update(const FoodCategory(nameEn: 'x', nameAr: 'y')),
        throwsArgumentError,
      );
    });

    test('deleting a used category keeps its entries without a category', () async {
      final category = (await environment.categories.getAll()).first;
      final entryId = await environment.entries.add(sampleEntry(categoryId: category.id));
      expect(await environment.categories.countUsage(category.id!), 1);
      await environment.categories.delete(category.id!);
      final entry = (await environment.entries.getById(entryId))!;
      expect(entry.categoryId, isNull);
      expect(entry.title, 'Oatmeal');
    });

    test('nutrients written through a template keep known zeros', () async {
      final id = await environment.templates.save(
        const FoodTemplate(title: 'Water', perReference: Nutrients(calories: 0)),
      );
      final template = (await environment.templates.getById(id))!;
      expect(template.perReference.calories, 0);
      expect(template.perReference.protein, isNull);
    });
  });
}
