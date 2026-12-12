import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/core/utils/day_key.dart';
import 'package:food_tracker/data/local/data_change_notifier.dart';
import 'package:food_tracker/data/models/food_template.dart';
import 'package:food_tracker/data/models/meal_plan.dart';
import 'package:food_tracker/data/models/nutrients.dart';
import 'package:food_tracker/data/repositories/meal_plan_repository.dart';

import '../helpers/test_environment.dart';

void main() {
  late TestEnvironment environment;
  late MealPlanRepository plans;
  late List<DataChange> changes;

  setUp(() async {
    environment = await TestEnvironment.create();
    plans = environment.plans;
    changes = [];
    final subscription = environment.notifier.changes.listen(changes.add);
    addTearDown(subscription.cancel);
  });

  Future<FoodTemplate> savedTemplate({String title = 'Greek yogurt'}) async {
    final id = await environment.templates.save(sampleTemplate(title: title));
    return (await environment.templates.getById(id))!;
  }

  Future<int> plan({
    int dayKey = testToday,
    MealType mealType = MealType.breakfast,
    FoodTemplate? template,
    double? quantity,
  }) async {
    final source = template ?? await savedTemplate();
    return plans.addItem(MealPlanItem.fromTemplate(source, dayKey: dayKey, mealType: mealType, quantity: quantity));
  }

  Future<int> entryCount() async => (await environment.database.select(environment.database.foodEntries).get()).length;

  group('adding and reading', () {
    test('creates the day plan on first add and keeps insertion order', () async {
      final template = await savedTemplate();
      final first = await plan(template: template, mealType: MealType.dinner);
      final second = await plan(template: template, mealType: MealType.breakfast);
      final items = await plans.itemsForDay(testToday);
      expect(items.map((item) => item.id), [first, second]);
      expect(items.map((item) => item.sortOrder), [0, 1]);
      expect(items.first.dayKey, testToday);
      expect(await environment.database.select(environment.database.mealPlans).get(), hasLength(1));
      expect(await plans.itemsForDay(20261212), isEmpty);
      await pumpEventQueue();
      expect(changes.where((change) => change == DataChange.mealPlans), hasLength(2));
    });

    test('planned items are a snapshot that survives template edits and deletion', () async {
      final template = await savedTemplate();
      final id = await plan(template: template);
      await environment.templates.save(
        FoodTemplate(
          id: template.id,
          title: 'Renamed',
          reference: template.reference,
          perReference: const Nutrients(calories: 999),
        ),
      );
      var item = (await plans.getItem(id))!;
      expect(item.title, 'Greek yogurt');
      expect(item.totals.calories, 90);

      await environment.templates.delete(template.id!);
      item = (await plans.getItem(id))!;
      expect(item.templateId, isNull);
      expect(item.totals.calories, 90);
    });

    test('planned food is never counted as eaten', () async {
      await plan(quantity: 300);
      expect(await environment.entries.entriesForDay(testToday), isEmpty);
    });

    test('week overview counts items, planned items and known calories', () async {
      final template = await savedTemplate();
      await plan(template: template, dayKey: 20261212);
      await plan(template: template, dayKey: 20261212);
      await plans.addItem(
        const MealPlanItem(dayKey: 20261212, mealType: MealType.snack, title: 'Unknown snack'),
      );
      await plan(template: template, dayKey: 20261219);
      await plan(template: template, dayKey: 20261230);

      final overview = await plans.overviewForRange(20261212, 20261219);
      expect(overview.keys, unorderedEquals([20261212, 20261219]));
      final day = overview[20261212]!;
      expect(day.itemCount, 3);
      expect(day.plannedCount, 3);
      expect(day.calories.sum, 180);
      expect(day.calories.knownCount, 2);
      expect(day.calories.isComplete, isFalse);
    });

    test('updates the portion and meal of a planned item', () async {
      final id = await plan();
      final item = (await plans.getItem(id))!;
      await plans.updatePlannedItem(item.withPortion(quantity: 300, unit: NutritionUnit.gram, mealType: MealType.dinner));
      final updated = (await plans.getItem(id))!;
      expect(updated.plannedQuantity, 300);
      expect(updated.totals.calories, 180);
      expect(updated.mealType, MealType.dinner);
    });

    test('a logged item cannot be edited', () async {
      final id = await plan();
      await plans.markConsumed(id, consumedAt: testNow);
      final item = (await plans.getItem(id))!;
      expect(
        () => plans.updatePlannedItem(item.withPortion(quantity: 10, unit: NutritionUnit.gram)),
        throwsA(isA<PlanItemNotPlannedException>()),
      );
    });

    test('copying a day duplicates every item as planned', () async {
      final template = await savedTemplate();
      final consumed = await plan(template: template, dayKey: 20261210);
      await plan(template: template, dayKey: 20261210, mealType: MealType.dinner);
      await plans.markConsumed(consumed, consumedAt: DateTime(2026, 12, 10, 8));

      expect(await plans.copyDay(20261210, 20261215), 2);
      final copies = await plans.itemsForDay(20261215);
      expect(copies, hasLength(2));
      expect(copies.every((item) => item.isPlanned && item.consumedEntryId == null), isTrue);
      expect(copies.map((item) => item.mealType), [MealType.breakfast, MealType.dinner]);
      expect(await plans.copyDay(20261210, 20261210), 0);
      expect(await plans.copyDay(20261201, 20261215), 0);
    });

    test('delete and restore bring back the same item', () async {
      final id = await plan();
      await plans.markConsumed(id, consumedAt: testNow);
      final deleted = (await plans.deleteItem(id))!;
      expect(await plans.getItem(id), isNull);
      expect(await plans.deleteItem(id), isNull);
      await plans.restoreItem(deleted);
      final restored = (await plans.getItem(id))!;
      expect(restored.isConsumed, isTrue);
      expect(restored.consumedEntryId, deleted.consumedEntryId);
      expect(restored.title, deleted.title);
    });
  });

  group('logging planned food', () {
    test('creates one diary entry from the snapshot and links it in one step', () async {
      final template = await savedTemplate();
      final id = await plan(template: template, mealType: MealType.lunch, quantity: 200);
      await pumpEventQueue();
      changes.clear();

      final entryId = await plans.markConsumed(id, consumedAt: testNow);

      final entry = (await environment.entries.getById(entryId))!;
      expect(entry.title, 'Greek yogurt');
      expect(entry.mealType, MealType.lunch);
      expect(entry.templateId, template.id);
      expect(entry.consumedQuantity, 200);
      expect(entry.totals.calories, 120);
      expect(entry.dayKey, testToday);
      final item = (await plans.getItem(id))!;
      expect(item.isConsumed, isTrue);
      expect(item.consumedEntryId, entryId);
      final templateRow = await (environment.database.select(environment.database.foodTemplates)
            ..where((table) => table.id.equals(template.id!)))
          .getSingle();
      expect(templateRow.useCount, 1);
      await pumpEventQueue();
      expect(changes, containsAll([DataChange.entries, DataChange.mealPlans, DataChange.templates]));
    });

    test('logging twice is rejected and creates only one entry', () async {
      final id = await plan();
      await plans.markConsumed(id, consumedAt: testNow);
      await expectLater(plans.markConsumed(id, consumedAt: testNow), throwsA(isA<PlanItemNotPlannedException>()));
      expect(await entryCount(), 1);
    });

    test('two logs at the same time still create only one entry', () async {
      final id = await plan();
      final results = await Future.wait([
        plans.markConsumed(id, consumedAt: testNow).then<Object>((value) => value, onError: (Object error) => error),
        plans.markConsumed(id, consumedAt: testNow).then<Object>((value) => value, onError: (Object error) => error),
      ]);
      expect(results.whereType<int>(), hasLength(1));
      expect(results.whereType<PlanItemNotPlannedException>(), hasLength(1));
      expect(await entryCount(), 1);
    });

    test('a time on another day is rejected and nothing is written', () async {
      final id = await plan(dayKey: 20261212);
      await expectLater(plans.markConsumed(id, consumedAt: testNow), throwsArgumentError);
      expect(await entryCount(), 0);
      expect((await plans.getItem(id))!.isPlanned, isTrue);
    });

    test('a missing item reports an error', () async {
      await expectLater(plans.markConsumed(999, consumedAt: testNow), throwsStateError);
    });

    test('items without a template log without touching templates', () async {
      final id = await plans.addItem(
        const MealPlanItem(dayKey: testToday, mealType: MealType.snack, title: 'Apple', totals: Nutrients(calories: 80)),
      );
      final entryId = await plans.markConsumed(id, consumedAt: testNow);
      final entry = (await environment.entries.getById(entryId))!;
      expect(entry.templateId, isNull);
      expect(entry.totals.calories, 80);
    });

    test('marking as not eaten removes the diary entry and plans the item again', () async {
      final id = await plan();
      final entryId = await plans.markConsumed(id, consumedAt: testNow);
      await plans.revertToPlanned(id);
      expect(await environment.entries.getById(entryId), isNull);
      final item = (await plans.getItem(id))!;
      expect(item.isPlanned, isTrue);
      expect(item.consumedEntryId, isNull);
      await plans.markConsumed(id, consumedAt: testNow);
      expect(await entryCount(), 1);
    });

    test('deleting the diary entry keeps the item logged until undo or revert', () async {
      final id = await plan();
      final entryId = await plans.markConsumed(id, consumedAt: testNow);
      final deleted = (await environment.entries.delete(entryId))!;
      expect(deleted.linkedPlanItemIds, [id]);
      var item = (await plans.getItem(id))!;
      expect(item.isEntryMissing, isTrue);

      await environment.entries.restore(deleted);
      item = (await plans.getItem(id))!;
      expect(item.consumedEntryId, entryId);
    });

    test('undoing an entry delete does not relink an item that was planned again', () async {
      final id = await plan();
      final entryId = await plans.markConsumed(id, consumedAt: testNow);
      final deleted = (await environment.entries.delete(entryId))!;
      await plans.revertToPlanned(id);
      await environment.entries.restore(deleted);
      final item = (await plans.getItem(id))!;
      expect(item.isPlanned, isTrue);
      expect(item.consumedEntryId, isNull);
    });

    test('a past day can be logged on that day', () async {
      final id = await plan(dayKey: 20261205, mealType: MealType.dinner);
      final consumedAt = PlanConsumption.consumedAtFor(dayKey: 20261205, mealType: MealType.dinner, now: testNow)!;
      final entryId = await plans.markConsumed(id, consumedAt: consumedAt);
      final entry = (await environment.entries.getById(entryId))!;
      expect(entry.dayKey, 20261205);
      expect(entry.consumedAt, DateTime(2026, 12, 5, 19));
    });
  });

  test('week overview stays fast with a year of plans', () async {
    final template = await savedTemplate();
    final base = MealPlanItem.fromTemplate(template, dayKey: 20260101, mealType: MealType.lunch);
    await environment.database.transaction(() async {
      for (var day = 0; day < 365; day++) {
        for (var meal = 0; meal < 4; meal++) {
          await plans.addItem(base.copyForDay(DayKey.addDays(20260101, day)));
        }
      }
    });
    final stopwatch = Stopwatch()..start();
    final overview = await plans.overviewForRange(20260601, 20260607);
    final items = await plans.itemsForDay(20260603);
    stopwatch.stop();
    expect(overview, hasLength(7));
    expect(items, hasLength(4));
    expect(stopwatch.elapsedMilliseconds, lessThan(200));
  });
}
