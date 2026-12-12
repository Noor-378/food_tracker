import '../../app/core/constants/app_enums.dart';
import '../../app/core/database/app_database.dart';
import '../local/data_change_notifier.dart';

class AppSettingsRepository {
  AppSettingsRepository(this._database, this._notifier);

  static const String waterGoalKey = 'water_goal_ml';
  static const int defaultWaterGoalMl = 2000;
  static const String weightUnitKey = 'weight_unit';
  static const String lengthUnitKey = 'length_unit';

  final AppDatabase _database;
  final DataChangeNotifier _notifier;

  Future<String?> getValue(String key) async {
    final row = await (_database.select(_database.appSettings)..where((table) => table.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  Future<void> setValue(String key, String value) async {
    await _database.into(_database.appSettings).insertOnConflictUpdate(
          AppSettingsCompanion.insert(key: key, value: value),
        );
    _notifier.notify(DataChange.settings);
  }

  Future<int> waterGoalMl() async {
    final stored = int.tryParse(await getValue(waterGoalKey) ?? '');
    return stored != null && stored > 0 ? stored : defaultWaterGoalMl;
  }

  Future<void> setWaterGoalMl(int value) {
    if (value <= 0) throw ArgumentError.value(value, 'value', 'Water goal must be positive');
    return setValue(waterGoalKey, '$value');
  }

  Future<WeightUnit> weightUnit() async =>
      WeightUnit.values.asNameMap()[await getValue(weightUnitKey)] ?? WeightUnit.kilogram;

  Future<void> setWeightUnit(WeightUnit unit) => setValue(weightUnitKey, unit.name);

  Future<LengthUnit> lengthUnit() async =>
      LengthUnit.values.asNameMap()[await getValue(lengthUnitKey)] ?? LengthUnit.centimeter;

  Future<void> setLengthUnit(LengthUnit unit) => setValue(lengthUnitKey, unit.name);
}
