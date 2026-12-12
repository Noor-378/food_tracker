import 'package:drift/drift.dart';

import '../../app/core/constants/app_enums.dart';
import '../../app/core/database/app_database.dart';
import '../../app/core/utils/day_key.dart';
import '../local/data_change_notifier.dart';
import '../local/food_mappers.dart';
import '../models/food_entry.dart';
import '../models/meal_plan.dart';
import '../models/nutrients.dart';
import '../models/nutrition_reference.dart';
import '../models/nutrition_summary.dart';

class PlanItemNotPlannedException implements Exception {
  const PlanItemNotPlannedException(this.itemId);

  final int itemId;

  @override
  String toString() => 'Meal plan item $itemId is not in the planned state';
}

class MealPlanRepository {
  MealPlanRepository(this._database, this._notifier, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final AppDatabase _database;
  final DataChangeNotifier _notifier;
  final DateTime Function() _clock;

  int get _now => toEpochMillis(_clock());

  MealPlanItem _fromRow(MealPlanItemRow row, int dayKey) => MealPlanItem(
        id: row.id,
        dayKey: dayKey,
        templateId: row.templateId,
        mealType: row.mealType,
        title: row.title,
        plannedQuantity: row.plannedQuantity,
        plannedUnit: row.plannedUnit,
        reference: NutritionReference(
          amount: row.referenceAmount,
          unit: row.referenceUnit,
          servingSize: row.servingSizeGrams,
        ),
        perReference: Nutrients(
          calories: row.calories,
          protein: row.protein,
          carbs: row.carbs,
          fat: row.fat,
          fiber: row.fiber,
          sugar: row.sugar,
          sodium: row.sodium,
          cholesterol: row.cholesterol,
        ),
        totals: Nutrients(
          calories: row.caloriesTotal,
          protein: row.proteinTotal,
          carbs: row.carbsTotal,
          fat: row.fatTotal,
          fiber: row.fiberTotal,
          sugar: row.sugarTotal,
          sodium: row.sodiumTotal,
          cholesterol: row.cholesterolTotal,
        ),
        status: row.status,
        consumedEntryId: row.consumedEntryId,
        sortOrder: row.sortOrder,
      );

  MealPlanItemsCompanion _toCompanion(MealPlanItem item, {required int planId, required int now}) =>
      MealPlanItemsCompanion(
        planId: Value(planId),
        templateId: Value(item.templateId),
        mealType: Value(item.mealType),
        title: Value(item.title.trim()),
        plannedQuantity: Value(item.plannedQuantity),
        plannedUnit: Value(item.plannedUnit),
        referenceAmount: Value(item.reference.amount),
        referenceUnit: Value(item.reference.unit),
        servingSizeGrams: Value(item.reference.servingSize),
        calories: Value(item.perReference.calories),
        protein: Value(item.perReference.protein),
        carbs: Value(item.perReference.carbs),
        fat: Value(item.perReference.fat),
        fiber: Value(item.perReference.fiber),
        sugar: Value(item.perReference.sugar),
        sodium: Value(item.perReference.sodium),
        cholesterol: Value(item.perReference.cholesterol),
        caloriesTotal: Value(item.totals.calories),
        proteinTotal: Value(item.totals.protein),
        carbsTotal: Value(item.totals.carbs),
        fatTotal: Value(item.totals.fat),
        fiberTotal: Value(item.totals.fiber),
        sugarTotal: Value(item.totals.sugar),
        sodiumTotal: Value(item.totals.sodium),
        cholesterolTotal: Value(item.totals.cholesterol),
        updatedAt: Value(now),
      );

  Future<List<MealPlanItem>> itemsForDay(int dayKey) async {
    final query = _database.select(_database.mealPlanItems).join([
      innerJoin(_database.mealPlans, _database.mealPlans.id.equalsExp(_database.mealPlanItems.planId)),
    ])
      ..where(_database.mealPlans.dayKey.equals(dayKey))
      ..orderBy([
        OrderingTerm.asc(_database.mealPlanItems.sortOrder),
        OrderingTerm.asc(_database.mealPlanItems.id),
      ]);
    final rows = await query.get();
    return rows.map((row) => _fromRow(row.readTable(_database.mealPlanItems), dayKey)).toList(growable: false);
  }

  Future<MealPlanItem?> getItem(int id) async {
    final query = _database.select(_database.mealPlanItems).join([
      innerJoin(_database.mealPlans, _database.mealPlans.id.equalsExp(_database.mealPlanItems.planId)),
    ])
      ..where(_database.mealPlanItems.id.equals(id));
    final row = await query.getSingleOrNull();
    if (row == null) return null;
    return _fromRow(row.readTable(_database.mealPlanItems), row.readTable(_database.mealPlans).dayKey);
  }

  Future<Map<int, PlanDayOverview>> overviewForRange(int startDayKey, int endDayKey) async {
    final rows = await _database.customSelect(
      'SELECT p.day_key AS day_key, COUNT(i.id) AS item_count, '
      "SUM(CASE WHEN i.status = 'planned' THEN 1 ELSE 0 END) AS planned_count, "
      'COALESCE(SUM(i.calories_total), 0) AS calories_sum, COUNT(i.calories_total) AS calories_known '
      'FROM meal_plans p JOIN meal_plan_items i ON i.plan_id = p.id '
      'WHERE p.day_key BETWEEN ? AND ? GROUP BY p.day_key',
      variables: [Variable.withInt(startDayKey), Variable.withInt(endDayKey)],
      readsFrom: {_database.mealPlans, _database.mealPlanItems},
    ).get();
    return {
      for (final row in rows)
        row.read<int>('day_key'): PlanDayOverview(
          dayKey: row.read<int>('day_key'),
          itemCount: row.read<int>('item_count'),
          plannedCount: row.read<int>('planned_count'),
          calories: NutrientTotal(
            sum: (row.read<double>('calories_sum') * 100).roundToDouble() / 100,
            knownCount: row.read<int>('calories_known'),
            entryCount: row.read<int>('item_count'),
          ),
        ),
    };
  }

  Future<int> _planIdFor(int dayKey, int now) async {
    await _database.into(_database.mealPlans).insert(
          MealPlansCompanion.insert(dayKey: dayKey, createdAt: now, updatedAt: now),
          mode: InsertMode.insertOrIgnore,
        );
    final plan = await (_database.select(_database.mealPlans)..where((table) => table.dayKey.equals(dayKey)))
        .getSingle();
    return plan.id;
  }

  Future<int> _nextSortOrder(int planId) async {
    final maxOrder = _database.mealPlanItems.sortOrder.max();
    final current = await (_database.selectOnly(_database.mealPlanItems)
          ..addColumns([maxOrder])
          ..where(_database.mealPlanItems.planId.equals(planId)))
        .map((row) => row.read(maxOrder))
        .getSingle();
    return (current ?? -1) + 1;
  }

  Future<int> _insertItem(MealPlanItem item, int now, {bool keepSortOrder = false, bool keepId = false}) async {
    final planId = await _planIdFor(item.dayKey, now);
    final sortOrder = keepSortOrder ? item.sortOrder : await _nextSortOrder(planId);
    final templateId = item.templateId;
    final templateExists = templateId != null &&
        await (_database.select(_database.foodTemplates)..where((table) => table.id.equals(templateId)))
                .getSingleOrNull() !=
            null;
    return _database.into(_database.mealPlanItems).insert(
          _toCompanion(item, planId: planId, now: now).copyWith(
            id: keepId && item.id != null ? Value(item.id!) : const Value.absent(),
            templateId: Value(templateExists ? templateId : null),
            status: Value(item.status),
            consumedEntryId: Value(item.consumedEntryId),
            sortOrder: Value(sortOrder),
            createdAt: Value(now),
          ),
        );
  }

  Future<int> addItem(MealPlanItem item) async {
    final now = _now;
    final id = await _database.transaction(
      () => _insertItem(item.isPlanned ? item : item.copyForDay(item.dayKey), now),
    );
    _notifier.notify(DataChange.mealPlans);
    return id;
  }

  Future<void> updatePlannedItem(MealPlanItem item) async {
    final id = item.id;
    if (id == null) throw ArgumentError('Plan item id is required for update');
    final now = _now;
    await _database.transaction(() async {
      final existing = await getItem(id);
      if (existing == null) throw StateError('Meal plan item $id no longer exists');
      if (!existing.isPlanned) throw PlanItemNotPlannedException(id);
      final planId = await _planIdFor(item.dayKey, now);
      await (_database.update(_database.mealPlanItems)
            ..where((table) => table.id.equals(id) & table.status.equalsValue(MealPlanItemStatus.planned)))
          .write(
        MealPlanItemsCompanion(
          planId: Value(planId),
          mealType: Value(item.mealType),
          plannedQuantity: Value(item.plannedQuantity),
          plannedUnit: Value(item.plannedUnit),
          caloriesTotal: Value(item.totals.calories),
          proteinTotal: Value(item.totals.protein),
          carbsTotal: Value(item.totals.carbs),
          fatTotal: Value(item.totals.fat),
          fiberTotal: Value(item.totals.fiber),
          sugarTotal: Value(item.totals.sugar),
          sodiumTotal: Value(item.totals.sodium),
          cholesterolTotal: Value(item.totals.cholesterol),
          updatedAt: Value(now),
        ),
      );
    });
    _notifier.notify(DataChange.mealPlans);
  }

  Future<MealPlanItem?> deleteItem(int id) async {
    final deleted = await _database.transaction(() async {
      final item = await getItem(id);
      if (item == null) return null;
      await (_database.delete(_database.mealPlanItems)..where((table) => table.id.equals(id))).go();
      return item;
    });
    if (deleted != null) _notifier.notify(DataChange.mealPlans);
    return deleted;
  }

  Future<void> restoreItem(MealPlanItem item) async {
    final now = _now;
    await _database.transaction(() async {
      final entryId = item.consumedEntryId;
      final entryExists = entryId != null &&
          await (_database.select(_database.foodEntries)..where((table) => table.id.equals(entryId)))
                  .getSingleOrNull() !=
              null;
      final linkFree = entryId != null &&
          await (_database.select(_database.mealPlanItems)
                    ..where((table) => table.consumedEntryId.equals(entryId)))
                  .getSingleOrNull() ==
              null;
      final restored = MealPlanItem(
        id: item.id,
        dayKey: item.dayKey,
        templateId: item.templateId,
        mealType: item.mealType,
        title: item.title,
        plannedQuantity: item.plannedQuantity,
        plannedUnit: item.plannedUnit,
        reference: item.reference,
        perReference: item.perReference,
        totals: item.totals,
        status: item.status,
        consumedEntryId: entryExists && linkFree ? entryId : null,
        sortOrder: item.sortOrder,
      );
      await _insertItem(restored, now, keepSortOrder: true, keepId: true);
    });
    _notifier.notify(DataChange.mealPlans);
  }

  Future<int> copyDay(int fromDayKey, int toDayKey) async {
    if (fromDayKey == toDayKey) return 0;
    final items = await itemsForDay(fromDayKey);
    if (items.isEmpty) return 0;
    final now = _now;
    await _database.transaction(() async {
      for (final item in items) {
        await _insertItem(item.copyForDay(toDayKey), now);
      }
    });
    _notifier.notify(DataChange.mealPlans);
    return items.length;
  }

  Future<int> markConsumed(int itemId, {required DateTime consumedAt}) async {
    final now = _now;
    var usedTemplate = false;
    final entryId = await _database.transaction(() async {
      final item = await getItem(itemId);
      if (item == null) throw StateError('Meal plan item $itemId no longer exists');
      if (!item.isPlanned || item.consumedEntryId != null) throw PlanItemNotPlannedException(itemId);
      if (DayKey.fromDate(consumedAt) != item.dayKey) {
        throw ArgumentError.value(consumedAt, 'consumedAt', 'Must fall on the planned day ${item.dayKey}');
      }
      final templateId = item.templateId;
      final template = templateId == null
          ? null
          : await (_database.select(_database.foodTemplates)..where((table) => table.id.equals(templateId)))
              .getSingleOrNull();
      final entry = FoodEntry(
        title: item.title,
        description: template?.description,
        imagePath: template?.imagePath,
        categoryId: template?.categoryId,
        templateId: template?.id,
        mealType: item.mealType,
        consumedAt: consumedAt,
        reference: item.reference,
        perReference: item.perReference,
        consumedQuantity: item.plannedQuantity,
        consumedUnit: item.plannedUnit,
        portionDescription: template?.portionDescription,
        totals: item.totals,
      );
      final newEntryId = await _database.into(_database.foodEntries).insert(entryToCompanion(entry, nowMillis: now));
      if (template != null) {
        usedTemplate = true;
        await _database.customUpdate(
          'UPDATE food_templates SET use_count = use_count + 1, last_used_at = ? WHERE id = ?',
          variables: [Variable.withInt(now), Variable.withInt(template.id)],
          updates: {_database.foodTemplates},
        );
      }
      final updated = await (_database.update(_database.mealPlanItems)
            ..where((table) =>
                table.id.equals(itemId) &
                table.status.equalsValue(MealPlanItemStatus.planned) &
                table.consumedEntryId.isNull()))
          .write(
        MealPlanItemsCompanion(
          status: const Value(MealPlanItemStatus.consumed),
          consumedEntryId: Value(newEntryId),
          updatedAt: Value(now),
        ),
      );
      if (updated != 1) throw PlanItemNotPlannedException(itemId);
      return newEntryId;
    });
    _notifier.notify(DataChange.entries);
    _notifier.notify(DataChange.mealPlans);
    if (usedTemplate) _notifier.notify(DataChange.templates);
    return entryId;
  }

  Future<void> revertToPlanned(int itemId) async {
    final now = _now;
    var removedEntry = false;
    await _database.transaction(() async {
      final item = await getItem(itemId);
      if (item == null) throw StateError('Meal plan item $itemId no longer exists');
      if (item.isPlanned) return;
      final entryId = item.consumedEntryId;
      if (entryId != null) {
        removedEntry =
            await (_database.delete(_database.foodEntries)..where((table) => table.id.equals(entryId))).go() > 0;
      }
      await (_database.update(_database.mealPlanItems)..where((table) => table.id.equals(itemId))).write(
        MealPlanItemsCompanion(
          status: const Value(MealPlanItemStatus.planned),
          consumedEntryId: const Value(null),
          updatedAt: Value(now),
        ),
      );
    });
    if (removedEntry) _notifier.notify(DataChange.entries);
    _notifier.notify(DataChange.mealPlans);
  }
}
