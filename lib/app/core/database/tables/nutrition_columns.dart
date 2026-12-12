import 'package:drift/drift.dart';

import '../../constants/app_enums.dart';

mixin ReferenceNutritionColumns on Table {
  RealColumn get referenceAmount => real().nullable()();
  TextColumn get referenceUnit => textEnum<NutritionUnit>().nullable()();
  RealColumn get servingSizeGrams => real().nullable()();
  RealColumn get calories => real().nullable()();
  RealColumn get protein => real().nullable()();
  RealColumn get carbs => real().nullable()();
  RealColumn get fat => real().nullable()();
  RealColumn get fiber => real().nullable()();
  RealColumn get sugar => real().nullable()();
  RealColumn get sodium => real().nullable()();
  RealColumn get cholesterol => real().nullable()();
}

mixin ConsumedNutritionColumns on Table {
  RealColumn get caloriesTotal => real().nullable()();
  RealColumn get proteinTotal => real().nullable()();
  RealColumn get carbsTotal => real().nullable()();
  RealColumn get fatTotal => real().nullable()();
  RealColumn get fiberTotal => real().nullable()();
  RealColumn get sugarTotal => real().nullable()();
  RealColumn get sodiumTotal => real().nullable()();
  RealColumn get cholesterolTotal => real().nullable()();
}

mixin TimestampColumns on Table {
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
}
