import 'package:drift/drift.dart';

import '../../app/core/constants/app_enums.dart';
import '../../app/core/database/app_database.dart';
import '../local/data_change_notifier.dart';
import '../local/food_mappers.dart';
import '../models/food_entry.dart';

class DeletedFoodEntry {
  const DeletedFoodEntry({required this.entry, required this.linkedPlanItemIds});

  final FoodEntry entry;
  final List<int> linkedPlanItemIds;
}

class FoodEntryRepository {
  FoodEntryRepository(this._database, this._notifier, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final AppDatabase _database;
  final DataChangeNotifier _notifier;
  final DateTime Function() _clock;

  int get _now => toEpochMillis(_clock());

  Future<List<FoodEntry>> entriesForDay(int dayKey) async {
    final rows = await (_database.select(_database.foodEntries)
          ..where((table) => table.dayKey.equals(dayKey))
          ..orderBy([
            (table) => OrderingTerm.asc(table.consumedAt),
            (table) => OrderingTerm.asc(table.id),
          ]))
        .get();
    return rows.map(entryFromRow).toList(growable: false);
  }

  Future<FoodEntry?> getById(int id) async {
    final row = await (_database.select(_database.foodEntries)..where((table) => table.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : entryFromRow(row);
  }

  Future<int> add(FoodEntry entry, {bool saveAsFavoriteTemplate = false}) async {
    final now = _now;
    final id = await _database.transaction(() async {
      var toInsert = entry;
      if (saveAsFavoriteTemplate && entry.templateId == null) {
        final templateId = await _database.into(_database.foodTemplates).insert(
              templateToCompanion(templateFromEntry(entry, isFavorite: true), nowMillis: now)
                  .copyWith(createdAt: Value(now)),
            );
        toInsert = entry.copyWith(templateId: templateId);
      }
      final templateId = toInsert.templateId;
      if (templateId != null) {
        await _database.customUpdate(
          'UPDATE food_templates SET use_count = use_count + 1, last_used_at = ?, '
          'is_favorite = CASE WHEN ? THEN 1 ELSE is_favorite END WHERE id = ?',
          variables: [
            Variable.withInt(now),
            Variable.withBool(saveAsFavoriteTemplate),
            Variable.withInt(templateId),
          ],
          updates: {_database.foodTemplates},
        );
      }
      return _database
          .into(_database.foodEntries)
          .insert(entryToCompanion(toInsert.withoutId(), nowMillis: now));
    });
    _notifier.notify(DataChange.entries);
    if (saveAsFavoriteTemplate || entry.templateId != null) _notifier.notify(DataChange.templates);
    return id;
  }

  Future<void> update(FoodEntry entry) async {
    final id = entry.id;
    if (id == null) throw ArgumentError('Entry id is required for update');
    final updated = await (_database.update(_database.foodEntries)..where((table) => table.id.equals(id)))
        .write(entryToCompanion(entry, nowMillis: _now));
    if (updated == 0) throw StateError('Food entry $id no longer exists');
    _notifier.notify(DataChange.entries);
  }

  Future<DeletedFoodEntry?> delete(int id) async {
    final deleted = await _database.transaction(() async {
      final entry = await getById(id);
      if (entry == null) return null;
      final linkedPlanItemIds = await (_database.selectOnly(_database.mealPlanItems)
            ..addColumns([_database.mealPlanItems.id])
            ..where(_database.mealPlanItems.consumedEntryId.equals(id)))
          .map((row) => row.read(_database.mealPlanItems.id)!)
          .get();
      await (_database.delete(_database.foodEntries)..where((table) => table.id.equals(id))).go();
      return DeletedFoodEntry(entry: entry, linkedPlanItemIds: linkedPlanItemIds);
    });
    if (deleted != null) _notifier.notify(DataChange.entries);
    return deleted;
  }

  Future<void> restore(DeletedFoodEntry deleted) async {
    final entry = deleted.entry;
    await _database.transaction(() async {
      final templateId = entry.templateId;
      final templateExists = templateId != null &&
          await (_database.select(_database.foodTemplates)
                ..where((table) => table.id.equals(templateId)))
              .getSingleOrNull() !=
              null;
      final categoryId = entry.categoryId;
      final categoryExists = categoryId != null &&
          await (_database.select(_database.categories)..where((table) => table.id.equals(categoryId)))
                  .getSingleOrNull() !=
              null;
      final companion = entryToCompanion(entry, nowMillis: _now, keepId: true).copyWith(
        templateId: Value(templateExists ? templateId : null),
        categoryId: Value(categoryExists ? categoryId : null),
      );
      await _database.into(_database.foodEntries).insert(companion);
      if (deleted.linkedPlanItemIds.isNotEmpty) {
        await (_database.update(_database.mealPlanItems)
              ..where((table) =>
                  table.id.isIn(deleted.linkedPlanItemIds) &
                  table.consumedEntryId.isNull() &
                  table.status.equalsValue(MealPlanItemStatus.consumed)))
            .write(MealPlanItemsCompanion(consumedEntryId: Value(entry.id)));
      }
    });
    _notifier.notify(DataChange.entries);
  }

  Future<int> duplicate(int id, {DateTime? consumedAt}) async {
    final entry = await getById(id);
    if (entry == null) throw StateError('Food entry $id no longer exists');
    final copy = (consumedAt == null ? entry : entry.copyWith(consumedAt: consumedAt)).withoutId();
    return add(copy);
  }

  Future<List<FoodEntry>> search(String query, {int limit = 30, int offset = 0}) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];
    final pattern = '%${escapeLikePattern(trimmed)}%';
    final rows = await (_database.select(_database.foodEntries)
          ..where((table) =>
              table.title.like(pattern, escapeChar: r'\') |
              table.description.like(pattern, escapeChar: r'\') |
              table.notes.like(pattern, escapeChar: r'\'))
          ..orderBy([
            (table) => OrderingTerm.desc(table.consumedAt),
            (table) => OrderingTerm.desc(table.id),
          ])
          ..limit(limit, offset: offset))
        .get();
    return rows.map(entryFromRow).toList(growable: false);
  }

  Future<List<FoodEntry>> recentDistinct({String query = '', int limit = 30}) async {
    final trimmed = query.trim();
    final filter = trimmed.isEmpty ? '' : r"WHERE title LIKE ? ESCAPE '\'";
    final rows = await _database.customSelect(
      'SELECT * FROM food_entries WHERE id IN ('
      'SELECT MAX(id) FROM food_entries $filter GROUP BY lower(trim(title))'
      ') ORDER BY consumed_at DESC, id DESC LIMIT ?',
      variables: [
        if (trimmed.isNotEmpty) Variable.withString('%${escapeLikePattern(trimmed)}%'),
        Variable.withInt(limit),
      ],
      readsFrom: {_database.foodEntries},
    ).get();
    return rows.map((row) => entryFromRow(_database.foodEntries.map(row.data))).toList(growable: false);
  }

  Future<Set<String>> referencedImagePaths() async {
    final rows = await _database.customSelect(
      'SELECT image_path FROM food_entries WHERE image_path IS NOT NULL '
      'UNION SELECT image_path FROM food_templates WHERE image_path IS NOT NULL',
      readsFrom: {_database.foodEntries, _database.foodTemplates},
    ).get();
    return rows.map((row) => row.read<String>('image_path')).toSet();
  }
}
