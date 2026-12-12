import 'package:drift/drift.dart';

import '../../app/core/database/app_database.dart';
import '../local/data_change_notifier.dart';
import '../local/food_mappers.dart';
import '../models/food_category.dart';

class CategoryRepository {
  CategoryRepository(this._database, this._notifier, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final AppDatabase _database;
  final DataChangeNotifier _notifier;
  final DateTime Function() _clock;

  int get _now => toEpochMillis(_clock());

  Future<List<FoodCategory>> getAll() async {
    final rows = await (_database.select(_database.categories)
          ..orderBy([
            (table) => OrderingTerm.asc(table.sortOrder),
            (table) => OrderingTerm.asc(table.id),
          ]))
        .get();
    return rows.map(categoryFromRow).toList(growable: false);
  }

  Future<int> add(FoodCategory category) async {
    final maxOrder = _database.categories.sortOrder.max();
    final current = await (_database.selectOnly(_database.categories)..addColumns([maxOrder]))
        .map((row) => row.read(maxOrder))
        .getSingle();
    final now = _now;
    final id = await _database.into(_database.categories).insert(
          CategoriesCompanion.insert(
            nameEn: category.nameEn.trim(),
            nameAr: category.nameAr.trim(),
            iconKey: Value(category.iconKey),
            colorValue: Value(category.colorValue),
            sortOrder: Value((current ?? -1) + 1),
            createdAt: now,
            updatedAt: now,
          ),
        );
    _notifier.notify(DataChange.categories);
    return id;
  }

  Future<void> update(FoodCategory category) async {
    final id = category.id;
    if (id == null) throw ArgumentError('Category id is required for update');
    await (_database.update(_database.categories)..where((table) => table.id.equals(id))).write(
      CategoriesCompanion(
        nameEn: Value(category.nameEn.trim()),
        nameAr: Value(category.nameAr.trim()),
        iconKey: Value(category.iconKey),
        colorValue: Value(category.colorValue),
        updatedAt: Value(_now),
      ),
    );
    _notifier.notify(DataChange.categories);
  }

  Future<void> delete(int id) async {
    await (_database.delete(_database.categories)..where((table) => table.id.equals(id))).go();
    _notifier.notify(DataChange.categories);
    _notifier.notify(DataChange.entries);
    _notifier.notify(DataChange.templates);
  }

  Future<int> countUsage(int id) async {
    final count = _database.foodEntries.id.count();
    return (_database.selectOnly(_database.foodEntries)
          ..addColumns([count])
          ..where(_database.foodEntries.categoryId.equals(id)))
        .map((row) => row.read(count) ?? 0)
        .getSingle();
  }
}
