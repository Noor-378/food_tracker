// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, CategoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameEnMeta = const VerificationMeta('nameEn');
  @override
  late final GeneratedColumn<String> nameEn = GeneratedColumn<String>(
    'name_en',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameArMeta = const VerificationMeta('nameAr');
  @override
  late final GeneratedColumn<String> nameAr = GeneratedColumn<String>(
    'name_ar',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconKeyMeta = const VerificationMeta(
    'iconKey',
  );
  @override
  late final GeneratedColumn<String> iconKey = GeneratedColumn<String>(
    'icon_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _colorValueMeta = const VerificationMeta(
    'colorValue',
  );
  @override
  late final GeneratedColumn<int> colorValue = GeneratedColumn<int>(
    'color_value',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isDefaultMeta = const VerificationMeta(
    'isDefault',
  );
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
    'is_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    id,
    nameEn,
    nameAr,
    iconKey,
    colorValue,
    sortOrder,
    isDefault,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<CategoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    } else if (isInserting) {
      context.missing(_nameEnMeta);
    }
    if (data.containsKey('name_ar')) {
      context.handle(
        _nameArMeta,
        nameAr.isAcceptableOrUnknown(data['name_ar']!, _nameArMeta),
      );
    } else if (isInserting) {
      context.missing(_nameArMeta);
    }
    if (data.containsKey('icon_key')) {
      context.handle(
        _iconKeyMeta,
        iconKey.isAcceptableOrUnknown(data['icon_key']!, _iconKeyMeta),
      );
    }
    if (data.containsKey('color_value')) {
      context.handle(
        _colorValueMeta,
        colorValue.isAcceptableOrUnknown(data['color_value']!, _colorValueMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('is_default')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CategoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      )!,
      nameAr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_ar'],
      )!,
      iconKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_key'],
      ),
      colorValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_value'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default'],
      )!,
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class CategoryRow extends DataClass implements Insertable<CategoryRow> {
  final int createdAt;
  final int updatedAt;
  final int id;
  final String nameEn;
  final String nameAr;
  final String? iconKey;
  final int? colorValue;
  final int sortOrder;
  final bool isDefault;
  const CategoryRow({
    required this.createdAt,
    required this.updatedAt,
    required this.id,
    required this.nameEn,
    required this.nameAr,
    this.iconKey,
    this.colorValue,
    required this.sortOrder,
    required this.isDefault,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['id'] = Variable<int>(id);
    map['name_en'] = Variable<String>(nameEn);
    map['name_ar'] = Variable<String>(nameAr);
    if (!nullToAbsent || iconKey != null) {
      map['icon_key'] = Variable<String>(iconKey);
    }
    if (!nullToAbsent || colorValue != null) {
      map['color_value'] = Variable<int>(colorValue);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    map['is_default'] = Variable<bool>(isDefault);
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      id: Value(id),
      nameEn: Value(nameEn),
      nameAr: Value(nameAr),
      iconKey: iconKey == null && nullToAbsent
          ? const Value.absent()
          : Value(iconKey),
      colorValue: colorValue == null && nullToAbsent
          ? const Value.absent()
          : Value(colorValue),
      sortOrder: Value(sortOrder),
      isDefault: Value(isDefault),
    );
  }

  factory CategoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryRow(
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      id: serializer.fromJson<int>(json['id']),
      nameEn: serializer.fromJson<String>(json['nameEn']),
      nameAr: serializer.fromJson<String>(json['nameAr']),
      iconKey: serializer.fromJson<String?>(json['iconKey']),
      colorValue: serializer.fromJson<int?>(json['colorValue']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'id': serializer.toJson<int>(id),
      'nameEn': serializer.toJson<String>(nameEn),
      'nameAr': serializer.toJson<String>(nameAr),
      'iconKey': serializer.toJson<String?>(iconKey),
      'colorValue': serializer.toJson<int?>(colorValue),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'isDefault': serializer.toJson<bool>(isDefault),
    };
  }

  CategoryRow copyWith({
    int? createdAt,
    int? updatedAt,
    int? id,
    String? nameEn,
    String? nameAr,
    Value<String?> iconKey = const Value.absent(),
    Value<int?> colorValue = const Value.absent(),
    int? sortOrder,
    bool? isDefault,
  }) => CategoryRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    id: id ?? this.id,
    nameEn: nameEn ?? this.nameEn,
    nameAr: nameAr ?? this.nameAr,
    iconKey: iconKey.present ? iconKey.value : this.iconKey,
    colorValue: colorValue.present ? colorValue.value : this.colorValue,
    sortOrder: sortOrder ?? this.sortOrder,
    isDefault: isDefault ?? this.isDefault,
  );
  CategoryRow copyWithCompanion(CategoriesCompanion data) {
    return CategoryRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      id: data.id.present ? data.id.value : this.id,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
      nameAr: data.nameAr.present ? data.nameAr.value : this.nameAr,
      iconKey: data.iconKey.present ? data.iconKey.value : this.iconKey,
      colorValue: data.colorValue.present
          ? data.colorValue.value
          : this.colorValue,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('nameEn: $nameEn, ')
          ..write('nameAr: $nameAr, ')
          ..write('iconKey: $iconKey, ')
          ..write('colorValue: $colorValue, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isDefault: $isDefault')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdAt,
    updatedAt,
    id,
    nameEn,
    nameAr,
    iconKey,
    colorValue,
    sortOrder,
    isDefault,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.id == this.id &&
          other.nameEn == this.nameEn &&
          other.nameAr == this.nameAr &&
          other.iconKey == this.iconKey &&
          other.colorValue == this.colorValue &&
          other.sortOrder == this.sortOrder &&
          other.isDefault == this.isDefault);
}

class CategoriesCompanion extends UpdateCompanion<CategoryRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> id;
  final Value<String> nameEn;
  final Value<String> nameAr;
  final Value<String?> iconKey;
  final Value<int?> colorValue;
  final Value<int> sortOrder;
  final Value<bool> isDefault;
  const CategoriesCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.nameAr = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.colorValue = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isDefault = const Value.absent(),
  });
  CategoriesCompanion.insert({
    required int createdAt,
    required int updatedAt,
    this.id = const Value.absent(),
    required String nameEn,
    required String nameAr,
    this.iconKey = const Value.absent(),
    this.colorValue = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isDefault = const Value.absent(),
  }) : createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       nameEn = Value(nameEn),
       nameAr = Value(nameAr);
  static Insertable<CategoryRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? id,
    Expression<String>? nameEn,
    Expression<String>? nameAr,
    Expression<String>? iconKey,
    Expression<int>? colorValue,
    Expression<int>? sortOrder,
    Expression<bool>? isDefault,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (id != null) 'id': id,
      if (nameEn != null) 'name_en': nameEn,
      if (nameAr != null) 'name_ar': nameAr,
      if (iconKey != null) 'icon_key': iconKey,
      if (colorValue != null) 'color_value': colorValue,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (isDefault != null) 'is_default': isDefault,
    });
  }

  CategoriesCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? id,
    Value<String>? nameEn,
    Value<String>? nameAr,
    Value<String?>? iconKey,
    Value<int?>? colorValue,
    Value<int>? sortOrder,
    Value<bool>? isDefault,
  }) {
    return CategoriesCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      id: id ?? this.id,
      nameEn: nameEn ?? this.nameEn,
      nameAr: nameAr ?? this.nameAr,
      iconKey: iconKey ?? this.iconKey,
      colorValue: colorValue ?? this.colorValue,
      sortOrder: sortOrder ?? this.sortOrder,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    if (nameAr.present) {
      map['name_ar'] = Variable<String>(nameAr.value);
    }
    if (iconKey.present) {
      map['icon_key'] = Variable<String>(iconKey.value);
    }
    if (colorValue.present) {
      map['color_value'] = Variable<int>(colorValue.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('nameEn: $nameEn, ')
          ..write('nameAr: $nameAr, ')
          ..write('iconKey: $iconKey, ')
          ..write('colorValue: $colorValue, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isDefault: $isDefault')
          ..write(')'))
        .toString();
  }
}

class $FoodTemplatesTable extends FoodTemplates
    with TableInfo<$FoodTemplatesTable, FoodTemplateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoodTemplatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _referenceAmountMeta = const VerificationMeta(
    'referenceAmount',
  );
  @override
  late final GeneratedColumn<double> referenceAmount = GeneratedColumn<double>(
    'reference_amount',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<NutritionUnit?, String>
  referenceUnit = GeneratedColumn<String>(
    'reference_unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<NutritionUnit?>($FoodTemplatesTable.$converterreferenceUnitn);
  static const VerificationMeta _servingSizeGramsMeta = const VerificationMeta(
    'servingSizeGrams',
  );
  @override
  late final GeneratedColumn<double> servingSizeGrams = GeneratedColumn<double>(
    'serving_size_grams',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _caloriesMeta = const VerificationMeta(
    'calories',
  );
  @override
  late final GeneratedColumn<double> calories = GeneratedColumn<double>(
    'calories',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _proteinMeta = const VerificationMeta(
    'protein',
  );
  @override
  late final GeneratedColumn<double> protein = GeneratedColumn<double>(
    'protein',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _carbsMeta = const VerificationMeta('carbs');
  @override
  late final GeneratedColumn<double> carbs = GeneratedColumn<double>(
    'carbs',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fatMeta = const VerificationMeta('fat');
  @override
  late final GeneratedColumn<double> fat = GeneratedColumn<double>(
    'fat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fiberMeta = const VerificationMeta('fiber');
  @override
  late final GeneratedColumn<double> fiber = GeneratedColumn<double>(
    'fiber',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sugarMeta = const VerificationMeta('sugar');
  @override
  late final GeneratedColumn<double> sugar = GeneratedColumn<double>(
    'sugar',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sodiumMeta = const VerificationMeta('sodium');
  @override
  late final GeneratedColumn<double> sodium = GeneratedColumn<double>(
    'sodium',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cholesterolMeta = const VerificationMeta(
    'cholesterol',
  );
  @override
  late final GeneratedColumn<double> cholesterol = GeneratedColumn<double>(
    'cholesterol',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id) ON DELETE SET NULL',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<MealType?, String> mealType =
      GeneratedColumn<String>(
        'meal_type',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<MealType?>($FoodTemplatesTable.$convertermealTypen);
  static const VerificationMeta _defaultQuantityMeta = const VerificationMeta(
    'defaultQuantity',
  );
  @override
  late final GeneratedColumn<double> defaultQuantity = GeneratedColumn<double>(
    'default_quantity',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<NutritionUnit?, String>
  defaultUnit = GeneratedColumn<String>(
    'default_unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<NutritionUnit?>($FoodTemplatesTable.$converterdefaultUnitn);
  static const VerificationMeta _portionDescriptionMeta =
      const VerificationMeta('portionDescription');
  @override
  late final GeneratedColumn<String> portionDescription =
      GeneratedColumn<String>(
        'portion_description',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _useCountMeta = const VerificationMeta(
    'useCount',
  );
  @override
  late final GeneratedColumn<int> useCount = GeneratedColumn<int>(
    'use_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastUsedAtMeta = const VerificationMeta(
    'lastUsedAt',
  );
  @override
  late final GeneratedColumn<int> lastUsedAt = GeneratedColumn<int>(
    'last_used_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    referenceAmount,
    referenceUnit,
    servingSizeGrams,
    calories,
    protein,
    carbs,
    fat,
    fiber,
    sugar,
    sodium,
    cholesterol,
    createdAt,
    updatedAt,
    id,
    title,
    description,
    imagePath,
    categoryId,
    mealType,
    defaultQuantity,
    defaultUnit,
    portionDescription,
    isFavorite,
    useCount,
    lastUsedAt,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'food_templates';
  @override
  VerificationContext validateIntegrity(
    Insertable<FoodTemplateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('reference_amount')) {
      context.handle(
        _referenceAmountMeta,
        referenceAmount.isAcceptableOrUnknown(
          data['reference_amount']!,
          _referenceAmountMeta,
        ),
      );
    }
    if (data.containsKey('serving_size_grams')) {
      context.handle(
        _servingSizeGramsMeta,
        servingSizeGrams.isAcceptableOrUnknown(
          data['serving_size_grams']!,
          _servingSizeGramsMeta,
        ),
      );
    }
    if (data.containsKey('calories')) {
      context.handle(
        _caloriesMeta,
        calories.isAcceptableOrUnknown(data['calories']!, _caloriesMeta),
      );
    }
    if (data.containsKey('protein')) {
      context.handle(
        _proteinMeta,
        protein.isAcceptableOrUnknown(data['protein']!, _proteinMeta),
      );
    }
    if (data.containsKey('carbs')) {
      context.handle(
        _carbsMeta,
        carbs.isAcceptableOrUnknown(data['carbs']!, _carbsMeta),
      );
    }
    if (data.containsKey('fat')) {
      context.handle(
        _fatMeta,
        fat.isAcceptableOrUnknown(data['fat']!, _fatMeta),
      );
    }
    if (data.containsKey('fiber')) {
      context.handle(
        _fiberMeta,
        fiber.isAcceptableOrUnknown(data['fiber']!, _fiberMeta),
      );
    }
    if (data.containsKey('sugar')) {
      context.handle(
        _sugarMeta,
        sugar.isAcceptableOrUnknown(data['sugar']!, _sugarMeta),
      );
    }
    if (data.containsKey('sodium')) {
      context.handle(
        _sodiumMeta,
        sodium.isAcceptableOrUnknown(data['sodium']!, _sodiumMeta),
      );
    }
    if (data.containsKey('cholesterol')) {
      context.handle(
        _cholesterolMeta,
        cholesterol.isAcceptableOrUnknown(
          data['cholesterol']!,
          _cholesterolMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('default_quantity')) {
      context.handle(
        _defaultQuantityMeta,
        defaultQuantity.isAcceptableOrUnknown(
          data['default_quantity']!,
          _defaultQuantityMeta,
        ),
      );
    }
    if (data.containsKey('portion_description')) {
      context.handle(
        _portionDescriptionMeta,
        portionDescription.isAcceptableOrUnknown(
          data['portion_description']!,
          _portionDescriptionMeta,
        ),
      );
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    if (data.containsKey('use_count')) {
      context.handle(
        _useCountMeta,
        useCount.isAcceptableOrUnknown(data['use_count']!, _useCountMeta),
      );
    }
    if (data.containsKey('last_used_at')) {
      context.handle(
        _lastUsedAtMeta,
        lastUsedAt.isAcceptableOrUnknown(
          data['last_used_at']!,
          _lastUsedAtMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FoodTemplateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FoodTemplateRow(
      referenceAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}reference_amount'],
      ),
      referenceUnit: $FoodTemplatesTable.$converterreferenceUnitn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}reference_unit'],
        ),
      ),
      servingSizeGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}serving_size_grams'],
      ),
      calories: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}calories'],
      ),
      protein: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}protein'],
      ),
      carbs: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}carbs'],
      ),
      fat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fat'],
      ),
      fiber: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fiber'],
      ),
      sugar: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sugar'],
      ),
      sodium: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sodium'],
      ),
      cholesterol: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cholesterol'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      ),
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      ),
      mealType: $FoodTemplatesTable.$convertermealTypen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}meal_type'],
        ),
      ),
      defaultQuantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}default_quantity'],
      ),
      defaultUnit: $FoodTemplatesTable.$converterdefaultUnitn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}default_unit'],
        ),
      ),
      portionDescription: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}portion_description'],
      ),
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
      useCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}use_count'],
      )!,
      lastUsedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_used_at'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $FoodTemplatesTable createAlias(String alias) {
    return $FoodTemplatesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<NutritionUnit, String, String>
  $converterreferenceUnit = const EnumNameConverter<NutritionUnit>(
    NutritionUnit.values,
  );
  static JsonTypeConverter2<NutritionUnit?, String?, String?>
  $converterreferenceUnitn = JsonTypeConverter2.asNullable(
    $converterreferenceUnit,
  );
  static JsonTypeConverter2<MealType, String, String> $convertermealType =
      const EnumNameConverter<MealType>(MealType.values);
  static JsonTypeConverter2<MealType?, String?, String?> $convertermealTypen =
      JsonTypeConverter2.asNullable($convertermealType);
  static JsonTypeConverter2<NutritionUnit, String, String>
  $converterdefaultUnit = const EnumNameConverter<NutritionUnit>(
    NutritionUnit.values,
  );
  static JsonTypeConverter2<NutritionUnit?, String?, String?>
  $converterdefaultUnitn = JsonTypeConverter2.asNullable($converterdefaultUnit);
}

class FoodTemplateRow extends DataClass implements Insertable<FoodTemplateRow> {
  final double? referenceAmount;
  final NutritionUnit? referenceUnit;
  final double? servingSizeGrams;
  final double? calories;
  final double? protein;
  final double? carbs;
  final double? fat;
  final double? fiber;
  final double? sugar;
  final double? sodium;
  final double? cholesterol;
  final int createdAt;
  final int updatedAt;
  final int id;
  final String title;
  final String? description;
  final String? imagePath;
  final int? categoryId;
  final MealType? mealType;
  final double? defaultQuantity;
  final NutritionUnit? defaultUnit;
  final String? portionDescription;
  final bool isFavorite;
  final int useCount;
  final int? lastUsedAt;
  final String? notes;
  const FoodTemplateRow({
    this.referenceAmount,
    this.referenceUnit,
    this.servingSizeGrams,
    this.calories,
    this.protein,
    this.carbs,
    this.fat,
    this.fiber,
    this.sugar,
    this.sodium,
    this.cholesterol,
    required this.createdAt,
    required this.updatedAt,
    required this.id,
    required this.title,
    this.description,
    this.imagePath,
    this.categoryId,
    this.mealType,
    this.defaultQuantity,
    this.defaultUnit,
    this.portionDescription,
    required this.isFavorite,
    required this.useCount,
    this.lastUsedAt,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || referenceAmount != null) {
      map['reference_amount'] = Variable<double>(referenceAmount);
    }
    if (!nullToAbsent || referenceUnit != null) {
      map['reference_unit'] = Variable<String>(
        $FoodTemplatesTable.$converterreferenceUnitn.toSql(referenceUnit),
      );
    }
    if (!nullToAbsent || servingSizeGrams != null) {
      map['serving_size_grams'] = Variable<double>(servingSizeGrams);
    }
    if (!nullToAbsent || calories != null) {
      map['calories'] = Variable<double>(calories);
    }
    if (!nullToAbsent || protein != null) {
      map['protein'] = Variable<double>(protein);
    }
    if (!nullToAbsent || carbs != null) {
      map['carbs'] = Variable<double>(carbs);
    }
    if (!nullToAbsent || fat != null) {
      map['fat'] = Variable<double>(fat);
    }
    if (!nullToAbsent || fiber != null) {
      map['fiber'] = Variable<double>(fiber);
    }
    if (!nullToAbsent || sugar != null) {
      map['sugar'] = Variable<double>(sugar);
    }
    if (!nullToAbsent || sodium != null) {
      map['sodium'] = Variable<double>(sodium);
    }
    if (!nullToAbsent || cholesterol != null) {
      map['cholesterol'] = Variable<double>(cholesterol);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || imagePath != null) {
      map['image_path'] = Variable<String>(imagePath);
    }
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<int>(categoryId);
    }
    if (!nullToAbsent || mealType != null) {
      map['meal_type'] = Variable<String>(
        $FoodTemplatesTable.$convertermealTypen.toSql(mealType),
      );
    }
    if (!nullToAbsent || defaultQuantity != null) {
      map['default_quantity'] = Variable<double>(defaultQuantity);
    }
    if (!nullToAbsent || defaultUnit != null) {
      map['default_unit'] = Variable<String>(
        $FoodTemplatesTable.$converterdefaultUnitn.toSql(defaultUnit),
      );
    }
    if (!nullToAbsent || portionDescription != null) {
      map['portion_description'] = Variable<String>(portionDescription);
    }
    map['is_favorite'] = Variable<bool>(isFavorite);
    map['use_count'] = Variable<int>(useCount);
    if (!nullToAbsent || lastUsedAt != null) {
      map['last_used_at'] = Variable<int>(lastUsedAt);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  FoodTemplatesCompanion toCompanion(bool nullToAbsent) {
    return FoodTemplatesCompanion(
      referenceAmount: referenceAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceAmount),
      referenceUnit: referenceUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceUnit),
      servingSizeGrams: servingSizeGrams == null && nullToAbsent
          ? const Value.absent()
          : Value(servingSizeGrams),
      calories: calories == null && nullToAbsent
          ? const Value.absent()
          : Value(calories),
      protein: protein == null && nullToAbsent
          ? const Value.absent()
          : Value(protein),
      carbs: carbs == null && nullToAbsent
          ? const Value.absent()
          : Value(carbs),
      fat: fat == null && nullToAbsent ? const Value.absent() : Value(fat),
      fiber: fiber == null && nullToAbsent
          ? const Value.absent()
          : Value(fiber),
      sugar: sugar == null && nullToAbsent
          ? const Value.absent()
          : Value(sugar),
      sodium: sodium == null && nullToAbsent
          ? const Value.absent()
          : Value(sodium),
      cholesterol: cholesterol == null && nullToAbsent
          ? const Value.absent()
          : Value(cholesterol),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      id: Value(id),
      title: Value(title),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      imagePath: imagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(imagePath),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      mealType: mealType == null && nullToAbsent
          ? const Value.absent()
          : Value(mealType),
      defaultQuantity: defaultQuantity == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultQuantity),
      defaultUnit: defaultUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultUnit),
      portionDescription: portionDescription == null && nullToAbsent
          ? const Value.absent()
          : Value(portionDescription),
      isFavorite: Value(isFavorite),
      useCount: Value(useCount),
      lastUsedAt: lastUsedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastUsedAt),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory FoodTemplateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FoodTemplateRow(
      referenceAmount: serializer.fromJson<double?>(json['referenceAmount']),
      referenceUnit: $FoodTemplatesTable.$converterreferenceUnitn.fromJson(
        serializer.fromJson<String?>(json['referenceUnit']),
      ),
      servingSizeGrams: serializer.fromJson<double?>(json['servingSizeGrams']),
      calories: serializer.fromJson<double?>(json['calories']),
      protein: serializer.fromJson<double?>(json['protein']),
      carbs: serializer.fromJson<double?>(json['carbs']),
      fat: serializer.fromJson<double?>(json['fat']),
      fiber: serializer.fromJson<double?>(json['fiber']),
      sugar: serializer.fromJson<double?>(json['sugar']),
      sodium: serializer.fromJson<double?>(json['sodium']),
      cholesterol: serializer.fromJson<double?>(json['cholesterol']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String?>(json['description']),
      imagePath: serializer.fromJson<String?>(json['imagePath']),
      categoryId: serializer.fromJson<int?>(json['categoryId']),
      mealType: $FoodTemplatesTable.$convertermealTypen.fromJson(
        serializer.fromJson<String?>(json['mealType']),
      ),
      defaultQuantity: serializer.fromJson<double?>(json['defaultQuantity']),
      defaultUnit: $FoodTemplatesTable.$converterdefaultUnitn.fromJson(
        serializer.fromJson<String?>(json['defaultUnit']),
      ),
      portionDescription: serializer.fromJson<String?>(
        json['portionDescription'],
      ),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      useCount: serializer.fromJson<int>(json['useCount']),
      lastUsedAt: serializer.fromJson<int?>(json['lastUsedAt']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'referenceAmount': serializer.toJson<double?>(referenceAmount),
      'referenceUnit': serializer.toJson<String?>(
        $FoodTemplatesTable.$converterreferenceUnitn.toJson(referenceUnit),
      ),
      'servingSizeGrams': serializer.toJson<double?>(servingSizeGrams),
      'calories': serializer.toJson<double?>(calories),
      'protein': serializer.toJson<double?>(protein),
      'carbs': serializer.toJson<double?>(carbs),
      'fat': serializer.toJson<double?>(fat),
      'fiber': serializer.toJson<double?>(fiber),
      'sugar': serializer.toJson<double?>(sugar),
      'sodium': serializer.toJson<double?>(sodium),
      'cholesterol': serializer.toJson<double?>(cholesterol),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String?>(description),
      'imagePath': serializer.toJson<String?>(imagePath),
      'categoryId': serializer.toJson<int?>(categoryId),
      'mealType': serializer.toJson<String?>(
        $FoodTemplatesTable.$convertermealTypen.toJson(mealType),
      ),
      'defaultQuantity': serializer.toJson<double?>(defaultQuantity),
      'defaultUnit': serializer.toJson<String?>(
        $FoodTemplatesTable.$converterdefaultUnitn.toJson(defaultUnit),
      ),
      'portionDescription': serializer.toJson<String?>(portionDescription),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'useCount': serializer.toJson<int>(useCount),
      'lastUsedAt': serializer.toJson<int?>(lastUsedAt),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  FoodTemplateRow copyWith({
    Value<double?> referenceAmount = const Value.absent(),
    Value<NutritionUnit?> referenceUnit = const Value.absent(),
    Value<double?> servingSizeGrams = const Value.absent(),
    Value<double?> calories = const Value.absent(),
    Value<double?> protein = const Value.absent(),
    Value<double?> carbs = const Value.absent(),
    Value<double?> fat = const Value.absent(),
    Value<double?> fiber = const Value.absent(),
    Value<double?> sugar = const Value.absent(),
    Value<double?> sodium = const Value.absent(),
    Value<double?> cholesterol = const Value.absent(),
    int? createdAt,
    int? updatedAt,
    int? id,
    String? title,
    Value<String?> description = const Value.absent(),
    Value<String?> imagePath = const Value.absent(),
    Value<int?> categoryId = const Value.absent(),
    Value<MealType?> mealType = const Value.absent(),
    Value<double?> defaultQuantity = const Value.absent(),
    Value<NutritionUnit?> defaultUnit = const Value.absent(),
    Value<String?> portionDescription = const Value.absent(),
    bool? isFavorite,
    int? useCount,
    Value<int?> lastUsedAt = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => FoodTemplateRow(
    referenceAmount: referenceAmount.present
        ? referenceAmount.value
        : this.referenceAmount,
    referenceUnit: referenceUnit.present
        ? referenceUnit.value
        : this.referenceUnit,
    servingSizeGrams: servingSizeGrams.present
        ? servingSizeGrams.value
        : this.servingSizeGrams,
    calories: calories.present ? calories.value : this.calories,
    protein: protein.present ? protein.value : this.protein,
    carbs: carbs.present ? carbs.value : this.carbs,
    fat: fat.present ? fat.value : this.fat,
    fiber: fiber.present ? fiber.value : this.fiber,
    sugar: sugar.present ? sugar.value : this.sugar,
    sodium: sodium.present ? sodium.value : this.sodium,
    cholesterol: cholesterol.present ? cholesterol.value : this.cholesterol,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    id: id ?? this.id,
    title: title ?? this.title,
    description: description.present ? description.value : this.description,
    imagePath: imagePath.present ? imagePath.value : this.imagePath,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    mealType: mealType.present ? mealType.value : this.mealType,
    defaultQuantity: defaultQuantity.present
        ? defaultQuantity.value
        : this.defaultQuantity,
    defaultUnit: defaultUnit.present ? defaultUnit.value : this.defaultUnit,
    portionDescription: portionDescription.present
        ? portionDescription.value
        : this.portionDescription,
    isFavorite: isFavorite ?? this.isFavorite,
    useCount: useCount ?? this.useCount,
    lastUsedAt: lastUsedAt.present ? lastUsedAt.value : this.lastUsedAt,
    notes: notes.present ? notes.value : this.notes,
  );
  FoodTemplateRow copyWithCompanion(FoodTemplatesCompanion data) {
    return FoodTemplateRow(
      referenceAmount: data.referenceAmount.present
          ? data.referenceAmount.value
          : this.referenceAmount,
      referenceUnit: data.referenceUnit.present
          ? data.referenceUnit.value
          : this.referenceUnit,
      servingSizeGrams: data.servingSizeGrams.present
          ? data.servingSizeGrams.value
          : this.servingSizeGrams,
      calories: data.calories.present ? data.calories.value : this.calories,
      protein: data.protein.present ? data.protein.value : this.protein,
      carbs: data.carbs.present ? data.carbs.value : this.carbs,
      fat: data.fat.present ? data.fat.value : this.fat,
      fiber: data.fiber.present ? data.fiber.value : this.fiber,
      sugar: data.sugar.present ? data.sugar.value : this.sugar,
      sodium: data.sodium.present ? data.sodium.value : this.sodium,
      cholesterol: data.cholesterol.present
          ? data.cholesterol.value
          : this.cholesterol,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      mealType: data.mealType.present ? data.mealType.value : this.mealType,
      defaultQuantity: data.defaultQuantity.present
          ? data.defaultQuantity.value
          : this.defaultQuantity,
      defaultUnit: data.defaultUnit.present
          ? data.defaultUnit.value
          : this.defaultUnit,
      portionDescription: data.portionDescription.present
          ? data.portionDescription.value
          : this.portionDescription,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
      useCount: data.useCount.present ? data.useCount.value : this.useCount,
      lastUsedAt: data.lastUsedAt.present
          ? data.lastUsedAt.value
          : this.lastUsedAt,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FoodTemplateRow(')
          ..write('referenceAmount: $referenceAmount, ')
          ..write('referenceUnit: $referenceUnit, ')
          ..write('servingSizeGrams: $servingSizeGrams, ')
          ..write('calories: $calories, ')
          ..write('protein: $protein, ')
          ..write('carbs: $carbs, ')
          ..write('fat: $fat, ')
          ..write('fiber: $fiber, ')
          ..write('sugar: $sugar, ')
          ..write('sodium: $sodium, ')
          ..write('cholesterol: $cholesterol, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('imagePath: $imagePath, ')
          ..write('categoryId: $categoryId, ')
          ..write('mealType: $mealType, ')
          ..write('defaultQuantity: $defaultQuantity, ')
          ..write('defaultUnit: $defaultUnit, ')
          ..write('portionDescription: $portionDescription, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('useCount: $useCount, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    referenceAmount,
    referenceUnit,
    servingSizeGrams,
    calories,
    protein,
    carbs,
    fat,
    fiber,
    sugar,
    sodium,
    cholesterol,
    createdAt,
    updatedAt,
    id,
    title,
    description,
    imagePath,
    categoryId,
    mealType,
    defaultQuantity,
    defaultUnit,
    portionDescription,
    isFavorite,
    useCount,
    lastUsedAt,
    notes,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FoodTemplateRow &&
          other.referenceAmount == this.referenceAmount &&
          other.referenceUnit == this.referenceUnit &&
          other.servingSizeGrams == this.servingSizeGrams &&
          other.calories == this.calories &&
          other.protein == this.protein &&
          other.carbs == this.carbs &&
          other.fat == this.fat &&
          other.fiber == this.fiber &&
          other.sugar == this.sugar &&
          other.sodium == this.sodium &&
          other.cholesterol == this.cholesterol &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.id == this.id &&
          other.title == this.title &&
          other.description == this.description &&
          other.imagePath == this.imagePath &&
          other.categoryId == this.categoryId &&
          other.mealType == this.mealType &&
          other.defaultQuantity == this.defaultQuantity &&
          other.defaultUnit == this.defaultUnit &&
          other.portionDescription == this.portionDescription &&
          other.isFavorite == this.isFavorite &&
          other.useCount == this.useCount &&
          other.lastUsedAt == this.lastUsedAt &&
          other.notes == this.notes);
}

class FoodTemplatesCompanion extends UpdateCompanion<FoodTemplateRow> {
  final Value<double?> referenceAmount;
  final Value<NutritionUnit?> referenceUnit;
  final Value<double?> servingSizeGrams;
  final Value<double?> calories;
  final Value<double?> protein;
  final Value<double?> carbs;
  final Value<double?> fat;
  final Value<double?> fiber;
  final Value<double?> sugar;
  final Value<double?> sodium;
  final Value<double?> cholesterol;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> id;
  final Value<String> title;
  final Value<String?> description;
  final Value<String?> imagePath;
  final Value<int?> categoryId;
  final Value<MealType?> mealType;
  final Value<double?> defaultQuantity;
  final Value<NutritionUnit?> defaultUnit;
  final Value<String?> portionDescription;
  final Value<bool> isFavorite;
  final Value<int> useCount;
  final Value<int?> lastUsedAt;
  final Value<String?> notes;
  const FoodTemplatesCompanion({
    this.referenceAmount = const Value.absent(),
    this.referenceUnit = const Value.absent(),
    this.servingSizeGrams = const Value.absent(),
    this.calories = const Value.absent(),
    this.protein = const Value.absent(),
    this.carbs = const Value.absent(),
    this.fat = const Value.absent(),
    this.fiber = const Value.absent(),
    this.sugar = const Value.absent(),
    this.sodium = const Value.absent(),
    this.cholesterol = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.mealType = const Value.absent(),
    this.defaultQuantity = const Value.absent(),
    this.defaultUnit = const Value.absent(),
    this.portionDescription = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.useCount = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
    this.notes = const Value.absent(),
  });
  FoodTemplatesCompanion.insert({
    this.referenceAmount = const Value.absent(),
    this.referenceUnit = const Value.absent(),
    this.servingSizeGrams = const Value.absent(),
    this.calories = const Value.absent(),
    this.protein = const Value.absent(),
    this.carbs = const Value.absent(),
    this.fat = const Value.absent(),
    this.fiber = const Value.absent(),
    this.sugar = const Value.absent(),
    this.sodium = const Value.absent(),
    this.cholesterol = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.id = const Value.absent(),
    required String title,
    this.description = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.mealType = const Value.absent(),
    this.defaultQuantity = const Value.absent(),
    this.defaultUnit = const Value.absent(),
    this.portionDescription = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.useCount = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
    this.notes = const Value.absent(),
  }) : createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       title = Value(title);
  static Insertable<FoodTemplateRow> custom({
    Expression<double>? referenceAmount,
    Expression<String>? referenceUnit,
    Expression<double>? servingSizeGrams,
    Expression<double>? calories,
    Expression<double>? protein,
    Expression<double>? carbs,
    Expression<double>? fat,
    Expression<double>? fiber,
    Expression<double>? sugar,
    Expression<double>? sodium,
    Expression<double>? cholesterol,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? imagePath,
    Expression<int>? categoryId,
    Expression<String>? mealType,
    Expression<double>? defaultQuantity,
    Expression<String>? defaultUnit,
    Expression<String>? portionDescription,
    Expression<bool>? isFavorite,
    Expression<int>? useCount,
    Expression<int>? lastUsedAt,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (referenceAmount != null) 'reference_amount': referenceAmount,
      if (referenceUnit != null) 'reference_unit': referenceUnit,
      if (servingSizeGrams != null) 'serving_size_grams': servingSizeGrams,
      if (calories != null) 'calories': calories,
      if (protein != null) 'protein': protein,
      if (carbs != null) 'carbs': carbs,
      if (fat != null) 'fat': fat,
      if (fiber != null) 'fiber': fiber,
      if (sugar != null) 'sugar': sugar,
      if (sodium != null) 'sodium': sodium,
      if (cholesterol != null) 'cholesterol': cholesterol,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (imagePath != null) 'image_path': imagePath,
      if (categoryId != null) 'category_id': categoryId,
      if (mealType != null) 'meal_type': mealType,
      if (defaultQuantity != null) 'default_quantity': defaultQuantity,
      if (defaultUnit != null) 'default_unit': defaultUnit,
      if (portionDescription != null) 'portion_description': portionDescription,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (useCount != null) 'use_count': useCount,
      if (lastUsedAt != null) 'last_used_at': lastUsedAt,
      if (notes != null) 'notes': notes,
    });
  }

  FoodTemplatesCompanion copyWith({
    Value<double?>? referenceAmount,
    Value<NutritionUnit?>? referenceUnit,
    Value<double?>? servingSizeGrams,
    Value<double?>? calories,
    Value<double?>? protein,
    Value<double?>? carbs,
    Value<double?>? fat,
    Value<double?>? fiber,
    Value<double?>? sugar,
    Value<double?>? sodium,
    Value<double?>? cholesterol,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? id,
    Value<String>? title,
    Value<String?>? description,
    Value<String?>? imagePath,
    Value<int?>? categoryId,
    Value<MealType?>? mealType,
    Value<double?>? defaultQuantity,
    Value<NutritionUnit?>? defaultUnit,
    Value<String?>? portionDescription,
    Value<bool>? isFavorite,
    Value<int>? useCount,
    Value<int?>? lastUsedAt,
    Value<String?>? notes,
  }) {
    return FoodTemplatesCompanion(
      referenceAmount: referenceAmount ?? this.referenceAmount,
      referenceUnit: referenceUnit ?? this.referenceUnit,
      servingSizeGrams: servingSizeGrams ?? this.servingSizeGrams,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
      fiber: fiber ?? this.fiber,
      sugar: sugar ?? this.sugar,
      sodium: sodium ?? this.sodium,
      cholesterol: cholesterol ?? this.cholesterol,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      imagePath: imagePath ?? this.imagePath,
      categoryId: categoryId ?? this.categoryId,
      mealType: mealType ?? this.mealType,
      defaultQuantity: defaultQuantity ?? this.defaultQuantity,
      defaultUnit: defaultUnit ?? this.defaultUnit,
      portionDescription: portionDescription ?? this.portionDescription,
      isFavorite: isFavorite ?? this.isFavorite,
      useCount: useCount ?? this.useCount,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (referenceAmount.present) {
      map['reference_amount'] = Variable<double>(referenceAmount.value);
    }
    if (referenceUnit.present) {
      map['reference_unit'] = Variable<String>(
        $FoodTemplatesTable.$converterreferenceUnitn.toSql(referenceUnit.value),
      );
    }
    if (servingSizeGrams.present) {
      map['serving_size_grams'] = Variable<double>(servingSizeGrams.value);
    }
    if (calories.present) {
      map['calories'] = Variable<double>(calories.value);
    }
    if (protein.present) {
      map['protein'] = Variable<double>(protein.value);
    }
    if (carbs.present) {
      map['carbs'] = Variable<double>(carbs.value);
    }
    if (fat.present) {
      map['fat'] = Variable<double>(fat.value);
    }
    if (fiber.present) {
      map['fiber'] = Variable<double>(fiber.value);
    }
    if (sugar.present) {
      map['sugar'] = Variable<double>(sugar.value);
    }
    if (sodium.present) {
      map['sodium'] = Variable<double>(sodium.value);
    }
    if (cholesterol.present) {
      map['cholesterol'] = Variable<double>(cholesterol.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (mealType.present) {
      map['meal_type'] = Variable<String>(
        $FoodTemplatesTable.$convertermealTypen.toSql(mealType.value),
      );
    }
    if (defaultQuantity.present) {
      map['default_quantity'] = Variable<double>(defaultQuantity.value);
    }
    if (defaultUnit.present) {
      map['default_unit'] = Variable<String>(
        $FoodTemplatesTable.$converterdefaultUnitn.toSql(defaultUnit.value),
      );
    }
    if (portionDescription.present) {
      map['portion_description'] = Variable<String>(portionDescription.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (useCount.present) {
      map['use_count'] = Variable<int>(useCount.value);
    }
    if (lastUsedAt.present) {
      map['last_used_at'] = Variable<int>(lastUsedAt.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoodTemplatesCompanion(')
          ..write('referenceAmount: $referenceAmount, ')
          ..write('referenceUnit: $referenceUnit, ')
          ..write('servingSizeGrams: $servingSizeGrams, ')
          ..write('calories: $calories, ')
          ..write('protein: $protein, ')
          ..write('carbs: $carbs, ')
          ..write('fat: $fat, ')
          ..write('fiber: $fiber, ')
          ..write('sugar: $sugar, ')
          ..write('sodium: $sodium, ')
          ..write('cholesterol: $cholesterol, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('imagePath: $imagePath, ')
          ..write('categoryId: $categoryId, ')
          ..write('mealType: $mealType, ')
          ..write('defaultQuantity: $defaultQuantity, ')
          ..write('defaultUnit: $defaultUnit, ')
          ..write('portionDescription: $portionDescription, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('useCount: $useCount, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $FoodTemplateIngredientsTable extends FoodTemplateIngredients
    with TableInfo<$FoodTemplateIngredientsTable, FoodTemplateIngredientRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoodTemplateIngredientsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<int> templateId = GeneratedColumn<int>(
    'template_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES food_templates (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    templateId,
    name,
    quantity,
    unit,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'food_template_ingredients';
  @override
  VerificationContext validateIntegrity(
    Insertable<FoodTemplateIngredientRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    } else if (isInserting) {
      context.missing(_templateIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FoodTemplateIngredientRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FoodTemplateIngredientRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}template_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity'],
      ),
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $FoodTemplateIngredientsTable createAlias(String alias) {
    return $FoodTemplateIngredientsTable(attachedDatabase, alias);
  }
}

class FoodTemplateIngredientRow extends DataClass
    implements Insertable<FoodTemplateIngredientRow> {
  final int id;
  final int templateId;
  final String name;
  final double? quantity;
  final String? unit;
  final int sortOrder;
  const FoodTemplateIngredientRow({
    required this.id,
    required this.templateId,
    required this.name,
    this.quantity,
    this.unit,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['template_id'] = Variable<int>(templateId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || quantity != null) {
      map['quantity'] = Variable<double>(quantity);
    }
    if (!nullToAbsent || unit != null) {
      map['unit'] = Variable<String>(unit);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  FoodTemplateIngredientsCompanion toCompanion(bool nullToAbsent) {
    return FoodTemplateIngredientsCompanion(
      id: Value(id),
      templateId: Value(templateId),
      name: Value(name),
      quantity: quantity == null && nullToAbsent
          ? const Value.absent()
          : Value(quantity),
      unit: unit == null && nullToAbsent ? const Value.absent() : Value(unit),
      sortOrder: Value(sortOrder),
    );
  }

  factory FoodTemplateIngredientRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FoodTemplateIngredientRow(
      id: serializer.fromJson<int>(json['id']),
      templateId: serializer.fromJson<int>(json['templateId']),
      name: serializer.fromJson<String>(json['name']),
      quantity: serializer.fromJson<double?>(json['quantity']),
      unit: serializer.fromJson<String?>(json['unit']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'templateId': serializer.toJson<int>(templateId),
      'name': serializer.toJson<String>(name),
      'quantity': serializer.toJson<double?>(quantity),
      'unit': serializer.toJson<String?>(unit),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  FoodTemplateIngredientRow copyWith({
    int? id,
    int? templateId,
    String? name,
    Value<double?> quantity = const Value.absent(),
    Value<String?> unit = const Value.absent(),
    int? sortOrder,
  }) => FoodTemplateIngredientRow(
    id: id ?? this.id,
    templateId: templateId ?? this.templateId,
    name: name ?? this.name,
    quantity: quantity.present ? quantity.value : this.quantity,
    unit: unit.present ? unit.value : this.unit,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  FoodTemplateIngredientRow copyWithCompanion(
    FoodTemplateIngredientsCompanion data,
  ) {
    return FoodTemplateIngredientRow(
      id: data.id.present ? data.id.value : this.id,
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      name: data.name.present ? data.name.value : this.name,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      unit: data.unit.present ? data.unit.value : this.unit,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FoodTemplateIngredientRow(')
          ..write('id: $id, ')
          ..write('templateId: $templateId, ')
          ..write('name: $name, ')
          ..write('quantity: $quantity, ')
          ..write('unit: $unit, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, templateId, name, quantity, unit, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FoodTemplateIngredientRow &&
          other.id == this.id &&
          other.templateId == this.templateId &&
          other.name == this.name &&
          other.quantity == this.quantity &&
          other.unit == this.unit &&
          other.sortOrder == this.sortOrder);
}

class FoodTemplateIngredientsCompanion
    extends UpdateCompanion<FoodTemplateIngredientRow> {
  final Value<int> id;
  final Value<int> templateId;
  final Value<String> name;
  final Value<double?> quantity;
  final Value<String?> unit;
  final Value<int> sortOrder;
  const FoodTemplateIngredientsCompanion({
    this.id = const Value.absent(),
    this.templateId = const Value.absent(),
    this.name = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unit = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  FoodTemplateIngredientsCompanion.insert({
    this.id = const Value.absent(),
    required int templateId,
    required String name,
    this.quantity = const Value.absent(),
    this.unit = const Value.absent(),
    this.sortOrder = const Value.absent(),
  }) : templateId = Value(templateId),
       name = Value(name);
  static Insertable<FoodTemplateIngredientRow> custom({
    Expression<int>? id,
    Expression<int>? templateId,
    Expression<String>? name,
    Expression<double>? quantity,
    Expression<String>? unit,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (templateId != null) 'template_id': templateId,
      if (name != null) 'name': name,
      if (quantity != null) 'quantity': quantity,
      if (unit != null) 'unit': unit,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  FoodTemplateIngredientsCompanion copyWith({
    Value<int>? id,
    Value<int>? templateId,
    Value<String>? name,
    Value<double?>? quantity,
    Value<String?>? unit,
    Value<int>? sortOrder,
  }) {
    return FoodTemplateIngredientsCompanion(
      id: id ?? this.id,
      templateId: templateId ?? this.templateId,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (templateId.present) {
      map['template_id'] = Variable<int>(templateId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoodTemplateIngredientsCompanion(')
          ..write('id: $id, ')
          ..write('templateId: $templateId, ')
          ..write('name: $name, ')
          ..write('quantity: $quantity, ')
          ..write('unit: $unit, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $FoodEntriesTable extends FoodEntries
    with TableInfo<$FoodEntriesTable, FoodEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoodEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _referenceAmountMeta = const VerificationMeta(
    'referenceAmount',
  );
  @override
  late final GeneratedColumn<double> referenceAmount = GeneratedColumn<double>(
    'reference_amount',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<NutritionUnit?, String>
  referenceUnit = GeneratedColumn<String>(
    'reference_unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<NutritionUnit?>($FoodEntriesTable.$converterreferenceUnitn);
  static const VerificationMeta _servingSizeGramsMeta = const VerificationMeta(
    'servingSizeGrams',
  );
  @override
  late final GeneratedColumn<double> servingSizeGrams = GeneratedColumn<double>(
    'serving_size_grams',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _caloriesMeta = const VerificationMeta(
    'calories',
  );
  @override
  late final GeneratedColumn<double> calories = GeneratedColumn<double>(
    'calories',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _proteinMeta = const VerificationMeta(
    'protein',
  );
  @override
  late final GeneratedColumn<double> protein = GeneratedColumn<double>(
    'protein',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _carbsMeta = const VerificationMeta('carbs');
  @override
  late final GeneratedColumn<double> carbs = GeneratedColumn<double>(
    'carbs',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fatMeta = const VerificationMeta('fat');
  @override
  late final GeneratedColumn<double> fat = GeneratedColumn<double>(
    'fat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fiberMeta = const VerificationMeta('fiber');
  @override
  late final GeneratedColumn<double> fiber = GeneratedColumn<double>(
    'fiber',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sugarMeta = const VerificationMeta('sugar');
  @override
  late final GeneratedColumn<double> sugar = GeneratedColumn<double>(
    'sugar',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sodiumMeta = const VerificationMeta('sodium');
  @override
  late final GeneratedColumn<double> sodium = GeneratedColumn<double>(
    'sodium',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cholesterolMeta = const VerificationMeta(
    'cholesterol',
  );
  @override
  late final GeneratedColumn<double> cholesterol = GeneratedColumn<double>(
    'cholesterol',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _caloriesTotalMeta = const VerificationMeta(
    'caloriesTotal',
  );
  @override
  late final GeneratedColumn<double> caloriesTotal = GeneratedColumn<double>(
    'calories_total',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _proteinTotalMeta = const VerificationMeta(
    'proteinTotal',
  );
  @override
  late final GeneratedColumn<double> proteinTotal = GeneratedColumn<double>(
    'protein_total',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _carbsTotalMeta = const VerificationMeta(
    'carbsTotal',
  );
  @override
  late final GeneratedColumn<double> carbsTotal = GeneratedColumn<double>(
    'carbs_total',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fatTotalMeta = const VerificationMeta(
    'fatTotal',
  );
  @override
  late final GeneratedColumn<double> fatTotal = GeneratedColumn<double>(
    'fat_total',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fiberTotalMeta = const VerificationMeta(
    'fiberTotal',
  );
  @override
  late final GeneratedColumn<double> fiberTotal = GeneratedColumn<double>(
    'fiber_total',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sugarTotalMeta = const VerificationMeta(
    'sugarTotal',
  );
  @override
  late final GeneratedColumn<double> sugarTotal = GeneratedColumn<double>(
    'sugar_total',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sodiumTotalMeta = const VerificationMeta(
    'sodiumTotal',
  );
  @override
  late final GeneratedColumn<double> sodiumTotal = GeneratedColumn<double>(
    'sodium_total',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cholesterolTotalMeta = const VerificationMeta(
    'cholesterolTotal',
  );
  @override
  late final GeneratedColumn<double> cholesterolTotal = GeneratedColumn<double>(
    'cholesterol_total',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<int> templateId = GeneratedColumn<int>(
    'template_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES food_templates (id) ON DELETE SET NULL',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<MealType?, String> mealType =
      GeneratedColumn<String>(
        'meal_type',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<MealType?>($FoodEntriesTable.$convertermealTypen);
  static const VerificationMeta _consumedAtMeta = const VerificationMeta(
    'consumedAt',
  );
  @override
  late final GeneratedColumn<int> consumedAt = GeneratedColumn<int>(
    'consumed_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayKeyMeta = const VerificationMeta('dayKey');
  @override
  late final GeneratedColumn<int> dayKey = GeneratedColumn<int>(
    'day_key',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _consumedQuantityMeta = const VerificationMeta(
    'consumedQuantity',
  );
  @override
  late final GeneratedColumn<double> consumedQuantity = GeneratedColumn<double>(
    'consumed_quantity',
    aliasedName,
    true,
    check: () => ComparableExpr(consumedQuantity).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<NutritionUnit?, String>
  consumedUnit = GeneratedColumn<String>(
    'consumed_unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<NutritionUnit?>($FoodEntriesTable.$converterconsumedUnitn);
  static const VerificationMeta _portionDescriptionMeta =
      const VerificationMeta('portionDescription');
  @override
  late final GeneratedColumn<String> portionDescription =
      GeneratedColumn<String>(
        'portion_description',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    referenceAmount,
    referenceUnit,
    servingSizeGrams,
    calories,
    protein,
    carbs,
    fat,
    fiber,
    sugar,
    sodium,
    cholesterol,
    caloriesTotal,
    proteinTotal,
    carbsTotal,
    fatTotal,
    fiberTotal,
    sugarTotal,
    sodiumTotal,
    cholesterolTotal,
    createdAt,
    updatedAt,
    id,
    title,
    description,
    imagePath,
    categoryId,
    templateId,
    mealType,
    consumedAt,
    dayKey,
    consumedQuantity,
    consumedUnit,
    portionDescription,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'food_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<FoodEntryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('reference_amount')) {
      context.handle(
        _referenceAmountMeta,
        referenceAmount.isAcceptableOrUnknown(
          data['reference_amount']!,
          _referenceAmountMeta,
        ),
      );
    }
    if (data.containsKey('serving_size_grams')) {
      context.handle(
        _servingSizeGramsMeta,
        servingSizeGrams.isAcceptableOrUnknown(
          data['serving_size_grams']!,
          _servingSizeGramsMeta,
        ),
      );
    }
    if (data.containsKey('calories')) {
      context.handle(
        _caloriesMeta,
        calories.isAcceptableOrUnknown(data['calories']!, _caloriesMeta),
      );
    }
    if (data.containsKey('protein')) {
      context.handle(
        _proteinMeta,
        protein.isAcceptableOrUnknown(data['protein']!, _proteinMeta),
      );
    }
    if (data.containsKey('carbs')) {
      context.handle(
        _carbsMeta,
        carbs.isAcceptableOrUnknown(data['carbs']!, _carbsMeta),
      );
    }
    if (data.containsKey('fat')) {
      context.handle(
        _fatMeta,
        fat.isAcceptableOrUnknown(data['fat']!, _fatMeta),
      );
    }
    if (data.containsKey('fiber')) {
      context.handle(
        _fiberMeta,
        fiber.isAcceptableOrUnknown(data['fiber']!, _fiberMeta),
      );
    }
    if (data.containsKey('sugar')) {
      context.handle(
        _sugarMeta,
        sugar.isAcceptableOrUnknown(data['sugar']!, _sugarMeta),
      );
    }
    if (data.containsKey('sodium')) {
      context.handle(
        _sodiumMeta,
        sodium.isAcceptableOrUnknown(data['sodium']!, _sodiumMeta),
      );
    }
    if (data.containsKey('cholesterol')) {
      context.handle(
        _cholesterolMeta,
        cholesterol.isAcceptableOrUnknown(
          data['cholesterol']!,
          _cholesterolMeta,
        ),
      );
    }
    if (data.containsKey('calories_total')) {
      context.handle(
        _caloriesTotalMeta,
        caloriesTotal.isAcceptableOrUnknown(
          data['calories_total']!,
          _caloriesTotalMeta,
        ),
      );
    }
    if (data.containsKey('protein_total')) {
      context.handle(
        _proteinTotalMeta,
        proteinTotal.isAcceptableOrUnknown(
          data['protein_total']!,
          _proteinTotalMeta,
        ),
      );
    }
    if (data.containsKey('carbs_total')) {
      context.handle(
        _carbsTotalMeta,
        carbsTotal.isAcceptableOrUnknown(data['carbs_total']!, _carbsTotalMeta),
      );
    }
    if (data.containsKey('fat_total')) {
      context.handle(
        _fatTotalMeta,
        fatTotal.isAcceptableOrUnknown(data['fat_total']!, _fatTotalMeta),
      );
    }
    if (data.containsKey('fiber_total')) {
      context.handle(
        _fiberTotalMeta,
        fiberTotal.isAcceptableOrUnknown(data['fiber_total']!, _fiberTotalMeta),
      );
    }
    if (data.containsKey('sugar_total')) {
      context.handle(
        _sugarTotalMeta,
        sugarTotal.isAcceptableOrUnknown(data['sugar_total']!, _sugarTotalMeta),
      );
    }
    if (data.containsKey('sodium_total')) {
      context.handle(
        _sodiumTotalMeta,
        sodiumTotal.isAcceptableOrUnknown(
          data['sodium_total']!,
          _sodiumTotalMeta,
        ),
      );
    }
    if (data.containsKey('cholesterol_total')) {
      context.handle(
        _cholesterolTotalMeta,
        cholesterolTotal.isAcceptableOrUnknown(
          data['cholesterol_total']!,
          _cholesterolTotalMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    }
    if (data.containsKey('consumed_at')) {
      context.handle(
        _consumedAtMeta,
        consumedAt.isAcceptableOrUnknown(data['consumed_at']!, _consumedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_consumedAtMeta);
    }
    if (data.containsKey('day_key')) {
      context.handle(
        _dayKeyMeta,
        dayKey.isAcceptableOrUnknown(data['day_key']!, _dayKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dayKeyMeta);
    }
    if (data.containsKey('consumed_quantity')) {
      context.handle(
        _consumedQuantityMeta,
        consumedQuantity.isAcceptableOrUnknown(
          data['consumed_quantity']!,
          _consumedQuantityMeta,
        ),
      );
    }
    if (data.containsKey('portion_description')) {
      context.handle(
        _portionDescriptionMeta,
        portionDescription.isAcceptableOrUnknown(
          data['portion_description']!,
          _portionDescriptionMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FoodEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FoodEntryRow(
      referenceAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}reference_amount'],
      ),
      referenceUnit: $FoodEntriesTable.$converterreferenceUnitn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}reference_unit'],
        ),
      ),
      servingSizeGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}serving_size_grams'],
      ),
      calories: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}calories'],
      ),
      protein: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}protein'],
      ),
      carbs: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}carbs'],
      ),
      fat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fat'],
      ),
      fiber: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fiber'],
      ),
      sugar: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sugar'],
      ),
      sodium: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sodium'],
      ),
      cholesterol: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cholesterol'],
      ),
      caloriesTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}calories_total'],
      ),
      proteinTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}protein_total'],
      ),
      carbsTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}carbs_total'],
      ),
      fatTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fat_total'],
      ),
      fiberTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fiber_total'],
      ),
      sugarTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sugar_total'],
      ),
      sodiumTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sodium_total'],
      ),
      cholesterolTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cholesterol_total'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      ),
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      ),
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}template_id'],
      ),
      mealType: $FoodEntriesTable.$convertermealTypen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}meal_type'],
        ),
      ),
      consumedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}consumed_at'],
      )!,
      dayKey: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_key'],
      )!,
      consumedQuantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}consumed_quantity'],
      ),
      consumedUnit: $FoodEntriesTable.$converterconsumedUnitn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}consumed_unit'],
        ),
      ),
      portionDescription: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}portion_description'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $FoodEntriesTable createAlias(String alias) {
    return $FoodEntriesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<NutritionUnit, String, String>
  $converterreferenceUnit = const EnumNameConverter<NutritionUnit>(
    NutritionUnit.values,
  );
  static JsonTypeConverter2<NutritionUnit?, String?, String?>
  $converterreferenceUnitn = JsonTypeConverter2.asNullable(
    $converterreferenceUnit,
  );
  static JsonTypeConverter2<MealType, String, String> $convertermealType =
      const EnumNameConverter<MealType>(MealType.values);
  static JsonTypeConverter2<MealType?, String?, String?> $convertermealTypen =
      JsonTypeConverter2.asNullable($convertermealType);
  static JsonTypeConverter2<NutritionUnit, String, String>
  $converterconsumedUnit = const EnumNameConverter<NutritionUnit>(
    NutritionUnit.values,
  );
  static JsonTypeConverter2<NutritionUnit?, String?, String?>
  $converterconsumedUnitn = JsonTypeConverter2.asNullable(
    $converterconsumedUnit,
  );
}

class FoodEntryRow extends DataClass implements Insertable<FoodEntryRow> {
  final double? referenceAmount;
  final NutritionUnit? referenceUnit;
  final double? servingSizeGrams;
  final double? calories;
  final double? protein;
  final double? carbs;
  final double? fat;
  final double? fiber;
  final double? sugar;
  final double? sodium;
  final double? cholesterol;
  final double? caloriesTotal;
  final double? proteinTotal;
  final double? carbsTotal;
  final double? fatTotal;
  final double? fiberTotal;
  final double? sugarTotal;
  final double? sodiumTotal;
  final double? cholesterolTotal;
  final int createdAt;
  final int updatedAt;
  final int id;
  final String title;
  final String? description;
  final String? imagePath;
  final int? categoryId;
  final int? templateId;
  final MealType? mealType;
  final int consumedAt;
  final int dayKey;
  final double? consumedQuantity;
  final NutritionUnit? consumedUnit;
  final String? portionDescription;
  final String? notes;
  const FoodEntryRow({
    this.referenceAmount,
    this.referenceUnit,
    this.servingSizeGrams,
    this.calories,
    this.protein,
    this.carbs,
    this.fat,
    this.fiber,
    this.sugar,
    this.sodium,
    this.cholesterol,
    this.caloriesTotal,
    this.proteinTotal,
    this.carbsTotal,
    this.fatTotal,
    this.fiberTotal,
    this.sugarTotal,
    this.sodiumTotal,
    this.cholesterolTotal,
    required this.createdAt,
    required this.updatedAt,
    required this.id,
    required this.title,
    this.description,
    this.imagePath,
    this.categoryId,
    this.templateId,
    this.mealType,
    required this.consumedAt,
    required this.dayKey,
    this.consumedQuantity,
    this.consumedUnit,
    this.portionDescription,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || referenceAmount != null) {
      map['reference_amount'] = Variable<double>(referenceAmount);
    }
    if (!nullToAbsent || referenceUnit != null) {
      map['reference_unit'] = Variable<String>(
        $FoodEntriesTable.$converterreferenceUnitn.toSql(referenceUnit),
      );
    }
    if (!nullToAbsent || servingSizeGrams != null) {
      map['serving_size_grams'] = Variable<double>(servingSizeGrams);
    }
    if (!nullToAbsent || calories != null) {
      map['calories'] = Variable<double>(calories);
    }
    if (!nullToAbsent || protein != null) {
      map['protein'] = Variable<double>(protein);
    }
    if (!nullToAbsent || carbs != null) {
      map['carbs'] = Variable<double>(carbs);
    }
    if (!nullToAbsent || fat != null) {
      map['fat'] = Variable<double>(fat);
    }
    if (!nullToAbsent || fiber != null) {
      map['fiber'] = Variable<double>(fiber);
    }
    if (!nullToAbsent || sugar != null) {
      map['sugar'] = Variable<double>(sugar);
    }
    if (!nullToAbsent || sodium != null) {
      map['sodium'] = Variable<double>(sodium);
    }
    if (!nullToAbsent || cholesterol != null) {
      map['cholesterol'] = Variable<double>(cholesterol);
    }
    if (!nullToAbsent || caloriesTotal != null) {
      map['calories_total'] = Variable<double>(caloriesTotal);
    }
    if (!nullToAbsent || proteinTotal != null) {
      map['protein_total'] = Variable<double>(proteinTotal);
    }
    if (!nullToAbsent || carbsTotal != null) {
      map['carbs_total'] = Variable<double>(carbsTotal);
    }
    if (!nullToAbsent || fatTotal != null) {
      map['fat_total'] = Variable<double>(fatTotal);
    }
    if (!nullToAbsent || fiberTotal != null) {
      map['fiber_total'] = Variable<double>(fiberTotal);
    }
    if (!nullToAbsent || sugarTotal != null) {
      map['sugar_total'] = Variable<double>(sugarTotal);
    }
    if (!nullToAbsent || sodiumTotal != null) {
      map['sodium_total'] = Variable<double>(sodiumTotal);
    }
    if (!nullToAbsent || cholesterolTotal != null) {
      map['cholesterol_total'] = Variable<double>(cholesterolTotal);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || imagePath != null) {
      map['image_path'] = Variable<String>(imagePath);
    }
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<int>(categoryId);
    }
    if (!nullToAbsent || templateId != null) {
      map['template_id'] = Variable<int>(templateId);
    }
    if (!nullToAbsent || mealType != null) {
      map['meal_type'] = Variable<String>(
        $FoodEntriesTable.$convertermealTypen.toSql(mealType),
      );
    }
    map['consumed_at'] = Variable<int>(consumedAt);
    map['day_key'] = Variable<int>(dayKey);
    if (!nullToAbsent || consumedQuantity != null) {
      map['consumed_quantity'] = Variable<double>(consumedQuantity);
    }
    if (!nullToAbsent || consumedUnit != null) {
      map['consumed_unit'] = Variable<String>(
        $FoodEntriesTable.$converterconsumedUnitn.toSql(consumedUnit),
      );
    }
    if (!nullToAbsent || portionDescription != null) {
      map['portion_description'] = Variable<String>(portionDescription);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  FoodEntriesCompanion toCompanion(bool nullToAbsent) {
    return FoodEntriesCompanion(
      referenceAmount: referenceAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceAmount),
      referenceUnit: referenceUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceUnit),
      servingSizeGrams: servingSizeGrams == null && nullToAbsent
          ? const Value.absent()
          : Value(servingSizeGrams),
      calories: calories == null && nullToAbsent
          ? const Value.absent()
          : Value(calories),
      protein: protein == null && nullToAbsent
          ? const Value.absent()
          : Value(protein),
      carbs: carbs == null && nullToAbsent
          ? const Value.absent()
          : Value(carbs),
      fat: fat == null && nullToAbsent ? const Value.absent() : Value(fat),
      fiber: fiber == null && nullToAbsent
          ? const Value.absent()
          : Value(fiber),
      sugar: sugar == null && nullToAbsent
          ? const Value.absent()
          : Value(sugar),
      sodium: sodium == null && nullToAbsent
          ? const Value.absent()
          : Value(sodium),
      cholesterol: cholesterol == null && nullToAbsent
          ? const Value.absent()
          : Value(cholesterol),
      caloriesTotal: caloriesTotal == null && nullToAbsent
          ? const Value.absent()
          : Value(caloriesTotal),
      proteinTotal: proteinTotal == null && nullToAbsent
          ? const Value.absent()
          : Value(proteinTotal),
      carbsTotal: carbsTotal == null && nullToAbsent
          ? const Value.absent()
          : Value(carbsTotal),
      fatTotal: fatTotal == null && nullToAbsent
          ? const Value.absent()
          : Value(fatTotal),
      fiberTotal: fiberTotal == null && nullToAbsent
          ? const Value.absent()
          : Value(fiberTotal),
      sugarTotal: sugarTotal == null && nullToAbsent
          ? const Value.absent()
          : Value(sugarTotal),
      sodiumTotal: sodiumTotal == null && nullToAbsent
          ? const Value.absent()
          : Value(sodiumTotal),
      cholesterolTotal: cholesterolTotal == null && nullToAbsent
          ? const Value.absent()
          : Value(cholesterolTotal),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      id: Value(id),
      title: Value(title),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      imagePath: imagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(imagePath),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      templateId: templateId == null && nullToAbsent
          ? const Value.absent()
          : Value(templateId),
      mealType: mealType == null && nullToAbsent
          ? const Value.absent()
          : Value(mealType),
      consumedAt: Value(consumedAt),
      dayKey: Value(dayKey),
      consumedQuantity: consumedQuantity == null && nullToAbsent
          ? const Value.absent()
          : Value(consumedQuantity),
      consumedUnit: consumedUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(consumedUnit),
      portionDescription: portionDescription == null && nullToAbsent
          ? const Value.absent()
          : Value(portionDescription),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory FoodEntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FoodEntryRow(
      referenceAmount: serializer.fromJson<double?>(json['referenceAmount']),
      referenceUnit: $FoodEntriesTable.$converterreferenceUnitn.fromJson(
        serializer.fromJson<String?>(json['referenceUnit']),
      ),
      servingSizeGrams: serializer.fromJson<double?>(json['servingSizeGrams']),
      calories: serializer.fromJson<double?>(json['calories']),
      protein: serializer.fromJson<double?>(json['protein']),
      carbs: serializer.fromJson<double?>(json['carbs']),
      fat: serializer.fromJson<double?>(json['fat']),
      fiber: serializer.fromJson<double?>(json['fiber']),
      sugar: serializer.fromJson<double?>(json['sugar']),
      sodium: serializer.fromJson<double?>(json['sodium']),
      cholesterol: serializer.fromJson<double?>(json['cholesterol']),
      caloriesTotal: serializer.fromJson<double?>(json['caloriesTotal']),
      proteinTotal: serializer.fromJson<double?>(json['proteinTotal']),
      carbsTotal: serializer.fromJson<double?>(json['carbsTotal']),
      fatTotal: serializer.fromJson<double?>(json['fatTotal']),
      fiberTotal: serializer.fromJson<double?>(json['fiberTotal']),
      sugarTotal: serializer.fromJson<double?>(json['sugarTotal']),
      sodiumTotal: serializer.fromJson<double?>(json['sodiumTotal']),
      cholesterolTotal: serializer.fromJson<double?>(json['cholesterolTotal']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String?>(json['description']),
      imagePath: serializer.fromJson<String?>(json['imagePath']),
      categoryId: serializer.fromJson<int?>(json['categoryId']),
      templateId: serializer.fromJson<int?>(json['templateId']),
      mealType: $FoodEntriesTable.$convertermealTypen.fromJson(
        serializer.fromJson<String?>(json['mealType']),
      ),
      consumedAt: serializer.fromJson<int>(json['consumedAt']),
      dayKey: serializer.fromJson<int>(json['dayKey']),
      consumedQuantity: serializer.fromJson<double?>(json['consumedQuantity']),
      consumedUnit: $FoodEntriesTable.$converterconsumedUnitn.fromJson(
        serializer.fromJson<String?>(json['consumedUnit']),
      ),
      portionDescription: serializer.fromJson<String?>(
        json['portionDescription'],
      ),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'referenceAmount': serializer.toJson<double?>(referenceAmount),
      'referenceUnit': serializer.toJson<String?>(
        $FoodEntriesTable.$converterreferenceUnitn.toJson(referenceUnit),
      ),
      'servingSizeGrams': serializer.toJson<double?>(servingSizeGrams),
      'calories': serializer.toJson<double?>(calories),
      'protein': serializer.toJson<double?>(protein),
      'carbs': serializer.toJson<double?>(carbs),
      'fat': serializer.toJson<double?>(fat),
      'fiber': serializer.toJson<double?>(fiber),
      'sugar': serializer.toJson<double?>(sugar),
      'sodium': serializer.toJson<double?>(sodium),
      'cholesterol': serializer.toJson<double?>(cholesterol),
      'caloriesTotal': serializer.toJson<double?>(caloriesTotal),
      'proteinTotal': serializer.toJson<double?>(proteinTotal),
      'carbsTotal': serializer.toJson<double?>(carbsTotal),
      'fatTotal': serializer.toJson<double?>(fatTotal),
      'fiberTotal': serializer.toJson<double?>(fiberTotal),
      'sugarTotal': serializer.toJson<double?>(sugarTotal),
      'sodiumTotal': serializer.toJson<double?>(sodiumTotal),
      'cholesterolTotal': serializer.toJson<double?>(cholesterolTotal),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String?>(description),
      'imagePath': serializer.toJson<String?>(imagePath),
      'categoryId': serializer.toJson<int?>(categoryId),
      'templateId': serializer.toJson<int?>(templateId),
      'mealType': serializer.toJson<String?>(
        $FoodEntriesTable.$convertermealTypen.toJson(mealType),
      ),
      'consumedAt': serializer.toJson<int>(consumedAt),
      'dayKey': serializer.toJson<int>(dayKey),
      'consumedQuantity': serializer.toJson<double?>(consumedQuantity),
      'consumedUnit': serializer.toJson<String?>(
        $FoodEntriesTable.$converterconsumedUnitn.toJson(consumedUnit),
      ),
      'portionDescription': serializer.toJson<String?>(portionDescription),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  FoodEntryRow copyWith({
    Value<double?> referenceAmount = const Value.absent(),
    Value<NutritionUnit?> referenceUnit = const Value.absent(),
    Value<double?> servingSizeGrams = const Value.absent(),
    Value<double?> calories = const Value.absent(),
    Value<double?> protein = const Value.absent(),
    Value<double?> carbs = const Value.absent(),
    Value<double?> fat = const Value.absent(),
    Value<double?> fiber = const Value.absent(),
    Value<double?> sugar = const Value.absent(),
    Value<double?> sodium = const Value.absent(),
    Value<double?> cholesterol = const Value.absent(),
    Value<double?> caloriesTotal = const Value.absent(),
    Value<double?> proteinTotal = const Value.absent(),
    Value<double?> carbsTotal = const Value.absent(),
    Value<double?> fatTotal = const Value.absent(),
    Value<double?> fiberTotal = const Value.absent(),
    Value<double?> sugarTotal = const Value.absent(),
    Value<double?> sodiumTotal = const Value.absent(),
    Value<double?> cholesterolTotal = const Value.absent(),
    int? createdAt,
    int? updatedAt,
    int? id,
    String? title,
    Value<String?> description = const Value.absent(),
    Value<String?> imagePath = const Value.absent(),
    Value<int?> categoryId = const Value.absent(),
    Value<int?> templateId = const Value.absent(),
    Value<MealType?> mealType = const Value.absent(),
    int? consumedAt,
    int? dayKey,
    Value<double?> consumedQuantity = const Value.absent(),
    Value<NutritionUnit?> consumedUnit = const Value.absent(),
    Value<String?> portionDescription = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => FoodEntryRow(
    referenceAmount: referenceAmount.present
        ? referenceAmount.value
        : this.referenceAmount,
    referenceUnit: referenceUnit.present
        ? referenceUnit.value
        : this.referenceUnit,
    servingSizeGrams: servingSizeGrams.present
        ? servingSizeGrams.value
        : this.servingSizeGrams,
    calories: calories.present ? calories.value : this.calories,
    protein: protein.present ? protein.value : this.protein,
    carbs: carbs.present ? carbs.value : this.carbs,
    fat: fat.present ? fat.value : this.fat,
    fiber: fiber.present ? fiber.value : this.fiber,
    sugar: sugar.present ? sugar.value : this.sugar,
    sodium: sodium.present ? sodium.value : this.sodium,
    cholesterol: cholesterol.present ? cholesterol.value : this.cholesterol,
    caloriesTotal: caloriesTotal.present
        ? caloriesTotal.value
        : this.caloriesTotal,
    proteinTotal: proteinTotal.present ? proteinTotal.value : this.proteinTotal,
    carbsTotal: carbsTotal.present ? carbsTotal.value : this.carbsTotal,
    fatTotal: fatTotal.present ? fatTotal.value : this.fatTotal,
    fiberTotal: fiberTotal.present ? fiberTotal.value : this.fiberTotal,
    sugarTotal: sugarTotal.present ? sugarTotal.value : this.sugarTotal,
    sodiumTotal: sodiumTotal.present ? sodiumTotal.value : this.sodiumTotal,
    cholesterolTotal: cholesterolTotal.present
        ? cholesterolTotal.value
        : this.cholesterolTotal,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    id: id ?? this.id,
    title: title ?? this.title,
    description: description.present ? description.value : this.description,
    imagePath: imagePath.present ? imagePath.value : this.imagePath,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    templateId: templateId.present ? templateId.value : this.templateId,
    mealType: mealType.present ? mealType.value : this.mealType,
    consumedAt: consumedAt ?? this.consumedAt,
    dayKey: dayKey ?? this.dayKey,
    consumedQuantity: consumedQuantity.present
        ? consumedQuantity.value
        : this.consumedQuantity,
    consumedUnit: consumedUnit.present ? consumedUnit.value : this.consumedUnit,
    portionDescription: portionDescription.present
        ? portionDescription.value
        : this.portionDescription,
    notes: notes.present ? notes.value : this.notes,
  );
  FoodEntryRow copyWithCompanion(FoodEntriesCompanion data) {
    return FoodEntryRow(
      referenceAmount: data.referenceAmount.present
          ? data.referenceAmount.value
          : this.referenceAmount,
      referenceUnit: data.referenceUnit.present
          ? data.referenceUnit.value
          : this.referenceUnit,
      servingSizeGrams: data.servingSizeGrams.present
          ? data.servingSizeGrams.value
          : this.servingSizeGrams,
      calories: data.calories.present ? data.calories.value : this.calories,
      protein: data.protein.present ? data.protein.value : this.protein,
      carbs: data.carbs.present ? data.carbs.value : this.carbs,
      fat: data.fat.present ? data.fat.value : this.fat,
      fiber: data.fiber.present ? data.fiber.value : this.fiber,
      sugar: data.sugar.present ? data.sugar.value : this.sugar,
      sodium: data.sodium.present ? data.sodium.value : this.sodium,
      cholesterol: data.cholesterol.present
          ? data.cholesterol.value
          : this.cholesterol,
      caloriesTotal: data.caloriesTotal.present
          ? data.caloriesTotal.value
          : this.caloriesTotal,
      proteinTotal: data.proteinTotal.present
          ? data.proteinTotal.value
          : this.proteinTotal,
      carbsTotal: data.carbsTotal.present
          ? data.carbsTotal.value
          : this.carbsTotal,
      fatTotal: data.fatTotal.present ? data.fatTotal.value : this.fatTotal,
      fiberTotal: data.fiberTotal.present
          ? data.fiberTotal.value
          : this.fiberTotal,
      sugarTotal: data.sugarTotal.present
          ? data.sugarTotal.value
          : this.sugarTotal,
      sodiumTotal: data.sodiumTotal.present
          ? data.sodiumTotal.value
          : this.sodiumTotal,
      cholesterolTotal: data.cholesterolTotal.present
          ? data.cholesterolTotal.value
          : this.cholesterolTotal,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      mealType: data.mealType.present ? data.mealType.value : this.mealType,
      consumedAt: data.consumedAt.present
          ? data.consumedAt.value
          : this.consumedAt,
      dayKey: data.dayKey.present ? data.dayKey.value : this.dayKey,
      consumedQuantity: data.consumedQuantity.present
          ? data.consumedQuantity.value
          : this.consumedQuantity,
      consumedUnit: data.consumedUnit.present
          ? data.consumedUnit.value
          : this.consumedUnit,
      portionDescription: data.portionDescription.present
          ? data.portionDescription.value
          : this.portionDescription,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FoodEntryRow(')
          ..write('referenceAmount: $referenceAmount, ')
          ..write('referenceUnit: $referenceUnit, ')
          ..write('servingSizeGrams: $servingSizeGrams, ')
          ..write('calories: $calories, ')
          ..write('protein: $protein, ')
          ..write('carbs: $carbs, ')
          ..write('fat: $fat, ')
          ..write('fiber: $fiber, ')
          ..write('sugar: $sugar, ')
          ..write('sodium: $sodium, ')
          ..write('cholesterol: $cholesterol, ')
          ..write('caloriesTotal: $caloriesTotal, ')
          ..write('proteinTotal: $proteinTotal, ')
          ..write('carbsTotal: $carbsTotal, ')
          ..write('fatTotal: $fatTotal, ')
          ..write('fiberTotal: $fiberTotal, ')
          ..write('sugarTotal: $sugarTotal, ')
          ..write('sodiumTotal: $sodiumTotal, ')
          ..write('cholesterolTotal: $cholesterolTotal, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('imagePath: $imagePath, ')
          ..write('categoryId: $categoryId, ')
          ..write('templateId: $templateId, ')
          ..write('mealType: $mealType, ')
          ..write('consumedAt: $consumedAt, ')
          ..write('dayKey: $dayKey, ')
          ..write('consumedQuantity: $consumedQuantity, ')
          ..write('consumedUnit: $consumedUnit, ')
          ..write('portionDescription: $portionDescription, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    referenceAmount,
    referenceUnit,
    servingSizeGrams,
    calories,
    protein,
    carbs,
    fat,
    fiber,
    sugar,
    sodium,
    cholesterol,
    caloriesTotal,
    proteinTotal,
    carbsTotal,
    fatTotal,
    fiberTotal,
    sugarTotal,
    sodiumTotal,
    cholesterolTotal,
    createdAt,
    updatedAt,
    id,
    title,
    description,
    imagePath,
    categoryId,
    templateId,
    mealType,
    consumedAt,
    dayKey,
    consumedQuantity,
    consumedUnit,
    portionDescription,
    notes,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FoodEntryRow &&
          other.referenceAmount == this.referenceAmount &&
          other.referenceUnit == this.referenceUnit &&
          other.servingSizeGrams == this.servingSizeGrams &&
          other.calories == this.calories &&
          other.protein == this.protein &&
          other.carbs == this.carbs &&
          other.fat == this.fat &&
          other.fiber == this.fiber &&
          other.sugar == this.sugar &&
          other.sodium == this.sodium &&
          other.cholesterol == this.cholesterol &&
          other.caloriesTotal == this.caloriesTotal &&
          other.proteinTotal == this.proteinTotal &&
          other.carbsTotal == this.carbsTotal &&
          other.fatTotal == this.fatTotal &&
          other.fiberTotal == this.fiberTotal &&
          other.sugarTotal == this.sugarTotal &&
          other.sodiumTotal == this.sodiumTotal &&
          other.cholesterolTotal == this.cholesterolTotal &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.id == this.id &&
          other.title == this.title &&
          other.description == this.description &&
          other.imagePath == this.imagePath &&
          other.categoryId == this.categoryId &&
          other.templateId == this.templateId &&
          other.mealType == this.mealType &&
          other.consumedAt == this.consumedAt &&
          other.dayKey == this.dayKey &&
          other.consumedQuantity == this.consumedQuantity &&
          other.consumedUnit == this.consumedUnit &&
          other.portionDescription == this.portionDescription &&
          other.notes == this.notes);
}

class FoodEntriesCompanion extends UpdateCompanion<FoodEntryRow> {
  final Value<double?> referenceAmount;
  final Value<NutritionUnit?> referenceUnit;
  final Value<double?> servingSizeGrams;
  final Value<double?> calories;
  final Value<double?> protein;
  final Value<double?> carbs;
  final Value<double?> fat;
  final Value<double?> fiber;
  final Value<double?> sugar;
  final Value<double?> sodium;
  final Value<double?> cholesterol;
  final Value<double?> caloriesTotal;
  final Value<double?> proteinTotal;
  final Value<double?> carbsTotal;
  final Value<double?> fatTotal;
  final Value<double?> fiberTotal;
  final Value<double?> sugarTotal;
  final Value<double?> sodiumTotal;
  final Value<double?> cholesterolTotal;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> id;
  final Value<String> title;
  final Value<String?> description;
  final Value<String?> imagePath;
  final Value<int?> categoryId;
  final Value<int?> templateId;
  final Value<MealType?> mealType;
  final Value<int> consumedAt;
  final Value<int> dayKey;
  final Value<double?> consumedQuantity;
  final Value<NutritionUnit?> consumedUnit;
  final Value<String?> portionDescription;
  final Value<String?> notes;
  const FoodEntriesCompanion({
    this.referenceAmount = const Value.absent(),
    this.referenceUnit = const Value.absent(),
    this.servingSizeGrams = const Value.absent(),
    this.calories = const Value.absent(),
    this.protein = const Value.absent(),
    this.carbs = const Value.absent(),
    this.fat = const Value.absent(),
    this.fiber = const Value.absent(),
    this.sugar = const Value.absent(),
    this.sodium = const Value.absent(),
    this.cholesterol = const Value.absent(),
    this.caloriesTotal = const Value.absent(),
    this.proteinTotal = const Value.absent(),
    this.carbsTotal = const Value.absent(),
    this.fatTotal = const Value.absent(),
    this.fiberTotal = const Value.absent(),
    this.sugarTotal = const Value.absent(),
    this.sodiumTotal = const Value.absent(),
    this.cholesterolTotal = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.templateId = const Value.absent(),
    this.mealType = const Value.absent(),
    this.consumedAt = const Value.absent(),
    this.dayKey = const Value.absent(),
    this.consumedQuantity = const Value.absent(),
    this.consumedUnit = const Value.absent(),
    this.portionDescription = const Value.absent(),
    this.notes = const Value.absent(),
  });
  FoodEntriesCompanion.insert({
    this.referenceAmount = const Value.absent(),
    this.referenceUnit = const Value.absent(),
    this.servingSizeGrams = const Value.absent(),
    this.calories = const Value.absent(),
    this.protein = const Value.absent(),
    this.carbs = const Value.absent(),
    this.fat = const Value.absent(),
    this.fiber = const Value.absent(),
    this.sugar = const Value.absent(),
    this.sodium = const Value.absent(),
    this.cholesterol = const Value.absent(),
    this.caloriesTotal = const Value.absent(),
    this.proteinTotal = const Value.absent(),
    this.carbsTotal = const Value.absent(),
    this.fatTotal = const Value.absent(),
    this.fiberTotal = const Value.absent(),
    this.sugarTotal = const Value.absent(),
    this.sodiumTotal = const Value.absent(),
    this.cholesterolTotal = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.id = const Value.absent(),
    required String title,
    this.description = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.templateId = const Value.absent(),
    this.mealType = const Value.absent(),
    required int consumedAt,
    required int dayKey,
    this.consumedQuantity = const Value.absent(),
    this.consumedUnit = const Value.absent(),
    this.portionDescription = const Value.absent(),
    this.notes = const Value.absent(),
  }) : createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       title = Value(title),
       consumedAt = Value(consumedAt),
       dayKey = Value(dayKey);
  static Insertable<FoodEntryRow> custom({
    Expression<double>? referenceAmount,
    Expression<String>? referenceUnit,
    Expression<double>? servingSizeGrams,
    Expression<double>? calories,
    Expression<double>? protein,
    Expression<double>? carbs,
    Expression<double>? fat,
    Expression<double>? fiber,
    Expression<double>? sugar,
    Expression<double>? sodium,
    Expression<double>? cholesterol,
    Expression<double>? caloriesTotal,
    Expression<double>? proteinTotal,
    Expression<double>? carbsTotal,
    Expression<double>? fatTotal,
    Expression<double>? fiberTotal,
    Expression<double>? sugarTotal,
    Expression<double>? sodiumTotal,
    Expression<double>? cholesterolTotal,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? imagePath,
    Expression<int>? categoryId,
    Expression<int>? templateId,
    Expression<String>? mealType,
    Expression<int>? consumedAt,
    Expression<int>? dayKey,
    Expression<double>? consumedQuantity,
    Expression<String>? consumedUnit,
    Expression<String>? portionDescription,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (referenceAmount != null) 'reference_amount': referenceAmount,
      if (referenceUnit != null) 'reference_unit': referenceUnit,
      if (servingSizeGrams != null) 'serving_size_grams': servingSizeGrams,
      if (calories != null) 'calories': calories,
      if (protein != null) 'protein': protein,
      if (carbs != null) 'carbs': carbs,
      if (fat != null) 'fat': fat,
      if (fiber != null) 'fiber': fiber,
      if (sugar != null) 'sugar': sugar,
      if (sodium != null) 'sodium': sodium,
      if (cholesterol != null) 'cholesterol': cholesterol,
      if (caloriesTotal != null) 'calories_total': caloriesTotal,
      if (proteinTotal != null) 'protein_total': proteinTotal,
      if (carbsTotal != null) 'carbs_total': carbsTotal,
      if (fatTotal != null) 'fat_total': fatTotal,
      if (fiberTotal != null) 'fiber_total': fiberTotal,
      if (sugarTotal != null) 'sugar_total': sugarTotal,
      if (sodiumTotal != null) 'sodium_total': sodiumTotal,
      if (cholesterolTotal != null) 'cholesterol_total': cholesterolTotal,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (imagePath != null) 'image_path': imagePath,
      if (categoryId != null) 'category_id': categoryId,
      if (templateId != null) 'template_id': templateId,
      if (mealType != null) 'meal_type': mealType,
      if (consumedAt != null) 'consumed_at': consumedAt,
      if (dayKey != null) 'day_key': dayKey,
      if (consumedQuantity != null) 'consumed_quantity': consumedQuantity,
      if (consumedUnit != null) 'consumed_unit': consumedUnit,
      if (portionDescription != null) 'portion_description': portionDescription,
      if (notes != null) 'notes': notes,
    });
  }

  FoodEntriesCompanion copyWith({
    Value<double?>? referenceAmount,
    Value<NutritionUnit?>? referenceUnit,
    Value<double?>? servingSizeGrams,
    Value<double?>? calories,
    Value<double?>? protein,
    Value<double?>? carbs,
    Value<double?>? fat,
    Value<double?>? fiber,
    Value<double?>? sugar,
    Value<double?>? sodium,
    Value<double?>? cholesterol,
    Value<double?>? caloriesTotal,
    Value<double?>? proteinTotal,
    Value<double?>? carbsTotal,
    Value<double?>? fatTotal,
    Value<double?>? fiberTotal,
    Value<double?>? sugarTotal,
    Value<double?>? sodiumTotal,
    Value<double?>? cholesterolTotal,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? id,
    Value<String>? title,
    Value<String?>? description,
    Value<String?>? imagePath,
    Value<int?>? categoryId,
    Value<int?>? templateId,
    Value<MealType?>? mealType,
    Value<int>? consumedAt,
    Value<int>? dayKey,
    Value<double?>? consumedQuantity,
    Value<NutritionUnit?>? consumedUnit,
    Value<String?>? portionDescription,
    Value<String?>? notes,
  }) {
    return FoodEntriesCompanion(
      referenceAmount: referenceAmount ?? this.referenceAmount,
      referenceUnit: referenceUnit ?? this.referenceUnit,
      servingSizeGrams: servingSizeGrams ?? this.servingSizeGrams,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
      fiber: fiber ?? this.fiber,
      sugar: sugar ?? this.sugar,
      sodium: sodium ?? this.sodium,
      cholesterol: cholesterol ?? this.cholesterol,
      caloriesTotal: caloriesTotal ?? this.caloriesTotal,
      proteinTotal: proteinTotal ?? this.proteinTotal,
      carbsTotal: carbsTotal ?? this.carbsTotal,
      fatTotal: fatTotal ?? this.fatTotal,
      fiberTotal: fiberTotal ?? this.fiberTotal,
      sugarTotal: sugarTotal ?? this.sugarTotal,
      sodiumTotal: sodiumTotal ?? this.sodiumTotal,
      cholesterolTotal: cholesterolTotal ?? this.cholesterolTotal,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      imagePath: imagePath ?? this.imagePath,
      categoryId: categoryId ?? this.categoryId,
      templateId: templateId ?? this.templateId,
      mealType: mealType ?? this.mealType,
      consumedAt: consumedAt ?? this.consumedAt,
      dayKey: dayKey ?? this.dayKey,
      consumedQuantity: consumedQuantity ?? this.consumedQuantity,
      consumedUnit: consumedUnit ?? this.consumedUnit,
      portionDescription: portionDescription ?? this.portionDescription,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (referenceAmount.present) {
      map['reference_amount'] = Variable<double>(referenceAmount.value);
    }
    if (referenceUnit.present) {
      map['reference_unit'] = Variable<String>(
        $FoodEntriesTable.$converterreferenceUnitn.toSql(referenceUnit.value),
      );
    }
    if (servingSizeGrams.present) {
      map['serving_size_grams'] = Variable<double>(servingSizeGrams.value);
    }
    if (calories.present) {
      map['calories'] = Variable<double>(calories.value);
    }
    if (protein.present) {
      map['protein'] = Variable<double>(protein.value);
    }
    if (carbs.present) {
      map['carbs'] = Variable<double>(carbs.value);
    }
    if (fat.present) {
      map['fat'] = Variable<double>(fat.value);
    }
    if (fiber.present) {
      map['fiber'] = Variable<double>(fiber.value);
    }
    if (sugar.present) {
      map['sugar'] = Variable<double>(sugar.value);
    }
    if (sodium.present) {
      map['sodium'] = Variable<double>(sodium.value);
    }
    if (cholesterol.present) {
      map['cholesterol'] = Variable<double>(cholesterol.value);
    }
    if (caloriesTotal.present) {
      map['calories_total'] = Variable<double>(caloriesTotal.value);
    }
    if (proteinTotal.present) {
      map['protein_total'] = Variable<double>(proteinTotal.value);
    }
    if (carbsTotal.present) {
      map['carbs_total'] = Variable<double>(carbsTotal.value);
    }
    if (fatTotal.present) {
      map['fat_total'] = Variable<double>(fatTotal.value);
    }
    if (fiberTotal.present) {
      map['fiber_total'] = Variable<double>(fiberTotal.value);
    }
    if (sugarTotal.present) {
      map['sugar_total'] = Variable<double>(sugarTotal.value);
    }
    if (sodiumTotal.present) {
      map['sodium_total'] = Variable<double>(sodiumTotal.value);
    }
    if (cholesterolTotal.present) {
      map['cholesterol_total'] = Variable<double>(cholesterolTotal.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (templateId.present) {
      map['template_id'] = Variable<int>(templateId.value);
    }
    if (mealType.present) {
      map['meal_type'] = Variable<String>(
        $FoodEntriesTable.$convertermealTypen.toSql(mealType.value),
      );
    }
    if (consumedAt.present) {
      map['consumed_at'] = Variable<int>(consumedAt.value);
    }
    if (dayKey.present) {
      map['day_key'] = Variable<int>(dayKey.value);
    }
    if (consumedQuantity.present) {
      map['consumed_quantity'] = Variable<double>(consumedQuantity.value);
    }
    if (consumedUnit.present) {
      map['consumed_unit'] = Variable<String>(
        $FoodEntriesTable.$converterconsumedUnitn.toSql(consumedUnit.value),
      );
    }
    if (portionDescription.present) {
      map['portion_description'] = Variable<String>(portionDescription.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoodEntriesCompanion(')
          ..write('referenceAmount: $referenceAmount, ')
          ..write('referenceUnit: $referenceUnit, ')
          ..write('servingSizeGrams: $servingSizeGrams, ')
          ..write('calories: $calories, ')
          ..write('protein: $protein, ')
          ..write('carbs: $carbs, ')
          ..write('fat: $fat, ')
          ..write('fiber: $fiber, ')
          ..write('sugar: $sugar, ')
          ..write('sodium: $sodium, ')
          ..write('cholesterol: $cholesterol, ')
          ..write('caloriesTotal: $caloriesTotal, ')
          ..write('proteinTotal: $proteinTotal, ')
          ..write('carbsTotal: $carbsTotal, ')
          ..write('fatTotal: $fatTotal, ')
          ..write('fiberTotal: $fiberTotal, ')
          ..write('sugarTotal: $sugarTotal, ')
          ..write('sodiumTotal: $sodiumTotal, ')
          ..write('cholesterolTotal: $cholesterolTotal, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('imagePath: $imagePath, ')
          ..write('categoryId: $categoryId, ')
          ..write('templateId: $templateId, ')
          ..write('mealType: $mealType, ')
          ..write('consumedAt: $consumedAt, ')
          ..write('dayKey: $dayKey, ')
          ..write('consumedQuantity: $consumedQuantity, ')
          ..write('consumedUnit: $consumedUnit, ')
          ..write('portionDescription: $portionDescription, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $DailyNutritionGoalsTable extends DailyNutritionGoals
    with TableInfo<$DailyNutritionGoalsTable, DailyNutritionGoalRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyNutritionGoalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _effectiveFromDayKeyMeta =
      const VerificationMeta('effectiveFromDayKey');
  @override
  late final GeneratedColumn<int> effectiveFromDayKey = GeneratedColumn<int>(
    'effective_from_day_key',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _caloriesMeta = const VerificationMeta(
    'calories',
  );
  @override
  late final GeneratedColumn<double> calories = GeneratedColumn<double>(
    'calories',
    aliasedName,
    true,
    check: () => ComparableExpr(calories).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _proteinMeta = const VerificationMeta(
    'protein',
  );
  @override
  late final GeneratedColumn<double> protein = GeneratedColumn<double>(
    'protein',
    aliasedName,
    true,
    check: () => ComparableExpr(protein).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _carbsMeta = const VerificationMeta('carbs');
  @override
  late final GeneratedColumn<double> carbs = GeneratedColumn<double>(
    'carbs',
    aliasedName,
    true,
    check: () => ComparableExpr(carbs).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fatMeta = const VerificationMeta('fat');
  @override
  late final GeneratedColumn<double> fat = GeneratedColumn<double>(
    'fat',
    aliasedName,
    true,
    check: () => ComparableExpr(fat).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fiberMeta = const VerificationMeta('fiber');
  @override
  late final GeneratedColumn<double> fiber = GeneratedColumn<double>(
    'fiber',
    aliasedName,
    true,
    check: () => ComparableExpr(fiber).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    id,
    effectiveFromDayKey,
    calories,
    protein,
    carbs,
    fat,
    fiber,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_nutrition_goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyNutritionGoalRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('effective_from_day_key')) {
      context.handle(
        _effectiveFromDayKeyMeta,
        effectiveFromDayKey.isAcceptableOrUnknown(
          data['effective_from_day_key']!,
          _effectiveFromDayKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_effectiveFromDayKeyMeta);
    }
    if (data.containsKey('calories')) {
      context.handle(
        _caloriesMeta,
        calories.isAcceptableOrUnknown(data['calories']!, _caloriesMeta),
      );
    }
    if (data.containsKey('protein')) {
      context.handle(
        _proteinMeta,
        protein.isAcceptableOrUnknown(data['protein']!, _proteinMeta),
      );
    }
    if (data.containsKey('carbs')) {
      context.handle(
        _carbsMeta,
        carbs.isAcceptableOrUnknown(data['carbs']!, _carbsMeta),
      );
    }
    if (data.containsKey('fat')) {
      context.handle(
        _fatMeta,
        fat.isAcceptableOrUnknown(data['fat']!, _fatMeta),
      );
    }
    if (data.containsKey('fiber')) {
      context.handle(
        _fiberMeta,
        fiber.isAcceptableOrUnknown(data['fiber']!, _fiberMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DailyNutritionGoalRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyNutritionGoalRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      effectiveFromDayKey: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}effective_from_day_key'],
      )!,
      calories: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}calories'],
      ),
      protein: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}protein'],
      ),
      carbs: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}carbs'],
      ),
      fat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fat'],
      ),
      fiber: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fiber'],
      ),
    );
  }

  @override
  $DailyNutritionGoalsTable createAlias(String alias) {
    return $DailyNutritionGoalsTable(attachedDatabase, alias);
  }
}

class DailyNutritionGoalRow extends DataClass
    implements Insertable<DailyNutritionGoalRow> {
  final int createdAt;
  final int updatedAt;
  final int id;
  final int effectiveFromDayKey;
  final double? calories;
  final double? protein;
  final double? carbs;
  final double? fat;
  final double? fiber;
  const DailyNutritionGoalRow({
    required this.createdAt,
    required this.updatedAt,
    required this.id,
    required this.effectiveFromDayKey,
    this.calories,
    this.protein,
    this.carbs,
    this.fat,
    this.fiber,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['id'] = Variable<int>(id);
    map['effective_from_day_key'] = Variable<int>(effectiveFromDayKey);
    if (!nullToAbsent || calories != null) {
      map['calories'] = Variable<double>(calories);
    }
    if (!nullToAbsent || protein != null) {
      map['protein'] = Variable<double>(protein);
    }
    if (!nullToAbsent || carbs != null) {
      map['carbs'] = Variable<double>(carbs);
    }
    if (!nullToAbsent || fat != null) {
      map['fat'] = Variable<double>(fat);
    }
    if (!nullToAbsent || fiber != null) {
      map['fiber'] = Variable<double>(fiber);
    }
    return map;
  }

  DailyNutritionGoalsCompanion toCompanion(bool nullToAbsent) {
    return DailyNutritionGoalsCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      id: Value(id),
      effectiveFromDayKey: Value(effectiveFromDayKey),
      calories: calories == null && nullToAbsent
          ? const Value.absent()
          : Value(calories),
      protein: protein == null && nullToAbsent
          ? const Value.absent()
          : Value(protein),
      carbs: carbs == null && nullToAbsent
          ? const Value.absent()
          : Value(carbs),
      fat: fat == null && nullToAbsent ? const Value.absent() : Value(fat),
      fiber: fiber == null && nullToAbsent
          ? const Value.absent()
          : Value(fiber),
    );
  }

  factory DailyNutritionGoalRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyNutritionGoalRow(
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      id: serializer.fromJson<int>(json['id']),
      effectiveFromDayKey: serializer.fromJson<int>(
        json['effectiveFromDayKey'],
      ),
      calories: serializer.fromJson<double?>(json['calories']),
      protein: serializer.fromJson<double?>(json['protein']),
      carbs: serializer.fromJson<double?>(json['carbs']),
      fat: serializer.fromJson<double?>(json['fat']),
      fiber: serializer.fromJson<double?>(json['fiber']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'id': serializer.toJson<int>(id),
      'effectiveFromDayKey': serializer.toJson<int>(effectiveFromDayKey),
      'calories': serializer.toJson<double?>(calories),
      'protein': serializer.toJson<double?>(protein),
      'carbs': serializer.toJson<double?>(carbs),
      'fat': serializer.toJson<double?>(fat),
      'fiber': serializer.toJson<double?>(fiber),
    };
  }

  DailyNutritionGoalRow copyWith({
    int? createdAt,
    int? updatedAt,
    int? id,
    int? effectiveFromDayKey,
    Value<double?> calories = const Value.absent(),
    Value<double?> protein = const Value.absent(),
    Value<double?> carbs = const Value.absent(),
    Value<double?> fat = const Value.absent(),
    Value<double?> fiber = const Value.absent(),
  }) => DailyNutritionGoalRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    id: id ?? this.id,
    effectiveFromDayKey: effectiveFromDayKey ?? this.effectiveFromDayKey,
    calories: calories.present ? calories.value : this.calories,
    protein: protein.present ? protein.value : this.protein,
    carbs: carbs.present ? carbs.value : this.carbs,
    fat: fat.present ? fat.value : this.fat,
    fiber: fiber.present ? fiber.value : this.fiber,
  );
  DailyNutritionGoalRow copyWithCompanion(DailyNutritionGoalsCompanion data) {
    return DailyNutritionGoalRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      id: data.id.present ? data.id.value : this.id,
      effectiveFromDayKey: data.effectiveFromDayKey.present
          ? data.effectiveFromDayKey.value
          : this.effectiveFromDayKey,
      calories: data.calories.present ? data.calories.value : this.calories,
      protein: data.protein.present ? data.protein.value : this.protein,
      carbs: data.carbs.present ? data.carbs.value : this.carbs,
      fat: data.fat.present ? data.fat.value : this.fat,
      fiber: data.fiber.present ? data.fiber.value : this.fiber,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyNutritionGoalRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('effectiveFromDayKey: $effectiveFromDayKey, ')
          ..write('calories: $calories, ')
          ..write('protein: $protein, ')
          ..write('carbs: $carbs, ')
          ..write('fat: $fat, ')
          ..write('fiber: $fiber')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdAt,
    updatedAt,
    id,
    effectiveFromDayKey,
    calories,
    protein,
    carbs,
    fat,
    fiber,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyNutritionGoalRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.id == this.id &&
          other.effectiveFromDayKey == this.effectiveFromDayKey &&
          other.calories == this.calories &&
          other.protein == this.protein &&
          other.carbs == this.carbs &&
          other.fat == this.fat &&
          other.fiber == this.fiber);
}

class DailyNutritionGoalsCompanion
    extends UpdateCompanion<DailyNutritionGoalRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> id;
  final Value<int> effectiveFromDayKey;
  final Value<double?> calories;
  final Value<double?> protein;
  final Value<double?> carbs;
  final Value<double?> fat;
  final Value<double?> fiber;
  const DailyNutritionGoalsCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.effectiveFromDayKey = const Value.absent(),
    this.calories = const Value.absent(),
    this.protein = const Value.absent(),
    this.carbs = const Value.absent(),
    this.fat = const Value.absent(),
    this.fiber = const Value.absent(),
  });
  DailyNutritionGoalsCompanion.insert({
    required int createdAt,
    required int updatedAt,
    this.id = const Value.absent(),
    required int effectiveFromDayKey,
    this.calories = const Value.absent(),
    this.protein = const Value.absent(),
    this.carbs = const Value.absent(),
    this.fat = const Value.absent(),
    this.fiber = const Value.absent(),
  }) : createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       effectiveFromDayKey = Value(effectiveFromDayKey);
  static Insertable<DailyNutritionGoalRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? id,
    Expression<int>? effectiveFromDayKey,
    Expression<double>? calories,
    Expression<double>? protein,
    Expression<double>? carbs,
    Expression<double>? fat,
    Expression<double>? fiber,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (id != null) 'id': id,
      if (effectiveFromDayKey != null)
        'effective_from_day_key': effectiveFromDayKey,
      if (calories != null) 'calories': calories,
      if (protein != null) 'protein': protein,
      if (carbs != null) 'carbs': carbs,
      if (fat != null) 'fat': fat,
      if (fiber != null) 'fiber': fiber,
    });
  }

  DailyNutritionGoalsCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? id,
    Value<int>? effectiveFromDayKey,
    Value<double?>? calories,
    Value<double?>? protein,
    Value<double?>? carbs,
    Value<double?>? fat,
    Value<double?>? fiber,
  }) {
    return DailyNutritionGoalsCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      id: id ?? this.id,
      effectiveFromDayKey: effectiveFromDayKey ?? this.effectiveFromDayKey,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
      fiber: fiber ?? this.fiber,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (effectiveFromDayKey.present) {
      map['effective_from_day_key'] = Variable<int>(effectiveFromDayKey.value);
    }
    if (calories.present) {
      map['calories'] = Variable<double>(calories.value);
    }
    if (protein.present) {
      map['protein'] = Variable<double>(protein.value);
    }
    if (carbs.present) {
      map['carbs'] = Variable<double>(carbs.value);
    }
    if (fat.present) {
      map['fat'] = Variable<double>(fat.value);
    }
    if (fiber.present) {
      map['fiber'] = Variable<double>(fiber.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyNutritionGoalsCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('effectiveFromDayKey: $effectiveFromDayKey, ')
          ..write('calories: $calories, ')
          ..write('protein: $protein, ')
          ..write('carbs: $carbs, ')
          ..write('fat: $fat, ')
          ..write('fiber: $fiber')
          ..write(')'))
        .toString();
  }
}

class $WaterLogsTable extends WaterLogs
    with TableInfo<$WaterLogsTable, WaterLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WaterLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _amountMlMeta = const VerificationMeta(
    'amountMl',
  );
  @override
  late final GeneratedColumn<int> amountMl = GeneratedColumn<int>(
    'amount_ml',
    aliasedName,
    false,
    check: () => ComparableExpr(amountMl).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _loggedAtMeta = const VerificationMeta(
    'loggedAt',
  );
  @override
  late final GeneratedColumn<int> loggedAt = GeneratedColumn<int>(
    'logged_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayKeyMeta = const VerificationMeta('dayKey');
  @override
  late final GeneratedColumn<int> dayKey = GeneratedColumn<int>(
    'day_key',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    id,
    amountMl,
    loggedAt,
    dayKey,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'water_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<WaterLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('amount_ml')) {
      context.handle(
        _amountMlMeta,
        amountMl.isAcceptableOrUnknown(data['amount_ml']!, _amountMlMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMlMeta);
    }
    if (data.containsKey('logged_at')) {
      context.handle(
        _loggedAtMeta,
        loggedAt.isAcceptableOrUnknown(data['logged_at']!, _loggedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_loggedAtMeta);
    }
    if (data.containsKey('day_key')) {
      context.handle(
        _dayKeyMeta,
        dayKey.isAcceptableOrUnknown(data['day_key']!, _dayKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dayKeyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WaterLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WaterLogRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      amountMl: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_ml'],
      )!,
      loggedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}logged_at'],
      )!,
      dayKey: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_key'],
      )!,
    );
  }

  @override
  $WaterLogsTable createAlias(String alias) {
    return $WaterLogsTable(attachedDatabase, alias);
  }
}

class WaterLogRow extends DataClass implements Insertable<WaterLogRow> {
  final int createdAt;
  final int updatedAt;
  final int id;
  final int amountMl;
  final int loggedAt;
  final int dayKey;
  const WaterLogRow({
    required this.createdAt,
    required this.updatedAt,
    required this.id,
    required this.amountMl,
    required this.loggedAt,
    required this.dayKey,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['id'] = Variable<int>(id);
    map['amount_ml'] = Variable<int>(amountMl);
    map['logged_at'] = Variable<int>(loggedAt);
    map['day_key'] = Variable<int>(dayKey);
    return map;
  }

  WaterLogsCompanion toCompanion(bool nullToAbsent) {
    return WaterLogsCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      id: Value(id),
      amountMl: Value(amountMl),
      loggedAt: Value(loggedAt),
      dayKey: Value(dayKey),
    );
  }

  factory WaterLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WaterLogRow(
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      id: serializer.fromJson<int>(json['id']),
      amountMl: serializer.fromJson<int>(json['amountMl']),
      loggedAt: serializer.fromJson<int>(json['loggedAt']),
      dayKey: serializer.fromJson<int>(json['dayKey']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'id': serializer.toJson<int>(id),
      'amountMl': serializer.toJson<int>(amountMl),
      'loggedAt': serializer.toJson<int>(loggedAt),
      'dayKey': serializer.toJson<int>(dayKey),
    };
  }

  WaterLogRow copyWith({
    int? createdAt,
    int? updatedAt,
    int? id,
    int? amountMl,
    int? loggedAt,
    int? dayKey,
  }) => WaterLogRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    id: id ?? this.id,
    amountMl: amountMl ?? this.amountMl,
    loggedAt: loggedAt ?? this.loggedAt,
    dayKey: dayKey ?? this.dayKey,
  );
  WaterLogRow copyWithCompanion(WaterLogsCompanion data) {
    return WaterLogRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      id: data.id.present ? data.id.value : this.id,
      amountMl: data.amountMl.present ? data.amountMl.value : this.amountMl,
      loggedAt: data.loggedAt.present ? data.loggedAt.value : this.loggedAt,
      dayKey: data.dayKey.present ? data.dayKey.value : this.dayKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WaterLogRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('amountMl: $amountMl, ')
          ..write('loggedAt: $loggedAt, ')
          ..write('dayKey: $dayKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(createdAt, updatedAt, id, amountMl, loggedAt, dayKey);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WaterLogRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.id == this.id &&
          other.amountMl == this.amountMl &&
          other.loggedAt == this.loggedAt &&
          other.dayKey == this.dayKey);
}

class WaterLogsCompanion extends UpdateCompanion<WaterLogRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> id;
  final Value<int> amountMl;
  final Value<int> loggedAt;
  final Value<int> dayKey;
  const WaterLogsCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.amountMl = const Value.absent(),
    this.loggedAt = const Value.absent(),
    this.dayKey = const Value.absent(),
  });
  WaterLogsCompanion.insert({
    required int createdAt,
    required int updatedAt,
    this.id = const Value.absent(),
    required int amountMl,
    required int loggedAt,
    required int dayKey,
  }) : createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       amountMl = Value(amountMl),
       loggedAt = Value(loggedAt),
       dayKey = Value(dayKey);
  static Insertable<WaterLogRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? id,
    Expression<int>? amountMl,
    Expression<int>? loggedAt,
    Expression<int>? dayKey,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (id != null) 'id': id,
      if (amountMl != null) 'amount_ml': amountMl,
      if (loggedAt != null) 'logged_at': loggedAt,
      if (dayKey != null) 'day_key': dayKey,
    });
  }

  WaterLogsCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? id,
    Value<int>? amountMl,
    Value<int>? loggedAt,
    Value<int>? dayKey,
  }) {
    return WaterLogsCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      id: id ?? this.id,
      amountMl: amountMl ?? this.amountMl,
      loggedAt: loggedAt ?? this.loggedAt,
      dayKey: dayKey ?? this.dayKey,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (amountMl.present) {
      map['amount_ml'] = Variable<int>(amountMl.value);
    }
    if (loggedAt.present) {
      map['logged_at'] = Variable<int>(loggedAt.value);
    }
    if (dayKey.present) {
      map['day_key'] = Variable<int>(dayKey.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WaterLogsCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('amountMl: $amountMl, ')
          ..write('loggedAt: $loggedAt, ')
          ..write('dayKey: $dayKey')
          ..write(')'))
        .toString();
  }
}

class $DailyStepsTable extends DailySteps
    with TableInfo<$DailyStepsTable, DailyStepsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyStepsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayKeyMeta = const VerificationMeta('dayKey');
  @override
  late final GeneratedColumn<int> dayKey = GeneratedColumn<int>(
    'day_key',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stepsMeta = const VerificationMeta('steps');
  @override
  late final GeneratedColumn<int> steps = GeneratedColumn<int>(
    'steps',
    aliasedName,
    false,
    check: () => ComparableExpr(steps).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [dayKey, steps, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_steps';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyStepsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day_key')) {
      context.handle(
        _dayKeyMeta,
        dayKey.isAcceptableOrUnknown(data['day_key']!, _dayKeyMeta),
      );
    }
    if (data.containsKey('steps')) {
      context.handle(
        _stepsMeta,
        steps.isAcceptableOrUnknown(data['steps']!, _stepsMeta),
      );
    } else if (isInserting) {
      context.missing(_stepsMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {dayKey};
  @override
  DailyStepsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyStepsRow(
      dayKey: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_key'],
      )!,
      steps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}steps'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DailyStepsTable createAlias(String alias) {
    return $DailyStepsTable(attachedDatabase, alias);
  }
}

class DailyStepsRow extends DataClass implements Insertable<DailyStepsRow> {
  final int dayKey;
  final int steps;
  final int updatedAt;
  const DailyStepsRow({
    required this.dayKey,
    required this.steps,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day_key'] = Variable<int>(dayKey);
    map['steps'] = Variable<int>(steps);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  DailyStepsCompanion toCompanion(bool nullToAbsent) {
    return DailyStepsCompanion(
      dayKey: Value(dayKey),
      steps: Value(steps),
      updatedAt: Value(updatedAt),
    );
  }

  factory DailyStepsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyStepsRow(
      dayKey: serializer.fromJson<int>(json['dayKey']),
      steps: serializer.fromJson<int>(json['steps']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dayKey': serializer.toJson<int>(dayKey),
      'steps': serializer.toJson<int>(steps),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  DailyStepsRow copyWith({int? dayKey, int? steps, int? updatedAt}) =>
      DailyStepsRow(
        dayKey: dayKey ?? this.dayKey,
        steps: steps ?? this.steps,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  DailyStepsRow copyWithCompanion(DailyStepsCompanion data) {
    return DailyStepsRow(
      dayKey: data.dayKey.present ? data.dayKey.value : this.dayKey,
      steps: data.steps.present ? data.steps.value : this.steps,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyStepsRow(')
          ..write('dayKey: $dayKey, ')
          ..write('steps: $steps, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(dayKey, steps, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyStepsRow &&
          other.dayKey == this.dayKey &&
          other.steps == this.steps &&
          other.updatedAt == this.updatedAt);
}

class DailyStepsCompanion extends UpdateCompanion<DailyStepsRow> {
  final Value<int> dayKey;
  final Value<int> steps;
  final Value<int> updatedAt;
  const DailyStepsCompanion({
    this.dayKey = const Value.absent(),
    this.steps = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  DailyStepsCompanion.insert({
    this.dayKey = const Value.absent(),
    required int steps,
    required int updatedAt,
  }) : steps = Value(steps),
       updatedAt = Value(updatedAt);
  static Insertable<DailyStepsRow> custom({
    Expression<int>? dayKey,
    Expression<int>? steps,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (dayKey != null) 'day_key': dayKey,
      if (steps != null) 'steps': steps,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  DailyStepsCompanion copyWith({
    Value<int>? dayKey,
    Value<int>? steps,
    Value<int>? updatedAt,
  }) {
    return DailyStepsCompanion(
      dayKey: dayKey ?? this.dayKey,
      steps: steps ?? this.steps,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (dayKey.present) {
      map['day_key'] = Variable<int>(dayKey.value);
    }
    if (steps.present) {
      map['steps'] = Variable<int>(steps.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyStepsCompanion(')
          ..write('dayKey: $dayKey, ')
          ..write('steps: $steps, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $StepEntriesTable extends StepEntries
    with TableInfo<$StepEntriesTable, StepEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StepEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _dayKeyMeta = const VerificationMeta('dayKey');
  @override
  late final GeneratedColumn<int> dayKey = GeneratedColumn<int>(
    'day_key',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stepsMeta = const VerificationMeta('steps');
  @override
  late final GeneratedColumn<int> steps = GeneratedColumn<int>(
    'steps',
    aliasedName,
    false,
    check: () => ComparableExpr(steps).isBetweenValues(1, 100000),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    id,
    dayKey,
    steps,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'step_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<StepEntryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('day_key')) {
      context.handle(
        _dayKeyMeta,
        dayKey.isAcceptableOrUnknown(data['day_key']!, _dayKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dayKeyMeta);
    }
    if (data.containsKey('steps')) {
      context.handle(
        _stepsMeta,
        steps.isAcceptableOrUnknown(data['steps']!, _stepsMeta),
      );
    } else if (isInserting) {
      context.missing(_stepsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StepEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StepEntryRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      dayKey: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_key'],
      )!,
      steps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}steps'],
      )!,
    );
  }

  @override
  $StepEntriesTable createAlias(String alias) {
    return $StepEntriesTable(attachedDatabase, alias);
  }
}

class StepEntryRow extends DataClass implements Insertable<StepEntryRow> {
  final int createdAt;
  final int updatedAt;
  final int id;
  final int dayKey;
  final int steps;
  const StepEntryRow({
    required this.createdAt,
    required this.updatedAt,
    required this.id,
    required this.dayKey,
    required this.steps,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['id'] = Variable<int>(id);
    map['day_key'] = Variable<int>(dayKey);
    map['steps'] = Variable<int>(steps);
    return map;
  }

  StepEntriesCompanion toCompanion(bool nullToAbsent) {
    return StepEntriesCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      id: Value(id),
      dayKey: Value(dayKey),
      steps: Value(steps),
    );
  }

  factory StepEntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StepEntryRow(
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      id: serializer.fromJson<int>(json['id']),
      dayKey: serializer.fromJson<int>(json['dayKey']),
      steps: serializer.fromJson<int>(json['steps']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'id': serializer.toJson<int>(id),
      'dayKey': serializer.toJson<int>(dayKey),
      'steps': serializer.toJson<int>(steps),
    };
  }

  StepEntryRow copyWith({
    int? createdAt,
    int? updatedAt,
    int? id,
    int? dayKey,
    int? steps,
  }) => StepEntryRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    id: id ?? this.id,
    dayKey: dayKey ?? this.dayKey,
    steps: steps ?? this.steps,
  );
  StepEntryRow copyWithCompanion(StepEntriesCompanion data) {
    return StepEntryRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      id: data.id.present ? data.id.value : this.id,
      dayKey: data.dayKey.present ? data.dayKey.value : this.dayKey,
      steps: data.steps.present ? data.steps.value : this.steps,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StepEntryRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('dayKey: $dayKey, ')
          ..write('steps: $steps')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(createdAt, updatedAt, id, dayKey, steps);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StepEntryRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.id == this.id &&
          other.dayKey == this.dayKey &&
          other.steps == this.steps);
}

class StepEntriesCompanion extends UpdateCompanion<StepEntryRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> id;
  final Value<int> dayKey;
  final Value<int> steps;
  const StepEntriesCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.dayKey = const Value.absent(),
    this.steps = const Value.absent(),
  });
  StepEntriesCompanion.insert({
    required int createdAt,
    required int updatedAt,
    this.id = const Value.absent(),
    required int dayKey,
    required int steps,
  }) : createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       dayKey = Value(dayKey),
       steps = Value(steps);
  static Insertable<StepEntryRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? id,
    Expression<int>? dayKey,
    Expression<int>? steps,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (id != null) 'id': id,
      if (dayKey != null) 'day_key': dayKey,
      if (steps != null) 'steps': steps,
    });
  }

  StepEntriesCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? id,
    Value<int>? dayKey,
    Value<int>? steps,
  }) {
    return StepEntriesCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      id: id ?? this.id,
      dayKey: dayKey ?? this.dayKey,
      steps: steps ?? this.steps,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (dayKey.present) {
      map['day_key'] = Variable<int>(dayKey.value);
    }
    if (steps.present) {
      map['steps'] = Variable<int>(steps.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StepEntriesCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('dayKey: $dayKey, ')
          ..write('steps: $steps')
          ..write(')'))
        .toString();
  }
}

class $WeightLogsTable extends WeightLogs
    with TableInfo<$WeightLogsTable, WeightLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WeightLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    false,
    check: () => ComparableExpr(weightKg).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _loggedAtMeta = const VerificationMeta(
    'loggedAt',
  );
  @override
  late final GeneratedColumn<int> loggedAt = GeneratedColumn<int>(
    'logged_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayKeyMeta = const VerificationMeta('dayKey');
  @override
  late final GeneratedColumn<int> dayKey = GeneratedColumn<int>(
    'day_key',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    id,
    weightKg,
    loggedAt,
    dayKey,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'weight_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<WeightLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    } else if (isInserting) {
      context.missing(_weightKgMeta);
    }
    if (data.containsKey('logged_at')) {
      context.handle(
        _loggedAtMeta,
        loggedAt.isAcceptableOrUnknown(data['logged_at']!, _loggedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_loggedAtMeta);
    }
    if (data.containsKey('day_key')) {
      context.handle(
        _dayKeyMeta,
        dayKey.isAcceptableOrUnknown(data['day_key']!, _dayKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dayKeyMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WeightLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeightLogRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      )!,
      loggedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}logged_at'],
      )!,
      dayKey: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_key'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $WeightLogsTable createAlias(String alias) {
    return $WeightLogsTable(attachedDatabase, alias);
  }
}

class WeightLogRow extends DataClass implements Insertable<WeightLogRow> {
  final int createdAt;
  final int updatedAt;
  final int id;
  final double weightKg;
  final int loggedAt;
  final int dayKey;
  final String? notes;
  const WeightLogRow({
    required this.createdAt,
    required this.updatedAt,
    required this.id,
    required this.weightKg,
    required this.loggedAt,
    required this.dayKey,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['id'] = Variable<int>(id);
    map['weight_kg'] = Variable<double>(weightKg);
    map['logged_at'] = Variable<int>(loggedAt);
    map['day_key'] = Variable<int>(dayKey);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  WeightLogsCompanion toCompanion(bool nullToAbsent) {
    return WeightLogsCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      id: Value(id),
      weightKg: Value(weightKg),
      loggedAt: Value(loggedAt),
      dayKey: Value(dayKey),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory WeightLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeightLogRow(
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      id: serializer.fromJson<int>(json['id']),
      weightKg: serializer.fromJson<double>(json['weightKg']),
      loggedAt: serializer.fromJson<int>(json['loggedAt']),
      dayKey: serializer.fromJson<int>(json['dayKey']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'id': serializer.toJson<int>(id),
      'weightKg': serializer.toJson<double>(weightKg),
      'loggedAt': serializer.toJson<int>(loggedAt),
      'dayKey': serializer.toJson<int>(dayKey),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  WeightLogRow copyWith({
    int? createdAt,
    int? updatedAt,
    int? id,
    double? weightKg,
    int? loggedAt,
    int? dayKey,
    Value<String?> notes = const Value.absent(),
  }) => WeightLogRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    id: id ?? this.id,
    weightKg: weightKg ?? this.weightKg,
    loggedAt: loggedAt ?? this.loggedAt,
    dayKey: dayKey ?? this.dayKey,
    notes: notes.present ? notes.value : this.notes,
  );
  WeightLogRow copyWithCompanion(WeightLogsCompanion data) {
    return WeightLogRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      id: data.id.present ? data.id.value : this.id,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      loggedAt: data.loggedAt.present ? data.loggedAt.value : this.loggedAt,
      dayKey: data.dayKey.present ? data.dayKey.value : this.dayKey,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WeightLogRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('weightKg: $weightKg, ')
          ..write('loggedAt: $loggedAt, ')
          ..write('dayKey: $dayKey, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(createdAt, updatedAt, id, weightKg, loggedAt, dayKey, notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeightLogRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.id == this.id &&
          other.weightKg == this.weightKg &&
          other.loggedAt == this.loggedAt &&
          other.dayKey == this.dayKey &&
          other.notes == this.notes);
}

class WeightLogsCompanion extends UpdateCompanion<WeightLogRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> id;
  final Value<double> weightKg;
  final Value<int> loggedAt;
  final Value<int> dayKey;
  final Value<String?> notes;
  const WeightLogsCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.loggedAt = const Value.absent(),
    this.dayKey = const Value.absent(),
    this.notes = const Value.absent(),
  });
  WeightLogsCompanion.insert({
    required int createdAt,
    required int updatedAt,
    this.id = const Value.absent(),
    required double weightKg,
    required int loggedAt,
    required int dayKey,
    this.notes = const Value.absent(),
  }) : createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       weightKg = Value(weightKg),
       loggedAt = Value(loggedAt),
       dayKey = Value(dayKey);
  static Insertable<WeightLogRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? id,
    Expression<double>? weightKg,
    Expression<int>? loggedAt,
    Expression<int>? dayKey,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (id != null) 'id': id,
      if (weightKg != null) 'weight_kg': weightKg,
      if (loggedAt != null) 'logged_at': loggedAt,
      if (dayKey != null) 'day_key': dayKey,
      if (notes != null) 'notes': notes,
    });
  }

  WeightLogsCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? id,
    Value<double>? weightKg,
    Value<int>? loggedAt,
    Value<int>? dayKey,
    Value<String?>? notes,
  }) {
    return WeightLogsCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      id: id ?? this.id,
      weightKg: weightKg ?? this.weightKg,
      loggedAt: loggedAt ?? this.loggedAt,
      dayKey: dayKey ?? this.dayKey,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (loggedAt.present) {
      map['logged_at'] = Variable<int>(loggedAt.value);
    }
    if (dayKey.present) {
      map['day_key'] = Variable<int>(dayKey.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeightLogsCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('weightKg: $weightKg, ')
          ..write('loggedAt: $loggedAt, ')
          ..write('dayKey: $dayKey, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $BodyMeasurementsTable extends BodyMeasurements
    with TableInfo<$BodyMeasurementsTable, BodyMeasurementRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BodyMeasurementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _measuredAtMeta = const VerificationMeta(
    'measuredAt',
  );
  @override
  late final GeneratedColumn<int> measuredAt = GeneratedColumn<int>(
    'measured_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayKeyMeta = const VerificationMeta('dayKey');
  @override
  late final GeneratedColumn<int> dayKey = GeneratedColumn<int>(
    'day_key',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<MeasurementType, String> typeKey =
      GeneratedColumn<String>(
        'type_key',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<MeasurementType>(
        $BodyMeasurementsTable.$convertertypeKey,
      );
  static const VerificationMeta _customNameMeta = const VerificationMeta(
    'customName',
  );
  @override
  late final GeneratedColumn<String> customName = GeneratedColumn<String>(
    'custom_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _valueCmMeta = const VerificationMeta(
    'valueCm',
  );
  @override
  late final GeneratedColumn<double> valueCm = GeneratedColumn<double>(
    'value_cm',
    aliasedName,
    false,
    check: () => ComparableExpr(valueCm).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    id,
    measuredAt,
    dayKey,
    typeKey,
    customName,
    valueCm,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'body_measurements';
  @override
  VerificationContext validateIntegrity(
    Insertable<BodyMeasurementRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('measured_at')) {
      context.handle(
        _measuredAtMeta,
        measuredAt.isAcceptableOrUnknown(data['measured_at']!, _measuredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_measuredAtMeta);
    }
    if (data.containsKey('day_key')) {
      context.handle(
        _dayKeyMeta,
        dayKey.isAcceptableOrUnknown(data['day_key']!, _dayKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dayKeyMeta);
    }
    if (data.containsKey('custom_name')) {
      context.handle(
        _customNameMeta,
        customName.isAcceptableOrUnknown(data['custom_name']!, _customNameMeta),
      );
    }
    if (data.containsKey('value_cm')) {
      context.handle(
        _valueCmMeta,
        valueCm.isAcceptableOrUnknown(data['value_cm']!, _valueCmMeta),
      );
    } else if (isInserting) {
      context.missing(_valueCmMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BodyMeasurementRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BodyMeasurementRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      measuredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}measured_at'],
      )!,
      dayKey: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_key'],
      )!,
      typeKey: $BodyMeasurementsTable.$convertertypeKey.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type_key'],
        )!,
      ),
      customName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_name'],
      ),
      valueCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value_cm'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $BodyMeasurementsTable createAlias(String alias) {
    return $BodyMeasurementsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MeasurementType, String, String> $convertertypeKey =
      const EnumNameConverter<MeasurementType>(MeasurementType.values);
}

class BodyMeasurementRow extends DataClass
    implements Insertable<BodyMeasurementRow> {
  final int createdAt;
  final int updatedAt;
  final int id;
  final int measuredAt;
  final int dayKey;
  final MeasurementType typeKey;
  final String? customName;
  final double valueCm;
  final String? notes;
  const BodyMeasurementRow({
    required this.createdAt,
    required this.updatedAt,
    required this.id,
    required this.measuredAt,
    required this.dayKey,
    required this.typeKey,
    this.customName,
    required this.valueCm,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['id'] = Variable<int>(id);
    map['measured_at'] = Variable<int>(measuredAt);
    map['day_key'] = Variable<int>(dayKey);
    {
      map['type_key'] = Variable<String>(
        $BodyMeasurementsTable.$convertertypeKey.toSql(typeKey),
      );
    }
    if (!nullToAbsent || customName != null) {
      map['custom_name'] = Variable<String>(customName);
    }
    map['value_cm'] = Variable<double>(valueCm);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  BodyMeasurementsCompanion toCompanion(bool nullToAbsent) {
    return BodyMeasurementsCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      id: Value(id),
      measuredAt: Value(measuredAt),
      dayKey: Value(dayKey),
      typeKey: Value(typeKey),
      customName: customName == null && nullToAbsent
          ? const Value.absent()
          : Value(customName),
      valueCm: Value(valueCm),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory BodyMeasurementRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BodyMeasurementRow(
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      id: serializer.fromJson<int>(json['id']),
      measuredAt: serializer.fromJson<int>(json['measuredAt']),
      dayKey: serializer.fromJson<int>(json['dayKey']),
      typeKey: $BodyMeasurementsTable.$convertertypeKey.fromJson(
        serializer.fromJson<String>(json['typeKey']),
      ),
      customName: serializer.fromJson<String?>(json['customName']),
      valueCm: serializer.fromJson<double>(json['valueCm']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'id': serializer.toJson<int>(id),
      'measuredAt': serializer.toJson<int>(measuredAt),
      'dayKey': serializer.toJson<int>(dayKey),
      'typeKey': serializer.toJson<String>(
        $BodyMeasurementsTable.$convertertypeKey.toJson(typeKey),
      ),
      'customName': serializer.toJson<String?>(customName),
      'valueCm': serializer.toJson<double>(valueCm),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  BodyMeasurementRow copyWith({
    int? createdAt,
    int? updatedAt,
    int? id,
    int? measuredAt,
    int? dayKey,
    MeasurementType? typeKey,
    Value<String?> customName = const Value.absent(),
    double? valueCm,
    Value<String?> notes = const Value.absent(),
  }) => BodyMeasurementRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    id: id ?? this.id,
    measuredAt: measuredAt ?? this.measuredAt,
    dayKey: dayKey ?? this.dayKey,
    typeKey: typeKey ?? this.typeKey,
    customName: customName.present ? customName.value : this.customName,
    valueCm: valueCm ?? this.valueCm,
    notes: notes.present ? notes.value : this.notes,
  );
  BodyMeasurementRow copyWithCompanion(BodyMeasurementsCompanion data) {
    return BodyMeasurementRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      id: data.id.present ? data.id.value : this.id,
      measuredAt: data.measuredAt.present
          ? data.measuredAt.value
          : this.measuredAt,
      dayKey: data.dayKey.present ? data.dayKey.value : this.dayKey,
      typeKey: data.typeKey.present ? data.typeKey.value : this.typeKey,
      customName: data.customName.present
          ? data.customName.value
          : this.customName,
      valueCm: data.valueCm.present ? data.valueCm.value : this.valueCm,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BodyMeasurementRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('measuredAt: $measuredAt, ')
          ..write('dayKey: $dayKey, ')
          ..write('typeKey: $typeKey, ')
          ..write('customName: $customName, ')
          ..write('valueCm: $valueCm, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdAt,
    updatedAt,
    id,
    measuredAt,
    dayKey,
    typeKey,
    customName,
    valueCm,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BodyMeasurementRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.id == this.id &&
          other.measuredAt == this.measuredAt &&
          other.dayKey == this.dayKey &&
          other.typeKey == this.typeKey &&
          other.customName == this.customName &&
          other.valueCm == this.valueCm &&
          other.notes == this.notes);
}

class BodyMeasurementsCompanion extends UpdateCompanion<BodyMeasurementRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> id;
  final Value<int> measuredAt;
  final Value<int> dayKey;
  final Value<MeasurementType> typeKey;
  final Value<String?> customName;
  final Value<double> valueCm;
  final Value<String?> notes;
  const BodyMeasurementsCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.measuredAt = const Value.absent(),
    this.dayKey = const Value.absent(),
    this.typeKey = const Value.absent(),
    this.customName = const Value.absent(),
    this.valueCm = const Value.absent(),
    this.notes = const Value.absent(),
  });
  BodyMeasurementsCompanion.insert({
    required int createdAt,
    required int updatedAt,
    this.id = const Value.absent(),
    required int measuredAt,
    required int dayKey,
    required MeasurementType typeKey,
    this.customName = const Value.absent(),
    required double valueCm,
    this.notes = const Value.absent(),
  }) : createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       measuredAt = Value(measuredAt),
       dayKey = Value(dayKey),
       typeKey = Value(typeKey),
       valueCm = Value(valueCm);
  static Insertable<BodyMeasurementRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? id,
    Expression<int>? measuredAt,
    Expression<int>? dayKey,
    Expression<String>? typeKey,
    Expression<String>? customName,
    Expression<double>? valueCm,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (id != null) 'id': id,
      if (measuredAt != null) 'measured_at': measuredAt,
      if (dayKey != null) 'day_key': dayKey,
      if (typeKey != null) 'type_key': typeKey,
      if (customName != null) 'custom_name': customName,
      if (valueCm != null) 'value_cm': valueCm,
      if (notes != null) 'notes': notes,
    });
  }

  BodyMeasurementsCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? id,
    Value<int>? measuredAt,
    Value<int>? dayKey,
    Value<MeasurementType>? typeKey,
    Value<String?>? customName,
    Value<double>? valueCm,
    Value<String?>? notes,
  }) {
    return BodyMeasurementsCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      id: id ?? this.id,
      measuredAt: measuredAt ?? this.measuredAt,
      dayKey: dayKey ?? this.dayKey,
      typeKey: typeKey ?? this.typeKey,
      customName: customName ?? this.customName,
      valueCm: valueCm ?? this.valueCm,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (measuredAt.present) {
      map['measured_at'] = Variable<int>(measuredAt.value);
    }
    if (dayKey.present) {
      map['day_key'] = Variable<int>(dayKey.value);
    }
    if (typeKey.present) {
      map['type_key'] = Variable<String>(
        $BodyMeasurementsTable.$convertertypeKey.toSql(typeKey.value),
      );
    }
    if (customName.present) {
      map['custom_name'] = Variable<String>(customName.value);
    }
    if (valueCm.present) {
      map['value_cm'] = Variable<double>(valueCm.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BodyMeasurementsCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('measuredAt: $measuredAt, ')
          ..write('dayKey: $dayKey, ')
          ..write('typeKey: $typeKey, ')
          ..write('customName: $customName, ')
          ..write('valueCm: $valueCm, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $UserNutritionProfileTable extends UserNutritionProfile
    with TableInfo<$UserNutritionProfileTable, UserNutritionProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserNutritionProfileTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    check: () => id.equals(1),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _heightCmMeta = const VerificationMeta(
    'heightCm',
  );
  @override
  late final GeneratedColumn<double> heightCm = GeneratedColumn<double>(
    'height_cm',
    aliasedName,
    true,
    check: () => ComparableExpr(heightCm).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetWeightKgMeta = const VerificationMeta(
    'targetWeightKg',
  );
  @override
  late final GeneratedColumn<double> targetWeightKg = GeneratedColumn<double>(
    'target_weight_kg',
    aliasedName,
    true,
    check: () => ComparableExpr(targetWeightKg).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _birthYearMeta = const VerificationMeta(
    'birthYear',
  );
  @override
  late final GeneratedColumn<int> birthYear = GeneratedColumn<int>(
    'birth_year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    heightCm,
    targetWeightKg,
    birthYear,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_nutrition_profile';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserNutritionProfileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('height_cm')) {
      context.handle(
        _heightCmMeta,
        heightCm.isAcceptableOrUnknown(data['height_cm']!, _heightCmMeta),
      );
    }
    if (data.containsKey('target_weight_kg')) {
      context.handle(
        _targetWeightKgMeta,
        targetWeightKg.isAcceptableOrUnknown(
          data['target_weight_kg']!,
          _targetWeightKgMeta,
        ),
      );
    }
    if (data.containsKey('birth_year')) {
      context.handle(
        _birthYearMeta,
        birthYear.isAcceptableOrUnknown(data['birth_year']!, _birthYearMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserNutritionProfileRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserNutritionProfileRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      heightCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}height_cm'],
      ),
      targetWeightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target_weight_kg'],
      ),
      birthYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}birth_year'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $UserNutritionProfileTable createAlias(String alias) {
    return $UserNutritionProfileTable(attachedDatabase, alias);
  }
}

class UserNutritionProfileRow extends DataClass
    implements Insertable<UserNutritionProfileRow> {
  final int id;
  final double? heightCm;
  final double? targetWeightKg;
  final int? birthYear;
  final int updatedAt;
  const UserNutritionProfileRow({
    required this.id,
    this.heightCm,
    this.targetWeightKg,
    this.birthYear,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || heightCm != null) {
      map['height_cm'] = Variable<double>(heightCm);
    }
    if (!nullToAbsent || targetWeightKg != null) {
      map['target_weight_kg'] = Variable<double>(targetWeightKg);
    }
    if (!nullToAbsent || birthYear != null) {
      map['birth_year'] = Variable<int>(birthYear);
    }
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  UserNutritionProfileCompanion toCompanion(bool nullToAbsent) {
    return UserNutritionProfileCompanion(
      id: Value(id),
      heightCm: heightCm == null && nullToAbsent
          ? const Value.absent()
          : Value(heightCm),
      targetWeightKg: targetWeightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(targetWeightKg),
      birthYear: birthYear == null && nullToAbsent
          ? const Value.absent()
          : Value(birthYear),
      updatedAt: Value(updatedAt),
    );
  }

  factory UserNutritionProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserNutritionProfileRow(
      id: serializer.fromJson<int>(json['id']),
      heightCm: serializer.fromJson<double?>(json['heightCm']),
      targetWeightKg: serializer.fromJson<double?>(json['targetWeightKg']),
      birthYear: serializer.fromJson<int?>(json['birthYear']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'heightCm': serializer.toJson<double?>(heightCm),
      'targetWeightKg': serializer.toJson<double?>(targetWeightKg),
      'birthYear': serializer.toJson<int?>(birthYear),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  UserNutritionProfileRow copyWith({
    int? id,
    Value<double?> heightCm = const Value.absent(),
    Value<double?> targetWeightKg = const Value.absent(),
    Value<int?> birthYear = const Value.absent(),
    int? updatedAt,
  }) => UserNutritionProfileRow(
    id: id ?? this.id,
    heightCm: heightCm.present ? heightCm.value : this.heightCm,
    targetWeightKg: targetWeightKg.present
        ? targetWeightKg.value
        : this.targetWeightKg,
    birthYear: birthYear.present ? birthYear.value : this.birthYear,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  UserNutritionProfileRow copyWithCompanion(
    UserNutritionProfileCompanion data,
  ) {
    return UserNutritionProfileRow(
      id: data.id.present ? data.id.value : this.id,
      heightCm: data.heightCm.present ? data.heightCm.value : this.heightCm,
      targetWeightKg: data.targetWeightKg.present
          ? data.targetWeightKg.value
          : this.targetWeightKg,
      birthYear: data.birthYear.present ? data.birthYear.value : this.birthYear,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserNutritionProfileRow(')
          ..write('id: $id, ')
          ..write('heightCm: $heightCm, ')
          ..write('targetWeightKg: $targetWeightKg, ')
          ..write('birthYear: $birthYear, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, heightCm, targetWeightKg, birthYear, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserNutritionProfileRow &&
          other.id == this.id &&
          other.heightCm == this.heightCm &&
          other.targetWeightKg == this.targetWeightKg &&
          other.birthYear == this.birthYear &&
          other.updatedAt == this.updatedAt);
}

class UserNutritionProfileCompanion
    extends UpdateCompanion<UserNutritionProfileRow> {
  final Value<int> id;
  final Value<double?> heightCm;
  final Value<double?> targetWeightKg;
  final Value<int?> birthYear;
  final Value<int> updatedAt;
  const UserNutritionProfileCompanion({
    this.id = const Value.absent(),
    this.heightCm = const Value.absent(),
    this.targetWeightKg = const Value.absent(),
    this.birthYear = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  UserNutritionProfileCompanion.insert({
    this.id = const Value.absent(),
    this.heightCm = const Value.absent(),
    this.targetWeightKg = const Value.absent(),
    this.birthYear = const Value.absent(),
    required int updatedAt,
  }) : updatedAt = Value(updatedAt);
  static Insertable<UserNutritionProfileRow> custom({
    Expression<int>? id,
    Expression<double>? heightCm,
    Expression<double>? targetWeightKg,
    Expression<int>? birthYear,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (heightCm != null) 'height_cm': heightCm,
      if (targetWeightKg != null) 'target_weight_kg': targetWeightKg,
      if (birthYear != null) 'birth_year': birthYear,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  UserNutritionProfileCompanion copyWith({
    Value<int>? id,
    Value<double?>? heightCm,
    Value<double?>? targetWeightKg,
    Value<int?>? birthYear,
    Value<int>? updatedAt,
  }) {
    return UserNutritionProfileCompanion(
      id: id ?? this.id,
      heightCm: heightCm ?? this.heightCm,
      targetWeightKg: targetWeightKg ?? this.targetWeightKg,
      birthYear: birthYear ?? this.birthYear,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (heightCm.present) {
      map['height_cm'] = Variable<double>(heightCm.value);
    }
    if (targetWeightKg.present) {
      map['target_weight_kg'] = Variable<double>(targetWeightKg.value);
    }
    if (birthYear.present) {
      map['birth_year'] = Variable<int>(birthYear.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserNutritionProfileCompanion(')
          ..write('id: $id, ')
          ..write('heightCm: $heightCm, ')
          ..write('targetWeightKg: $targetWeightKg, ')
          ..write('birthYear: $birthYear, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $RemindersTable extends Reminders
    with TableInfo<$RemindersTable, ReminderRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RemindersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hourMeta = const VerificationMeta('hour');
  @override
  late final GeneratedColumn<int> hour = GeneratedColumn<int>(
    'hour',
    aliasedName,
    false,
    check: () => ComparableExpr(hour).isBetweenValues(0, 23),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minuteMeta = const VerificationMeta('minute');
  @override
  late final GeneratedColumn<int> minute = GeneratedColumn<int>(
    'minute',
    aliasedName,
    false,
    check: () => ComparableExpr(minute).isBetweenValues(0, 59),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ReminderRepeat, String> repeat =
      GeneratedColumn<String>(
        'repeat',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ReminderRepeat>($RemindersTable.$converterrepeat);
  static const VerificationMeta _weekdaysMaskMeta = const VerificationMeta(
    'weekdaysMask',
  );
  @override
  late final GeneratedColumn<int> weekdaysMask = GeneratedColumn<int>(
    'weekdays_mask',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _onceDayKeyMeta = const VerificationMeta(
    'onceDayKey',
  );
  @override
  late final GeneratedColumn<int> onceDayKey = GeneratedColumn<int>(
    'once_day_key',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ReminderKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ReminderKind>($RemindersTable.$converterkind);
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _soundUriMeta = const VerificationMeta(
    'soundUri',
  );
  @override
  late final GeneratedColumn<String> soundUri = GeneratedColumn<String>(
    'sound_uri',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _soundNameMeta = const VerificationMeta(
    'soundName',
  );
  @override
  late final GeneratedColumn<String> soundName = GeneratedColumn<String>(
    'sound_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    id,
    title,
    body,
    hour,
    minute,
    repeat,
    weekdaysMask,
    onceDayKey,
    kind,
    enabled,
    soundUri,
    soundName,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notifications';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReminderRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    }
    if (data.containsKey('hour')) {
      context.handle(
        _hourMeta,
        hour.isAcceptableOrUnknown(data['hour']!, _hourMeta),
      );
    } else if (isInserting) {
      context.missing(_hourMeta);
    }
    if (data.containsKey('minute')) {
      context.handle(
        _minuteMeta,
        minute.isAcceptableOrUnknown(data['minute']!, _minuteMeta),
      );
    } else if (isInserting) {
      context.missing(_minuteMeta);
    }
    if (data.containsKey('weekdays_mask')) {
      context.handle(
        _weekdaysMaskMeta,
        weekdaysMask.isAcceptableOrUnknown(
          data['weekdays_mask']!,
          _weekdaysMaskMeta,
        ),
      );
    }
    if (data.containsKey('once_day_key')) {
      context.handle(
        _onceDayKeyMeta,
        onceDayKey.isAcceptableOrUnknown(
          data['once_day_key']!,
          _onceDayKeyMeta,
        ),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('sound_uri')) {
      context.handle(
        _soundUriMeta,
        soundUri.isAcceptableOrUnknown(data['sound_uri']!, _soundUriMeta),
      );
    }
    if (data.containsKey('sound_name')) {
      context.handle(
        _soundNameMeta,
        soundName.isAcceptableOrUnknown(data['sound_name']!, _soundNameMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReminderRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReminderRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      ),
      hour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hour'],
      )!,
      minute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minute'],
      )!,
      repeat: $RemindersTable.$converterrepeat.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}repeat'],
        )!,
      ),
      weekdaysMask: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekdays_mask'],
      )!,
      onceDayKey: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}once_day_key'],
      ),
      kind: $RemindersTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      soundUri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sound_uri'],
      ),
      soundName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sound_name'],
      ),
    );
  }

  @override
  $RemindersTable createAlias(String alias) {
    return $RemindersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ReminderRepeat, String, String> $converterrepeat =
      const EnumNameConverter<ReminderRepeat>(ReminderRepeat.values);
  static JsonTypeConverter2<ReminderKind, String, String> $converterkind =
      const EnumNameConverter<ReminderKind>(ReminderKind.values);
}

class ReminderRow extends DataClass implements Insertable<ReminderRow> {
  final int createdAt;
  final int updatedAt;
  final int id;
  final String title;
  final String? body;
  final int hour;
  final int minute;
  final ReminderRepeat repeat;
  final int weekdaysMask;
  final int? onceDayKey;
  final ReminderKind kind;
  final bool enabled;
  final String? soundUri;
  final String? soundName;
  const ReminderRow({
    required this.createdAt,
    required this.updatedAt,
    required this.id,
    required this.title,
    this.body,
    required this.hour,
    required this.minute,
    required this.repeat,
    required this.weekdaysMask,
    this.onceDayKey,
    required this.kind,
    required this.enabled,
    this.soundUri,
    this.soundName,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || body != null) {
      map['body'] = Variable<String>(body);
    }
    map['hour'] = Variable<int>(hour);
    map['minute'] = Variable<int>(minute);
    {
      map['repeat'] = Variable<String>(
        $RemindersTable.$converterrepeat.toSql(repeat),
      );
    }
    map['weekdays_mask'] = Variable<int>(weekdaysMask);
    if (!nullToAbsent || onceDayKey != null) {
      map['once_day_key'] = Variable<int>(onceDayKey);
    }
    {
      map['kind'] = Variable<String>(
        $RemindersTable.$converterkind.toSql(kind),
      );
    }
    map['enabled'] = Variable<bool>(enabled);
    if (!nullToAbsent || soundUri != null) {
      map['sound_uri'] = Variable<String>(soundUri);
    }
    if (!nullToAbsent || soundName != null) {
      map['sound_name'] = Variable<String>(soundName);
    }
    return map;
  }

  RemindersCompanion toCompanion(bool nullToAbsent) {
    return RemindersCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      id: Value(id),
      title: Value(title),
      body: body == null && nullToAbsent ? const Value.absent() : Value(body),
      hour: Value(hour),
      minute: Value(minute),
      repeat: Value(repeat),
      weekdaysMask: Value(weekdaysMask),
      onceDayKey: onceDayKey == null && nullToAbsent
          ? const Value.absent()
          : Value(onceDayKey),
      kind: Value(kind),
      enabled: Value(enabled),
      soundUri: soundUri == null && nullToAbsent
          ? const Value.absent()
          : Value(soundUri),
      soundName: soundName == null && nullToAbsent
          ? const Value.absent()
          : Value(soundName),
    );
  }

  factory ReminderRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReminderRow(
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String?>(json['body']),
      hour: serializer.fromJson<int>(json['hour']),
      minute: serializer.fromJson<int>(json['minute']),
      repeat: $RemindersTable.$converterrepeat.fromJson(
        serializer.fromJson<String>(json['repeat']),
      ),
      weekdaysMask: serializer.fromJson<int>(json['weekdaysMask']),
      onceDayKey: serializer.fromJson<int?>(json['onceDayKey']),
      kind: $RemindersTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      enabled: serializer.fromJson<bool>(json['enabled']),
      soundUri: serializer.fromJson<String?>(json['soundUri']),
      soundName: serializer.fromJson<String?>(json['soundName']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String?>(body),
      'hour': serializer.toJson<int>(hour),
      'minute': serializer.toJson<int>(minute),
      'repeat': serializer.toJson<String>(
        $RemindersTable.$converterrepeat.toJson(repeat),
      ),
      'weekdaysMask': serializer.toJson<int>(weekdaysMask),
      'onceDayKey': serializer.toJson<int?>(onceDayKey),
      'kind': serializer.toJson<String>(
        $RemindersTable.$converterkind.toJson(kind),
      ),
      'enabled': serializer.toJson<bool>(enabled),
      'soundUri': serializer.toJson<String?>(soundUri),
      'soundName': serializer.toJson<String?>(soundName),
    };
  }

  ReminderRow copyWith({
    int? createdAt,
    int? updatedAt,
    int? id,
    String? title,
    Value<String?> body = const Value.absent(),
    int? hour,
    int? minute,
    ReminderRepeat? repeat,
    int? weekdaysMask,
    Value<int?> onceDayKey = const Value.absent(),
    ReminderKind? kind,
    bool? enabled,
    Value<String?> soundUri = const Value.absent(),
    Value<String?> soundName = const Value.absent(),
  }) => ReminderRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    id: id ?? this.id,
    title: title ?? this.title,
    body: body.present ? body.value : this.body,
    hour: hour ?? this.hour,
    minute: minute ?? this.minute,
    repeat: repeat ?? this.repeat,
    weekdaysMask: weekdaysMask ?? this.weekdaysMask,
    onceDayKey: onceDayKey.present ? onceDayKey.value : this.onceDayKey,
    kind: kind ?? this.kind,
    enabled: enabled ?? this.enabled,
    soundUri: soundUri.present ? soundUri.value : this.soundUri,
    soundName: soundName.present ? soundName.value : this.soundName,
  );
  ReminderRow copyWithCompanion(RemindersCompanion data) {
    return ReminderRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      hour: data.hour.present ? data.hour.value : this.hour,
      minute: data.minute.present ? data.minute.value : this.minute,
      repeat: data.repeat.present ? data.repeat.value : this.repeat,
      weekdaysMask: data.weekdaysMask.present
          ? data.weekdaysMask.value
          : this.weekdaysMask,
      onceDayKey: data.onceDayKey.present
          ? data.onceDayKey.value
          : this.onceDayKey,
      kind: data.kind.present ? data.kind.value : this.kind,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      soundUri: data.soundUri.present ? data.soundUri.value : this.soundUri,
      soundName: data.soundName.present ? data.soundName.value : this.soundName,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReminderRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('hour: $hour, ')
          ..write('minute: $minute, ')
          ..write('repeat: $repeat, ')
          ..write('weekdaysMask: $weekdaysMask, ')
          ..write('onceDayKey: $onceDayKey, ')
          ..write('kind: $kind, ')
          ..write('enabled: $enabled, ')
          ..write('soundUri: $soundUri, ')
          ..write('soundName: $soundName')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdAt,
    updatedAt,
    id,
    title,
    body,
    hour,
    minute,
    repeat,
    weekdaysMask,
    onceDayKey,
    kind,
    enabled,
    soundUri,
    soundName,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReminderRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.id == this.id &&
          other.title == this.title &&
          other.body == this.body &&
          other.hour == this.hour &&
          other.minute == this.minute &&
          other.repeat == this.repeat &&
          other.weekdaysMask == this.weekdaysMask &&
          other.onceDayKey == this.onceDayKey &&
          other.kind == this.kind &&
          other.enabled == this.enabled &&
          other.soundUri == this.soundUri &&
          other.soundName == this.soundName);
}

class RemindersCompanion extends UpdateCompanion<ReminderRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> id;
  final Value<String> title;
  final Value<String?> body;
  final Value<int> hour;
  final Value<int> minute;
  final Value<ReminderRepeat> repeat;
  final Value<int> weekdaysMask;
  final Value<int?> onceDayKey;
  final Value<ReminderKind> kind;
  final Value<bool> enabled;
  final Value<String?> soundUri;
  final Value<String?> soundName;
  const RemindersCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.hour = const Value.absent(),
    this.minute = const Value.absent(),
    this.repeat = const Value.absent(),
    this.weekdaysMask = const Value.absent(),
    this.onceDayKey = const Value.absent(),
    this.kind = const Value.absent(),
    this.enabled = const Value.absent(),
    this.soundUri = const Value.absent(),
    this.soundName = const Value.absent(),
  });
  RemindersCompanion.insert({
    required int createdAt,
    required int updatedAt,
    this.id = const Value.absent(),
    required String title,
    this.body = const Value.absent(),
    required int hour,
    required int minute,
    required ReminderRepeat repeat,
    this.weekdaysMask = const Value.absent(),
    this.onceDayKey = const Value.absent(),
    required ReminderKind kind,
    this.enabled = const Value.absent(),
    this.soundUri = const Value.absent(),
    this.soundName = const Value.absent(),
  }) : createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       title = Value(title),
       hour = Value(hour),
       minute = Value(minute),
       repeat = Value(repeat),
       kind = Value(kind);
  static Insertable<ReminderRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? body,
    Expression<int>? hour,
    Expression<int>? minute,
    Expression<String>? repeat,
    Expression<int>? weekdaysMask,
    Expression<int>? onceDayKey,
    Expression<String>? kind,
    Expression<bool>? enabled,
    Expression<String>? soundUri,
    Expression<String>? soundName,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (hour != null) 'hour': hour,
      if (minute != null) 'minute': minute,
      if (repeat != null) 'repeat': repeat,
      if (weekdaysMask != null) 'weekdays_mask': weekdaysMask,
      if (onceDayKey != null) 'once_day_key': onceDayKey,
      if (kind != null) 'kind': kind,
      if (enabled != null) 'enabled': enabled,
      if (soundUri != null) 'sound_uri': soundUri,
      if (soundName != null) 'sound_name': soundName,
    });
  }

  RemindersCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? id,
    Value<String>? title,
    Value<String?>? body,
    Value<int>? hour,
    Value<int>? minute,
    Value<ReminderRepeat>? repeat,
    Value<int>? weekdaysMask,
    Value<int?>? onceDayKey,
    Value<ReminderKind>? kind,
    Value<bool>? enabled,
    Value<String?>? soundUri,
    Value<String?>? soundName,
  }) {
    return RemindersCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      repeat: repeat ?? this.repeat,
      weekdaysMask: weekdaysMask ?? this.weekdaysMask,
      onceDayKey: onceDayKey ?? this.onceDayKey,
      kind: kind ?? this.kind,
      enabled: enabled ?? this.enabled,
      soundUri: soundUri ?? this.soundUri,
      soundName: soundName ?? this.soundName,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (hour.present) {
      map['hour'] = Variable<int>(hour.value);
    }
    if (minute.present) {
      map['minute'] = Variable<int>(minute.value);
    }
    if (repeat.present) {
      map['repeat'] = Variable<String>(
        $RemindersTable.$converterrepeat.toSql(repeat.value),
      );
    }
    if (weekdaysMask.present) {
      map['weekdays_mask'] = Variable<int>(weekdaysMask.value);
    }
    if (onceDayKey.present) {
      map['once_day_key'] = Variable<int>(onceDayKey.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $RemindersTable.$converterkind.toSql(kind.value),
      );
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (soundUri.present) {
      map['sound_uri'] = Variable<String>(soundUri.value);
    }
    if (soundName.present) {
      map['sound_name'] = Variable<String>(soundName.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RemindersCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('hour: $hour, ')
          ..write('minute: $minute, ')
          ..write('repeat: $repeat, ')
          ..write('weekdaysMask: $weekdaysMask, ')
          ..write('onceDayKey: $onceDayKey, ')
          ..write('kind: $kind, ')
          ..write('enabled: $enabled, ')
          ..write('soundUri: $soundUri, ')
          ..write('soundName: $soundName')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSettingRow extends DataClass implements Insertable<AppSettingRow> {
  final String key;
  final String value;
  const AppSettingRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(key: Value(key), value: Value(value));
  }

  factory AppSettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppSettingRow copyWith({String? key, String? value}) =>
      AppSettingRow(key: key ?? this.key, value: value ?? this.value);
  AppSettingRow copyWithCompanion(AppSettingsCompanion data) {
    return AppSettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingRow &&
          other.key == this.key &&
          other.value == this.value);
}

class AppSettingsCompanion extends UpdateCompanion<AppSettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppSettingRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MealPlansTable extends MealPlans
    with TableInfo<$MealPlansTable, MealPlanRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MealPlansTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _dayKeyMeta = const VerificationMeta('dayKey');
  @override
  late final GeneratedColumn<int> dayKey = GeneratedColumn<int>(
    'day_key',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    id,
    dayKey,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meal_plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<MealPlanRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('day_key')) {
      context.handle(
        _dayKeyMeta,
        dayKey.isAcceptableOrUnknown(data['day_key']!, _dayKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dayKeyMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MealPlanRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MealPlanRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      dayKey: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_key'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $MealPlansTable createAlias(String alias) {
    return $MealPlansTable(attachedDatabase, alias);
  }
}

class MealPlanRow extends DataClass implements Insertable<MealPlanRow> {
  final int createdAt;
  final int updatedAt;
  final int id;
  final int dayKey;
  final String? notes;
  const MealPlanRow({
    required this.createdAt,
    required this.updatedAt,
    required this.id,
    required this.dayKey,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['id'] = Variable<int>(id);
    map['day_key'] = Variable<int>(dayKey);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  MealPlansCompanion toCompanion(bool nullToAbsent) {
    return MealPlansCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      id: Value(id),
      dayKey: Value(dayKey),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory MealPlanRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MealPlanRow(
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      id: serializer.fromJson<int>(json['id']),
      dayKey: serializer.fromJson<int>(json['dayKey']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'id': serializer.toJson<int>(id),
      'dayKey': serializer.toJson<int>(dayKey),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  MealPlanRow copyWith({
    int? createdAt,
    int? updatedAt,
    int? id,
    int? dayKey,
    Value<String?> notes = const Value.absent(),
  }) => MealPlanRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    id: id ?? this.id,
    dayKey: dayKey ?? this.dayKey,
    notes: notes.present ? notes.value : this.notes,
  );
  MealPlanRow copyWithCompanion(MealPlansCompanion data) {
    return MealPlanRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      id: data.id.present ? data.id.value : this.id,
      dayKey: data.dayKey.present ? data.dayKey.value : this.dayKey,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MealPlanRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('dayKey: $dayKey, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(createdAt, updatedAt, id, dayKey, notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MealPlanRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.id == this.id &&
          other.dayKey == this.dayKey &&
          other.notes == this.notes);
}

class MealPlansCompanion extends UpdateCompanion<MealPlanRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> id;
  final Value<int> dayKey;
  final Value<String?> notes;
  const MealPlansCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.dayKey = const Value.absent(),
    this.notes = const Value.absent(),
  });
  MealPlansCompanion.insert({
    required int createdAt,
    required int updatedAt,
    this.id = const Value.absent(),
    required int dayKey,
    this.notes = const Value.absent(),
  }) : createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       dayKey = Value(dayKey);
  static Insertable<MealPlanRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? id,
    Expression<int>? dayKey,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (id != null) 'id': id,
      if (dayKey != null) 'day_key': dayKey,
      if (notes != null) 'notes': notes,
    });
  }

  MealPlansCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? id,
    Value<int>? dayKey,
    Value<String?>? notes,
  }) {
    return MealPlansCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      id: id ?? this.id,
      dayKey: dayKey ?? this.dayKey,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (dayKey.present) {
      map['day_key'] = Variable<int>(dayKey.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MealPlansCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('dayKey: $dayKey, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $MealPlanItemsTable extends MealPlanItems
    with TableInfo<$MealPlanItemsTable, MealPlanItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MealPlanItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _referenceAmountMeta = const VerificationMeta(
    'referenceAmount',
  );
  @override
  late final GeneratedColumn<double> referenceAmount = GeneratedColumn<double>(
    'reference_amount',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<NutritionUnit?, String>
  referenceUnit = GeneratedColumn<String>(
    'reference_unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<NutritionUnit?>($MealPlanItemsTable.$converterreferenceUnitn);
  static const VerificationMeta _servingSizeGramsMeta = const VerificationMeta(
    'servingSizeGrams',
  );
  @override
  late final GeneratedColumn<double> servingSizeGrams = GeneratedColumn<double>(
    'serving_size_grams',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _caloriesMeta = const VerificationMeta(
    'calories',
  );
  @override
  late final GeneratedColumn<double> calories = GeneratedColumn<double>(
    'calories',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _proteinMeta = const VerificationMeta(
    'protein',
  );
  @override
  late final GeneratedColumn<double> protein = GeneratedColumn<double>(
    'protein',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _carbsMeta = const VerificationMeta('carbs');
  @override
  late final GeneratedColumn<double> carbs = GeneratedColumn<double>(
    'carbs',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fatMeta = const VerificationMeta('fat');
  @override
  late final GeneratedColumn<double> fat = GeneratedColumn<double>(
    'fat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fiberMeta = const VerificationMeta('fiber');
  @override
  late final GeneratedColumn<double> fiber = GeneratedColumn<double>(
    'fiber',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sugarMeta = const VerificationMeta('sugar');
  @override
  late final GeneratedColumn<double> sugar = GeneratedColumn<double>(
    'sugar',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sodiumMeta = const VerificationMeta('sodium');
  @override
  late final GeneratedColumn<double> sodium = GeneratedColumn<double>(
    'sodium',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cholesterolMeta = const VerificationMeta(
    'cholesterol',
  );
  @override
  late final GeneratedColumn<double> cholesterol = GeneratedColumn<double>(
    'cholesterol',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _caloriesTotalMeta = const VerificationMeta(
    'caloriesTotal',
  );
  @override
  late final GeneratedColumn<double> caloriesTotal = GeneratedColumn<double>(
    'calories_total',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _proteinTotalMeta = const VerificationMeta(
    'proteinTotal',
  );
  @override
  late final GeneratedColumn<double> proteinTotal = GeneratedColumn<double>(
    'protein_total',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _carbsTotalMeta = const VerificationMeta(
    'carbsTotal',
  );
  @override
  late final GeneratedColumn<double> carbsTotal = GeneratedColumn<double>(
    'carbs_total',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fatTotalMeta = const VerificationMeta(
    'fatTotal',
  );
  @override
  late final GeneratedColumn<double> fatTotal = GeneratedColumn<double>(
    'fat_total',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fiberTotalMeta = const VerificationMeta(
    'fiberTotal',
  );
  @override
  late final GeneratedColumn<double> fiberTotal = GeneratedColumn<double>(
    'fiber_total',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sugarTotalMeta = const VerificationMeta(
    'sugarTotal',
  );
  @override
  late final GeneratedColumn<double> sugarTotal = GeneratedColumn<double>(
    'sugar_total',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sodiumTotalMeta = const VerificationMeta(
    'sodiumTotal',
  );
  @override
  late final GeneratedColumn<double> sodiumTotal = GeneratedColumn<double>(
    'sodium_total',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cholesterolTotalMeta = const VerificationMeta(
    'cholesterolTotal',
  );
  @override
  late final GeneratedColumn<double> cholesterolTotal = GeneratedColumn<double>(
    'cholesterol_total',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _planIdMeta = const VerificationMeta('planId');
  @override
  late final GeneratedColumn<int> planId = GeneratedColumn<int>(
    'plan_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES meal_plans (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<int> templateId = GeneratedColumn<int>(
    'template_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES food_templates (id) ON DELETE SET NULL',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<MealType, String> mealType =
      GeneratedColumn<String>(
        'meal_type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<MealType>($MealPlanItemsTable.$convertermealType);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _plannedQuantityMeta = const VerificationMeta(
    'plannedQuantity',
  );
  @override
  late final GeneratedColumn<double> plannedQuantity = GeneratedColumn<double>(
    'planned_quantity',
    aliasedName,
    true,
    check: () => ComparableExpr(plannedQuantity).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<NutritionUnit?, String>
  plannedUnit = GeneratedColumn<String>(
    'planned_unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<NutritionUnit?>($MealPlanItemsTable.$converterplannedUnitn);
  @override
  late final GeneratedColumnWithTypeConverter<MealPlanItemStatus, String>
  status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: Constant(MealPlanItemStatus.planned.name),
  ).withConverter<MealPlanItemStatus>($MealPlanItemsTable.$converterstatus);
  static const VerificationMeta _consumedEntryIdMeta = const VerificationMeta(
    'consumedEntryId',
  );
  @override
  late final GeneratedColumn<int> consumedEntryId = GeneratedColumn<int>(
    'consumed_entry_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'UNIQUE REFERENCES food_entries (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    referenceAmount,
    referenceUnit,
    servingSizeGrams,
    calories,
    protein,
    carbs,
    fat,
    fiber,
    sugar,
    sodium,
    cholesterol,
    caloriesTotal,
    proteinTotal,
    carbsTotal,
    fatTotal,
    fiberTotal,
    sugarTotal,
    sodiumTotal,
    cholesterolTotal,
    createdAt,
    updatedAt,
    id,
    planId,
    templateId,
    mealType,
    title,
    plannedQuantity,
    plannedUnit,
    status,
    consumedEntryId,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meal_plan_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<MealPlanItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('reference_amount')) {
      context.handle(
        _referenceAmountMeta,
        referenceAmount.isAcceptableOrUnknown(
          data['reference_amount']!,
          _referenceAmountMeta,
        ),
      );
    }
    if (data.containsKey('serving_size_grams')) {
      context.handle(
        _servingSizeGramsMeta,
        servingSizeGrams.isAcceptableOrUnknown(
          data['serving_size_grams']!,
          _servingSizeGramsMeta,
        ),
      );
    }
    if (data.containsKey('calories')) {
      context.handle(
        _caloriesMeta,
        calories.isAcceptableOrUnknown(data['calories']!, _caloriesMeta),
      );
    }
    if (data.containsKey('protein')) {
      context.handle(
        _proteinMeta,
        protein.isAcceptableOrUnknown(data['protein']!, _proteinMeta),
      );
    }
    if (data.containsKey('carbs')) {
      context.handle(
        _carbsMeta,
        carbs.isAcceptableOrUnknown(data['carbs']!, _carbsMeta),
      );
    }
    if (data.containsKey('fat')) {
      context.handle(
        _fatMeta,
        fat.isAcceptableOrUnknown(data['fat']!, _fatMeta),
      );
    }
    if (data.containsKey('fiber')) {
      context.handle(
        _fiberMeta,
        fiber.isAcceptableOrUnknown(data['fiber']!, _fiberMeta),
      );
    }
    if (data.containsKey('sugar')) {
      context.handle(
        _sugarMeta,
        sugar.isAcceptableOrUnknown(data['sugar']!, _sugarMeta),
      );
    }
    if (data.containsKey('sodium')) {
      context.handle(
        _sodiumMeta,
        sodium.isAcceptableOrUnknown(data['sodium']!, _sodiumMeta),
      );
    }
    if (data.containsKey('cholesterol')) {
      context.handle(
        _cholesterolMeta,
        cholesterol.isAcceptableOrUnknown(
          data['cholesterol']!,
          _cholesterolMeta,
        ),
      );
    }
    if (data.containsKey('calories_total')) {
      context.handle(
        _caloriesTotalMeta,
        caloriesTotal.isAcceptableOrUnknown(
          data['calories_total']!,
          _caloriesTotalMeta,
        ),
      );
    }
    if (data.containsKey('protein_total')) {
      context.handle(
        _proteinTotalMeta,
        proteinTotal.isAcceptableOrUnknown(
          data['protein_total']!,
          _proteinTotalMeta,
        ),
      );
    }
    if (data.containsKey('carbs_total')) {
      context.handle(
        _carbsTotalMeta,
        carbsTotal.isAcceptableOrUnknown(data['carbs_total']!, _carbsTotalMeta),
      );
    }
    if (data.containsKey('fat_total')) {
      context.handle(
        _fatTotalMeta,
        fatTotal.isAcceptableOrUnknown(data['fat_total']!, _fatTotalMeta),
      );
    }
    if (data.containsKey('fiber_total')) {
      context.handle(
        _fiberTotalMeta,
        fiberTotal.isAcceptableOrUnknown(data['fiber_total']!, _fiberTotalMeta),
      );
    }
    if (data.containsKey('sugar_total')) {
      context.handle(
        _sugarTotalMeta,
        sugarTotal.isAcceptableOrUnknown(data['sugar_total']!, _sugarTotalMeta),
      );
    }
    if (data.containsKey('sodium_total')) {
      context.handle(
        _sodiumTotalMeta,
        sodiumTotal.isAcceptableOrUnknown(
          data['sodium_total']!,
          _sodiumTotalMeta,
        ),
      );
    }
    if (data.containsKey('cholesterol_total')) {
      context.handle(
        _cholesterolTotalMeta,
        cholesterolTotal.isAcceptableOrUnknown(
          data['cholesterol_total']!,
          _cholesterolTotalMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('plan_id')) {
      context.handle(
        _planIdMeta,
        planId.isAcceptableOrUnknown(data['plan_id']!, _planIdMeta),
      );
    } else if (isInserting) {
      context.missing(_planIdMeta);
    }
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('planned_quantity')) {
      context.handle(
        _plannedQuantityMeta,
        plannedQuantity.isAcceptableOrUnknown(
          data['planned_quantity']!,
          _plannedQuantityMeta,
        ),
      );
    }
    if (data.containsKey('consumed_entry_id')) {
      context.handle(
        _consumedEntryIdMeta,
        consumedEntryId.isAcceptableOrUnknown(
          data['consumed_entry_id']!,
          _consumedEntryIdMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MealPlanItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MealPlanItemRow(
      referenceAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}reference_amount'],
      ),
      referenceUnit: $MealPlanItemsTable.$converterreferenceUnitn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}reference_unit'],
        ),
      ),
      servingSizeGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}serving_size_grams'],
      ),
      calories: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}calories'],
      ),
      protein: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}protein'],
      ),
      carbs: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}carbs'],
      ),
      fat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fat'],
      ),
      fiber: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fiber'],
      ),
      sugar: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sugar'],
      ),
      sodium: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sodium'],
      ),
      cholesterol: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cholesterol'],
      ),
      caloriesTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}calories_total'],
      ),
      proteinTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}protein_total'],
      ),
      carbsTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}carbs_total'],
      ),
      fatTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fat_total'],
      ),
      fiberTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fiber_total'],
      ),
      sugarTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sugar_total'],
      ),
      sodiumTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sodium_total'],
      ),
      cholesterolTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cholesterol_total'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      planId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}plan_id'],
      )!,
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}template_id'],
      ),
      mealType: $MealPlanItemsTable.$convertermealType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}meal_type'],
        )!,
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      plannedQuantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}planned_quantity'],
      ),
      plannedUnit: $MealPlanItemsTable.$converterplannedUnitn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}planned_unit'],
        ),
      ),
      status: $MealPlanItemsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      consumedEntryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}consumed_entry_id'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $MealPlanItemsTable createAlias(String alias) {
    return $MealPlanItemsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<NutritionUnit, String, String>
  $converterreferenceUnit = const EnumNameConverter<NutritionUnit>(
    NutritionUnit.values,
  );
  static JsonTypeConverter2<NutritionUnit?, String?, String?>
  $converterreferenceUnitn = JsonTypeConverter2.asNullable(
    $converterreferenceUnit,
  );
  static JsonTypeConverter2<MealType, String, String> $convertermealType =
      const EnumNameConverter<MealType>(MealType.values);
  static JsonTypeConverter2<NutritionUnit, String, String>
  $converterplannedUnit = const EnumNameConverter<NutritionUnit>(
    NutritionUnit.values,
  );
  static JsonTypeConverter2<NutritionUnit?, String?, String?>
  $converterplannedUnitn = JsonTypeConverter2.asNullable($converterplannedUnit);
  static JsonTypeConverter2<MealPlanItemStatus, String, String>
  $converterstatus = const EnumNameConverter<MealPlanItemStatus>(
    MealPlanItemStatus.values,
  );
}

class MealPlanItemRow extends DataClass implements Insertable<MealPlanItemRow> {
  final double? referenceAmount;
  final NutritionUnit? referenceUnit;
  final double? servingSizeGrams;
  final double? calories;
  final double? protein;
  final double? carbs;
  final double? fat;
  final double? fiber;
  final double? sugar;
  final double? sodium;
  final double? cholesterol;
  final double? caloriesTotal;
  final double? proteinTotal;
  final double? carbsTotal;
  final double? fatTotal;
  final double? fiberTotal;
  final double? sugarTotal;
  final double? sodiumTotal;
  final double? cholesterolTotal;
  final int createdAt;
  final int updatedAt;
  final int id;
  final int planId;
  final int? templateId;
  final MealType mealType;
  final String title;
  final double? plannedQuantity;
  final NutritionUnit? plannedUnit;
  final MealPlanItemStatus status;
  final int? consumedEntryId;
  final int sortOrder;
  const MealPlanItemRow({
    this.referenceAmount,
    this.referenceUnit,
    this.servingSizeGrams,
    this.calories,
    this.protein,
    this.carbs,
    this.fat,
    this.fiber,
    this.sugar,
    this.sodium,
    this.cholesterol,
    this.caloriesTotal,
    this.proteinTotal,
    this.carbsTotal,
    this.fatTotal,
    this.fiberTotal,
    this.sugarTotal,
    this.sodiumTotal,
    this.cholesterolTotal,
    required this.createdAt,
    required this.updatedAt,
    required this.id,
    required this.planId,
    this.templateId,
    required this.mealType,
    required this.title,
    this.plannedQuantity,
    this.plannedUnit,
    required this.status,
    this.consumedEntryId,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || referenceAmount != null) {
      map['reference_amount'] = Variable<double>(referenceAmount);
    }
    if (!nullToAbsent || referenceUnit != null) {
      map['reference_unit'] = Variable<String>(
        $MealPlanItemsTable.$converterreferenceUnitn.toSql(referenceUnit),
      );
    }
    if (!nullToAbsent || servingSizeGrams != null) {
      map['serving_size_grams'] = Variable<double>(servingSizeGrams);
    }
    if (!nullToAbsent || calories != null) {
      map['calories'] = Variable<double>(calories);
    }
    if (!nullToAbsent || protein != null) {
      map['protein'] = Variable<double>(protein);
    }
    if (!nullToAbsent || carbs != null) {
      map['carbs'] = Variable<double>(carbs);
    }
    if (!nullToAbsent || fat != null) {
      map['fat'] = Variable<double>(fat);
    }
    if (!nullToAbsent || fiber != null) {
      map['fiber'] = Variable<double>(fiber);
    }
    if (!nullToAbsent || sugar != null) {
      map['sugar'] = Variable<double>(sugar);
    }
    if (!nullToAbsent || sodium != null) {
      map['sodium'] = Variable<double>(sodium);
    }
    if (!nullToAbsent || cholesterol != null) {
      map['cholesterol'] = Variable<double>(cholesterol);
    }
    if (!nullToAbsent || caloriesTotal != null) {
      map['calories_total'] = Variable<double>(caloriesTotal);
    }
    if (!nullToAbsent || proteinTotal != null) {
      map['protein_total'] = Variable<double>(proteinTotal);
    }
    if (!nullToAbsent || carbsTotal != null) {
      map['carbs_total'] = Variable<double>(carbsTotal);
    }
    if (!nullToAbsent || fatTotal != null) {
      map['fat_total'] = Variable<double>(fatTotal);
    }
    if (!nullToAbsent || fiberTotal != null) {
      map['fiber_total'] = Variable<double>(fiberTotal);
    }
    if (!nullToAbsent || sugarTotal != null) {
      map['sugar_total'] = Variable<double>(sugarTotal);
    }
    if (!nullToAbsent || sodiumTotal != null) {
      map['sodium_total'] = Variable<double>(sodiumTotal);
    }
    if (!nullToAbsent || cholesterolTotal != null) {
      map['cholesterol_total'] = Variable<double>(cholesterolTotal);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['id'] = Variable<int>(id);
    map['plan_id'] = Variable<int>(planId);
    if (!nullToAbsent || templateId != null) {
      map['template_id'] = Variable<int>(templateId);
    }
    {
      map['meal_type'] = Variable<String>(
        $MealPlanItemsTable.$convertermealType.toSql(mealType),
      );
    }
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || plannedQuantity != null) {
      map['planned_quantity'] = Variable<double>(plannedQuantity);
    }
    if (!nullToAbsent || plannedUnit != null) {
      map['planned_unit'] = Variable<String>(
        $MealPlanItemsTable.$converterplannedUnitn.toSql(plannedUnit),
      );
    }
    {
      map['status'] = Variable<String>(
        $MealPlanItemsTable.$converterstatus.toSql(status),
      );
    }
    if (!nullToAbsent || consumedEntryId != null) {
      map['consumed_entry_id'] = Variable<int>(consumedEntryId);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  MealPlanItemsCompanion toCompanion(bool nullToAbsent) {
    return MealPlanItemsCompanion(
      referenceAmount: referenceAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceAmount),
      referenceUnit: referenceUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceUnit),
      servingSizeGrams: servingSizeGrams == null && nullToAbsent
          ? const Value.absent()
          : Value(servingSizeGrams),
      calories: calories == null && nullToAbsent
          ? const Value.absent()
          : Value(calories),
      protein: protein == null && nullToAbsent
          ? const Value.absent()
          : Value(protein),
      carbs: carbs == null && nullToAbsent
          ? const Value.absent()
          : Value(carbs),
      fat: fat == null && nullToAbsent ? const Value.absent() : Value(fat),
      fiber: fiber == null && nullToAbsent
          ? const Value.absent()
          : Value(fiber),
      sugar: sugar == null && nullToAbsent
          ? const Value.absent()
          : Value(sugar),
      sodium: sodium == null && nullToAbsent
          ? const Value.absent()
          : Value(sodium),
      cholesterol: cholesterol == null && nullToAbsent
          ? const Value.absent()
          : Value(cholesterol),
      caloriesTotal: caloriesTotal == null && nullToAbsent
          ? const Value.absent()
          : Value(caloriesTotal),
      proteinTotal: proteinTotal == null && nullToAbsent
          ? const Value.absent()
          : Value(proteinTotal),
      carbsTotal: carbsTotal == null && nullToAbsent
          ? const Value.absent()
          : Value(carbsTotal),
      fatTotal: fatTotal == null && nullToAbsent
          ? const Value.absent()
          : Value(fatTotal),
      fiberTotal: fiberTotal == null && nullToAbsent
          ? const Value.absent()
          : Value(fiberTotal),
      sugarTotal: sugarTotal == null && nullToAbsent
          ? const Value.absent()
          : Value(sugarTotal),
      sodiumTotal: sodiumTotal == null && nullToAbsent
          ? const Value.absent()
          : Value(sodiumTotal),
      cholesterolTotal: cholesterolTotal == null && nullToAbsent
          ? const Value.absent()
          : Value(cholesterolTotal),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      id: Value(id),
      planId: Value(planId),
      templateId: templateId == null && nullToAbsent
          ? const Value.absent()
          : Value(templateId),
      mealType: Value(mealType),
      title: Value(title),
      plannedQuantity: plannedQuantity == null && nullToAbsent
          ? const Value.absent()
          : Value(plannedQuantity),
      plannedUnit: plannedUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(plannedUnit),
      status: Value(status),
      consumedEntryId: consumedEntryId == null && nullToAbsent
          ? const Value.absent()
          : Value(consumedEntryId),
      sortOrder: Value(sortOrder),
    );
  }

  factory MealPlanItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MealPlanItemRow(
      referenceAmount: serializer.fromJson<double?>(json['referenceAmount']),
      referenceUnit: $MealPlanItemsTable.$converterreferenceUnitn.fromJson(
        serializer.fromJson<String?>(json['referenceUnit']),
      ),
      servingSizeGrams: serializer.fromJson<double?>(json['servingSizeGrams']),
      calories: serializer.fromJson<double?>(json['calories']),
      protein: serializer.fromJson<double?>(json['protein']),
      carbs: serializer.fromJson<double?>(json['carbs']),
      fat: serializer.fromJson<double?>(json['fat']),
      fiber: serializer.fromJson<double?>(json['fiber']),
      sugar: serializer.fromJson<double?>(json['sugar']),
      sodium: serializer.fromJson<double?>(json['sodium']),
      cholesterol: serializer.fromJson<double?>(json['cholesterol']),
      caloriesTotal: serializer.fromJson<double?>(json['caloriesTotal']),
      proteinTotal: serializer.fromJson<double?>(json['proteinTotal']),
      carbsTotal: serializer.fromJson<double?>(json['carbsTotal']),
      fatTotal: serializer.fromJson<double?>(json['fatTotal']),
      fiberTotal: serializer.fromJson<double?>(json['fiberTotal']),
      sugarTotal: serializer.fromJson<double?>(json['sugarTotal']),
      sodiumTotal: serializer.fromJson<double?>(json['sodiumTotal']),
      cholesterolTotal: serializer.fromJson<double?>(json['cholesterolTotal']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      id: serializer.fromJson<int>(json['id']),
      planId: serializer.fromJson<int>(json['planId']),
      templateId: serializer.fromJson<int?>(json['templateId']),
      mealType: $MealPlanItemsTable.$convertermealType.fromJson(
        serializer.fromJson<String>(json['mealType']),
      ),
      title: serializer.fromJson<String>(json['title']),
      plannedQuantity: serializer.fromJson<double?>(json['plannedQuantity']),
      plannedUnit: $MealPlanItemsTable.$converterplannedUnitn.fromJson(
        serializer.fromJson<String?>(json['plannedUnit']),
      ),
      status: $MealPlanItemsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      consumedEntryId: serializer.fromJson<int?>(json['consumedEntryId']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'referenceAmount': serializer.toJson<double?>(referenceAmount),
      'referenceUnit': serializer.toJson<String?>(
        $MealPlanItemsTable.$converterreferenceUnitn.toJson(referenceUnit),
      ),
      'servingSizeGrams': serializer.toJson<double?>(servingSizeGrams),
      'calories': serializer.toJson<double?>(calories),
      'protein': serializer.toJson<double?>(protein),
      'carbs': serializer.toJson<double?>(carbs),
      'fat': serializer.toJson<double?>(fat),
      'fiber': serializer.toJson<double?>(fiber),
      'sugar': serializer.toJson<double?>(sugar),
      'sodium': serializer.toJson<double?>(sodium),
      'cholesterol': serializer.toJson<double?>(cholesterol),
      'caloriesTotal': serializer.toJson<double?>(caloriesTotal),
      'proteinTotal': serializer.toJson<double?>(proteinTotal),
      'carbsTotal': serializer.toJson<double?>(carbsTotal),
      'fatTotal': serializer.toJson<double?>(fatTotal),
      'fiberTotal': serializer.toJson<double?>(fiberTotal),
      'sugarTotal': serializer.toJson<double?>(sugarTotal),
      'sodiumTotal': serializer.toJson<double?>(sodiumTotal),
      'cholesterolTotal': serializer.toJson<double?>(cholesterolTotal),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'id': serializer.toJson<int>(id),
      'planId': serializer.toJson<int>(planId),
      'templateId': serializer.toJson<int?>(templateId),
      'mealType': serializer.toJson<String>(
        $MealPlanItemsTable.$convertermealType.toJson(mealType),
      ),
      'title': serializer.toJson<String>(title),
      'plannedQuantity': serializer.toJson<double?>(plannedQuantity),
      'plannedUnit': serializer.toJson<String?>(
        $MealPlanItemsTable.$converterplannedUnitn.toJson(plannedUnit),
      ),
      'status': serializer.toJson<String>(
        $MealPlanItemsTable.$converterstatus.toJson(status),
      ),
      'consumedEntryId': serializer.toJson<int?>(consumedEntryId),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  MealPlanItemRow copyWith({
    Value<double?> referenceAmount = const Value.absent(),
    Value<NutritionUnit?> referenceUnit = const Value.absent(),
    Value<double?> servingSizeGrams = const Value.absent(),
    Value<double?> calories = const Value.absent(),
    Value<double?> protein = const Value.absent(),
    Value<double?> carbs = const Value.absent(),
    Value<double?> fat = const Value.absent(),
    Value<double?> fiber = const Value.absent(),
    Value<double?> sugar = const Value.absent(),
    Value<double?> sodium = const Value.absent(),
    Value<double?> cholesterol = const Value.absent(),
    Value<double?> caloriesTotal = const Value.absent(),
    Value<double?> proteinTotal = const Value.absent(),
    Value<double?> carbsTotal = const Value.absent(),
    Value<double?> fatTotal = const Value.absent(),
    Value<double?> fiberTotal = const Value.absent(),
    Value<double?> sugarTotal = const Value.absent(),
    Value<double?> sodiumTotal = const Value.absent(),
    Value<double?> cholesterolTotal = const Value.absent(),
    int? createdAt,
    int? updatedAt,
    int? id,
    int? planId,
    Value<int?> templateId = const Value.absent(),
    MealType? mealType,
    String? title,
    Value<double?> plannedQuantity = const Value.absent(),
    Value<NutritionUnit?> plannedUnit = const Value.absent(),
    MealPlanItemStatus? status,
    Value<int?> consumedEntryId = const Value.absent(),
    int? sortOrder,
  }) => MealPlanItemRow(
    referenceAmount: referenceAmount.present
        ? referenceAmount.value
        : this.referenceAmount,
    referenceUnit: referenceUnit.present
        ? referenceUnit.value
        : this.referenceUnit,
    servingSizeGrams: servingSizeGrams.present
        ? servingSizeGrams.value
        : this.servingSizeGrams,
    calories: calories.present ? calories.value : this.calories,
    protein: protein.present ? protein.value : this.protein,
    carbs: carbs.present ? carbs.value : this.carbs,
    fat: fat.present ? fat.value : this.fat,
    fiber: fiber.present ? fiber.value : this.fiber,
    sugar: sugar.present ? sugar.value : this.sugar,
    sodium: sodium.present ? sodium.value : this.sodium,
    cholesterol: cholesterol.present ? cholesterol.value : this.cholesterol,
    caloriesTotal: caloriesTotal.present
        ? caloriesTotal.value
        : this.caloriesTotal,
    proteinTotal: proteinTotal.present ? proteinTotal.value : this.proteinTotal,
    carbsTotal: carbsTotal.present ? carbsTotal.value : this.carbsTotal,
    fatTotal: fatTotal.present ? fatTotal.value : this.fatTotal,
    fiberTotal: fiberTotal.present ? fiberTotal.value : this.fiberTotal,
    sugarTotal: sugarTotal.present ? sugarTotal.value : this.sugarTotal,
    sodiumTotal: sodiumTotal.present ? sodiumTotal.value : this.sodiumTotal,
    cholesterolTotal: cholesterolTotal.present
        ? cholesterolTotal.value
        : this.cholesterolTotal,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    id: id ?? this.id,
    planId: planId ?? this.planId,
    templateId: templateId.present ? templateId.value : this.templateId,
    mealType: mealType ?? this.mealType,
    title: title ?? this.title,
    plannedQuantity: plannedQuantity.present
        ? plannedQuantity.value
        : this.plannedQuantity,
    plannedUnit: plannedUnit.present ? plannedUnit.value : this.plannedUnit,
    status: status ?? this.status,
    consumedEntryId: consumedEntryId.present
        ? consumedEntryId.value
        : this.consumedEntryId,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  MealPlanItemRow copyWithCompanion(MealPlanItemsCompanion data) {
    return MealPlanItemRow(
      referenceAmount: data.referenceAmount.present
          ? data.referenceAmount.value
          : this.referenceAmount,
      referenceUnit: data.referenceUnit.present
          ? data.referenceUnit.value
          : this.referenceUnit,
      servingSizeGrams: data.servingSizeGrams.present
          ? data.servingSizeGrams.value
          : this.servingSizeGrams,
      calories: data.calories.present ? data.calories.value : this.calories,
      protein: data.protein.present ? data.protein.value : this.protein,
      carbs: data.carbs.present ? data.carbs.value : this.carbs,
      fat: data.fat.present ? data.fat.value : this.fat,
      fiber: data.fiber.present ? data.fiber.value : this.fiber,
      sugar: data.sugar.present ? data.sugar.value : this.sugar,
      sodium: data.sodium.present ? data.sodium.value : this.sodium,
      cholesterol: data.cholesterol.present
          ? data.cholesterol.value
          : this.cholesterol,
      caloriesTotal: data.caloriesTotal.present
          ? data.caloriesTotal.value
          : this.caloriesTotal,
      proteinTotal: data.proteinTotal.present
          ? data.proteinTotal.value
          : this.proteinTotal,
      carbsTotal: data.carbsTotal.present
          ? data.carbsTotal.value
          : this.carbsTotal,
      fatTotal: data.fatTotal.present ? data.fatTotal.value : this.fatTotal,
      fiberTotal: data.fiberTotal.present
          ? data.fiberTotal.value
          : this.fiberTotal,
      sugarTotal: data.sugarTotal.present
          ? data.sugarTotal.value
          : this.sugarTotal,
      sodiumTotal: data.sodiumTotal.present
          ? data.sodiumTotal.value
          : this.sodiumTotal,
      cholesterolTotal: data.cholesterolTotal.present
          ? data.cholesterolTotal.value
          : this.cholesterolTotal,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      id: data.id.present ? data.id.value : this.id,
      planId: data.planId.present ? data.planId.value : this.planId,
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      mealType: data.mealType.present ? data.mealType.value : this.mealType,
      title: data.title.present ? data.title.value : this.title,
      plannedQuantity: data.plannedQuantity.present
          ? data.plannedQuantity.value
          : this.plannedQuantity,
      plannedUnit: data.plannedUnit.present
          ? data.plannedUnit.value
          : this.plannedUnit,
      status: data.status.present ? data.status.value : this.status,
      consumedEntryId: data.consumedEntryId.present
          ? data.consumedEntryId.value
          : this.consumedEntryId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MealPlanItemRow(')
          ..write('referenceAmount: $referenceAmount, ')
          ..write('referenceUnit: $referenceUnit, ')
          ..write('servingSizeGrams: $servingSizeGrams, ')
          ..write('calories: $calories, ')
          ..write('protein: $protein, ')
          ..write('carbs: $carbs, ')
          ..write('fat: $fat, ')
          ..write('fiber: $fiber, ')
          ..write('sugar: $sugar, ')
          ..write('sodium: $sodium, ')
          ..write('cholesterol: $cholesterol, ')
          ..write('caloriesTotal: $caloriesTotal, ')
          ..write('proteinTotal: $proteinTotal, ')
          ..write('carbsTotal: $carbsTotal, ')
          ..write('fatTotal: $fatTotal, ')
          ..write('fiberTotal: $fiberTotal, ')
          ..write('sugarTotal: $sugarTotal, ')
          ..write('sodiumTotal: $sodiumTotal, ')
          ..write('cholesterolTotal: $cholesterolTotal, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('planId: $planId, ')
          ..write('templateId: $templateId, ')
          ..write('mealType: $mealType, ')
          ..write('title: $title, ')
          ..write('plannedQuantity: $plannedQuantity, ')
          ..write('plannedUnit: $plannedUnit, ')
          ..write('status: $status, ')
          ..write('consumedEntryId: $consumedEntryId, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    referenceAmount,
    referenceUnit,
    servingSizeGrams,
    calories,
    protein,
    carbs,
    fat,
    fiber,
    sugar,
    sodium,
    cholesterol,
    caloriesTotal,
    proteinTotal,
    carbsTotal,
    fatTotal,
    fiberTotal,
    sugarTotal,
    sodiumTotal,
    cholesterolTotal,
    createdAt,
    updatedAt,
    id,
    planId,
    templateId,
    mealType,
    title,
    plannedQuantity,
    plannedUnit,
    status,
    consumedEntryId,
    sortOrder,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MealPlanItemRow &&
          other.referenceAmount == this.referenceAmount &&
          other.referenceUnit == this.referenceUnit &&
          other.servingSizeGrams == this.servingSizeGrams &&
          other.calories == this.calories &&
          other.protein == this.protein &&
          other.carbs == this.carbs &&
          other.fat == this.fat &&
          other.fiber == this.fiber &&
          other.sugar == this.sugar &&
          other.sodium == this.sodium &&
          other.cholesterol == this.cholesterol &&
          other.caloriesTotal == this.caloriesTotal &&
          other.proteinTotal == this.proteinTotal &&
          other.carbsTotal == this.carbsTotal &&
          other.fatTotal == this.fatTotal &&
          other.fiberTotal == this.fiberTotal &&
          other.sugarTotal == this.sugarTotal &&
          other.sodiumTotal == this.sodiumTotal &&
          other.cholesterolTotal == this.cholesterolTotal &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.id == this.id &&
          other.planId == this.planId &&
          other.templateId == this.templateId &&
          other.mealType == this.mealType &&
          other.title == this.title &&
          other.plannedQuantity == this.plannedQuantity &&
          other.plannedUnit == this.plannedUnit &&
          other.status == this.status &&
          other.consumedEntryId == this.consumedEntryId &&
          other.sortOrder == this.sortOrder);
}

class MealPlanItemsCompanion extends UpdateCompanion<MealPlanItemRow> {
  final Value<double?> referenceAmount;
  final Value<NutritionUnit?> referenceUnit;
  final Value<double?> servingSizeGrams;
  final Value<double?> calories;
  final Value<double?> protein;
  final Value<double?> carbs;
  final Value<double?> fat;
  final Value<double?> fiber;
  final Value<double?> sugar;
  final Value<double?> sodium;
  final Value<double?> cholesterol;
  final Value<double?> caloriesTotal;
  final Value<double?> proteinTotal;
  final Value<double?> carbsTotal;
  final Value<double?> fatTotal;
  final Value<double?> fiberTotal;
  final Value<double?> sugarTotal;
  final Value<double?> sodiumTotal;
  final Value<double?> cholesterolTotal;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> id;
  final Value<int> planId;
  final Value<int?> templateId;
  final Value<MealType> mealType;
  final Value<String> title;
  final Value<double?> plannedQuantity;
  final Value<NutritionUnit?> plannedUnit;
  final Value<MealPlanItemStatus> status;
  final Value<int?> consumedEntryId;
  final Value<int> sortOrder;
  const MealPlanItemsCompanion({
    this.referenceAmount = const Value.absent(),
    this.referenceUnit = const Value.absent(),
    this.servingSizeGrams = const Value.absent(),
    this.calories = const Value.absent(),
    this.protein = const Value.absent(),
    this.carbs = const Value.absent(),
    this.fat = const Value.absent(),
    this.fiber = const Value.absent(),
    this.sugar = const Value.absent(),
    this.sodium = const Value.absent(),
    this.cholesterol = const Value.absent(),
    this.caloriesTotal = const Value.absent(),
    this.proteinTotal = const Value.absent(),
    this.carbsTotal = const Value.absent(),
    this.fatTotal = const Value.absent(),
    this.fiberTotal = const Value.absent(),
    this.sugarTotal = const Value.absent(),
    this.sodiumTotal = const Value.absent(),
    this.cholesterolTotal = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.planId = const Value.absent(),
    this.templateId = const Value.absent(),
    this.mealType = const Value.absent(),
    this.title = const Value.absent(),
    this.plannedQuantity = const Value.absent(),
    this.plannedUnit = const Value.absent(),
    this.status = const Value.absent(),
    this.consumedEntryId = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  MealPlanItemsCompanion.insert({
    this.referenceAmount = const Value.absent(),
    this.referenceUnit = const Value.absent(),
    this.servingSizeGrams = const Value.absent(),
    this.calories = const Value.absent(),
    this.protein = const Value.absent(),
    this.carbs = const Value.absent(),
    this.fat = const Value.absent(),
    this.fiber = const Value.absent(),
    this.sugar = const Value.absent(),
    this.sodium = const Value.absent(),
    this.cholesterol = const Value.absent(),
    this.caloriesTotal = const Value.absent(),
    this.proteinTotal = const Value.absent(),
    this.carbsTotal = const Value.absent(),
    this.fatTotal = const Value.absent(),
    this.fiberTotal = const Value.absent(),
    this.sugarTotal = const Value.absent(),
    this.sodiumTotal = const Value.absent(),
    this.cholesterolTotal = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.id = const Value.absent(),
    required int planId,
    this.templateId = const Value.absent(),
    required MealType mealType,
    required String title,
    this.plannedQuantity = const Value.absent(),
    this.plannedUnit = const Value.absent(),
    this.status = const Value.absent(),
    this.consumedEntryId = const Value.absent(),
    this.sortOrder = const Value.absent(),
  }) : createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       planId = Value(planId),
       mealType = Value(mealType),
       title = Value(title);
  static Insertable<MealPlanItemRow> custom({
    Expression<double>? referenceAmount,
    Expression<String>? referenceUnit,
    Expression<double>? servingSizeGrams,
    Expression<double>? calories,
    Expression<double>? protein,
    Expression<double>? carbs,
    Expression<double>? fat,
    Expression<double>? fiber,
    Expression<double>? sugar,
    Expression<double>? sodium,
    Expression<double>? cholesterol,
    Expression<double>? caloriesTotal,
    Expression<double>? proteinTotal,
    Expression<double>? carbsTotal,
    Expression<double>? fatTotal,
    Expression<double>? fiberTotal,
    Expression<double>? sugarTotal,
    Expression<double>? sodiumTotal,
    Expression<double>? cholesterolTotal,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? id,
    Expression<int>? planId,
    Expression<int>? templateId,
    Expression<String>? mealType,
    Expression<String>? title,
    Expression<double>? plannedQuantity,
    Expression<String>? plannedUnit,
    Expression<String>? status,
    Expression<int>? consumedEntryId,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (referenceAmount != null) 'reference_amount': referenceAmount,
      if (referenceUnit != null) 'reference_unit': referenceUnit,
      if (servingSizeGrams != null) 'serving_size_grams': servingSizeGrams,
      if (calories != null) 'calories': calories,
      if (protein != null) 'protein': protein,
      if (carbs != null) 'carbs': carbs,
      if (fat != null) 'fat': fat,
      if (fiber != null) 'fiber': fiber,
      if (sugar != null) 'sugar': sugar,
      if (sodium != null) 'sodium': sodium,
      if (cholesterol != null) 'cholesterol': cholesterol,
      if (caloriesTotal != null) 'calories_total': caloriesTotal,
      if (proteinTotal != null) 'protein_total': proteinTotal,
      if (carbsTotal != null) 'carbs_total': carbsTotal,
      if (fatTotal != null) 'fat_total': fatTotal,
      if (fiberTotal != null) 'fiber_total': fiberTotal,
      if (sugarTotal != null) 'sugar_total': sugarTotal,
      if (sodiumTotal != null) 'sodium_total': sodiumTotal,
      if (cholesterolTotal != null) 'cholesterol_total': cholesterolTotal,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (id != null) 'id': id,
      if (planId != null) 'plan_id': planId,
      if (templateId != null) 'template_id': templateId,
      if (mealType != null) 'meal_type': mealType,
      if (title != null) 'title': title,
      if (plannedQuantity != null) 'planned_quantity': plannedQuantity,
      if (plannedUnit != null) 'planned_unit': plannedUnit,
      if (status != null) 'status': status,
      if (consumedEntryId != null) 'consumed_entry_id': consumedEntryId,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  MealPlanItemsCompanion copyWith({
    Value<double?>? referenceAmount,
    Value<NutritionUnit?>? referenceUnit,
    Value<double?>? servingSizeGrams,
    Value<double?>? calories,
    Value<double?>? protein,
    Value<double?>? carbs,
    Value<double?>? fat,
    Value<double?>? fiber,
    Value<double?>? sugar,
    Value<double?>? sodium,
    Value<double?>? cholesterol,
    Value<double?>? caloriesTotal,
    Value<double?>? proteinTotal,
    Value<double?>? carbsTotal,
    Value<double?>? fatTotal,
    Value<double?>? fiberTotal,
    Value<double?>? sugarTotal,
    Value<double?>? sodiumTotal,
    Value<double?>? cholesterolTotal,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? id,
    Value<int>? planId,
    Value<int?>? templateId,
    Value<MealType>? mealType,
    Value<String>? title,
    Value<double?>? plannedQuantity,
    Value<NutritionUnit?>? plannedUnit,
    Value<MealPlanItemStatus>? status,
    Value<int?>? consumedEntryId,
    Value<int>? sortOrder,
  }) {
    return MealPlanItemsCompanion(
      referenceAmount: referenceAmount ?? this.referenceAmount,
      referenceUnit: referenceUnit ?? this.referenceUnit,
      servingSizeGrams: servingSizeGrams ?? this.servingSizeGrams,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
      fiber: fiber ?? this.fiber,
      sugar: sugar ?? this.sugar,
      sodium: sodium ?? this.sodium,
      cholesterol: cholesterol ?? this.cholesterol,
      caloriesTotal: caloriesTotal ?? this.caloriesTotal,
      proteinTotal: proteinTotal ?? this.proteinTotal,
      carbsTotal: carbsTotal ?? this.carbsTotal,
      fatTotal: fatTotal ?? this.fatTotal,
      fiberTotal: fiberTotal ?? this.fiberTotal,
      sugarTotal: sugarTotal ?? this.sugarTotal,
      sodiumTotal: sodiumTotal ?? this.sodiumTotal,
      cholesterolTotal: cholesterolTotal ?? this.cholesterolTotal,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      id: id ?? this.id,
      planId: planId ?? this.planId,
      templateId: templateId ?? this.templateId,
      mealType: mealType ?? this.mealType,
      title: title ?? this.title,
      plannedQuantity: plannedQuantity ?? this.plannedQuantity,
      plannedUnit: plannedUnit ?? this.plannedUnit,
      status: status ?? this.status,
      consumedEntryId: consumedEntryId ?? this.consumedEntryId,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (referenceAmount.present) {
      map['reference_amount'] = Variable<double>(referenceAmount.value);
    }
    if (referenceUnit.present) {
      map['reference_unit'] = Variable<String>(
        $MealPlanItemsTable.$converterreferenceUnitn.toSql(referenceUnit.value),
      );
    }
    if (servingSizeGrams.present) {
      map['serving_size_grams'] = Variable<double>(servingSizeGrams.value);
    }
    if (calories.present) {
      map['calories'] = Variable<double>(calories.value);
    }
    if (protein.present) {
      map['protein'] = Variable<double>(protein.value);
    }
    if (carbs.present) {
      map['carbs'] = Variable<double>(carbs.value);
    }
    if (fat.present) {
      map['fat'] = Variable<double>(fat.value);
    }
    if (fiber.present) {
      map['fiber'] = Variable<double>(fiber.value);
    }
    if (sugar.present) {
      map['sugar'] = Variable<double>(sugar.value);
    }
    if (sodium.present) {
      map['sodium'] = Variable<double>(sodium.value);
    }
    if (cholesterol.present) {
      map['cholesterol'] = Variable<double>(cholesterol.value);
    }
    if (caloriesTotal.present) {
      map['calories_total'] = Variable<double>(caloriesTotal.value);
    }
    if (proteinTotal.present) {
      map['protein_total'] = Variable<double>(proteinTotal.value);
    }
    if (carbsTotal.present) {
      map['carbs_total'] = Variable<double>(carbsTotal.value);
    }
    if (fatTotal.present) {
      map['fat_total'] = Variable<double>(fatTotal.value);
    }
    if (fiberTotal.present) {
      map['fiber_total'] = Variable<double>(fiberTotal.value);
    }
    if (sugarTotal.present) {
      map['sugar_total'] = Variable<double>(sugarTotal.value);
    }
    if (sodiumTotal.present) {
      map['sodium_total'] = Variable<double>(sodiumTotal.value);
    }
    if (cholesterolTotal.present) {
      map['cholesterol_total'] = Variable<double>(cholesterolTotal.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (planId.present) {
      map['plan_id'] = Variable<int>(planId.value);
    }
    if (templateId.present) {
      map['template_id'] = Variable<int>(templateId.value);
    }
    if (mealType.present) {
      map['meal_type'] = Variable<String>(
        $MealPlanItemsTable.$convertermealType.toSql(mealType.value),
      );
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (plannedQuantity.present) {
      map['planned_quantity'] = Variable<double>(plannedQuantity.value);
    }
    if (plannedUnit.present) {
      map['planned_unit'] = Variable<String>(
        $MealPlanItemsTable.$converterplannedUnitn.toSql(plannedUnit.value),
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $MealPlanItemsTable.$converterstatus.toSql(status.value),
      );
    }
    if (consumedEntryId.present) {
      map['consumed_entry_id'] = Variable<int>(consumedEntryId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MealPlanItemsCompanion(')
          ..write('referenceAmount: $referenceAmount, ')
          ..write('referenceUnit: $referenceUnit, ')
          ..write('servingSizeGrams: $servingSizeGrams, ')
          ..write('calories: $calories, ')
          ..write('protein: $protein, ')
          ..write('carbs: $carbs, ')
          ..write('fat: $fat, ')
          ..write('fiber: $fiber, ')
          ..write('sugar: $sugar, ')
          ..write('sodium: $sodium, ')
          ..write('cholesterol: $cholesterol, ')
          ..write('caloriesTotal: $caloriesTotal, ')
          ..write('proteinTotal: $proteinTotal, ')
          ..write('carbsTotal: $carbsTotal, ')
          ..write('fatTotal: $fatTotal, ')
          ..write('fiberTotal: $fiberTotal, ')
          ..write('sugarTotal: $sugarTotal, ')
          ..write('sodiumTotal: $sodiumTotal, ')
          ..write('cholesterolTotal: $cholesterolTotal, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('planId: $planId, ')
          ..write('templateId: $templateId, ')
          ..write('mealType: $mealType, ')
          ..write('title: $title, ')
          ..write('plannedQuantity: $plannedQuantity, ')
          ..write('plannedUnit: $plannedUnit, ')
          ..write('status: $status, ')
          ..write('consumedEntryId: $consumedEntryId, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $HealthJournalEntriesTable extends HealthJournalEntries
    with TableInfo<$HealthJournalEntriesTable, HealthJournalEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HealthJournalEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _dayKeyMeta = const VerificationMeta('dayKey');
  @override
  late final GeneratedColumn<int> dayKey = GeneratedColumn<int>(
    'day_key',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _hungerMeta = const VerificationMeta('hunger');
  @override
  late final GeneratedColumn<int> hunger = GeneratedColumn<int>(
    'hunger',
    aliasedName,
    true,
    check: () => ComparableExpr(hunger).isBetweenValues(1, 5),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _energyMeta = const VerificationMeta('energy');
  @override
  late final GeneratedColumn<int> energy = GeneratedColumn<int>(
    'energy',
    aliasedName,
    true,
    check: () => ComparableExpr(energy).isBetweenValues(1, 5),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sleepQualityMeta = const VerificationMeta(
    'sleepQuality',
  );
  @override
  late final GeneratedColumn<int> sleepQuality = GeneratedColumn<int>(
    'sleep_quality',
    aliasedName,
    true,
    check: () => ComparableExpr(sleepQuality).isBetweenValues(1, 5),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _moodMeta = const VerificationMeta('mood');
  @override
  late final GeneratedColumn<int> mood = GeneratedColumn<int>(
    'mood',
    aliasedName,
    true,
    check: () => ComparableExpr(mood).isBetweenValues(1, 5),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sleepHoursMeta = const VerificationMeta(
    'sleepHours',
  );
  @override
  late final GeneratedColumn<double> sleepHours = GeneratedColumn<double>(
    'sleep_hours',
    aliasedName,
    true,
    check: () => ComparableExpr(sleepHours).isBetweenValues(0, 24),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    id,
    dayKey,
    hunger,
    energy,
    sleepQuality,
    mood,
    sleepHours,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'health_journal_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<HealthJournalEntryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('day_key')) {
      context.handle(
        _dayKeyMeta,
        dayKey.isAcceptableOrUnknown(data['day_key']!, _dayKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dayKeyMeta);
    }
    if (data.containsKey('hunger')) {
      context.handle(
        _hungerMeta,
        hunger.isAcceptableOrUnknown(data['hunger']!, _hungerMeta),
      );
    }
    if (data.containsKey('energy')) {
      context.handle(
        _energyMeta,
        energy.isAcceptableOrUnknown(data['energy']!, _energyMeta),
      );
    }
    if (data.containsKey('sleep_quality')) {
      context.handle(
        _sleepQualityMeta,
        sleepQuality.isAcceptableOrUnknown(
          data['sleep_quality']!,
          _sleepQualityMeta,
        ),
      );
    }
    if (data.containsKey('mood')) {
      context.handle(
        _moodMeta,
        mood.isAcceptableOrUnknown(data['mood']!, _moodMeta),
      );
    }
    if (data.containsKey('sleep_hours')) {
      context.handle(
        _sleepHoursMeta,
        sleepHours.isAcceptableOrUnknown(data['sleep_hours']!, _sleepHoursMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HealthJournalEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HealthJournalEntryRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      dayKey: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_key'],
      )!,
      hunger: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hunger'],
      ),
      energy: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}energy'],
      ),
      sleepQuality: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sleep_quality'],
      ),
      mood: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mood'],
      ),
      sleepHours: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sleep_hours'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $HealthJournalEntriesTable createAlias(String alias) {
    return $HealthJournalEntriesTable(attachedDatabase, alias);
  }
}

class HealthJournalEntryRow extends DataClass
    implements Insertable<HealthJournalEntryRow> {
  final int createdAt;
  final int updatedAt;
  final int id;
  final int dayKey;
  final int? hunger;
  final int? energy;
  final int? sleepQuality;
  final int? mood;
  final double? sleepHours;
  final String? notes;
  const HealthJournalEntryRow({
    required this.createdAt,
    required this.updatedAt,
    required this.id,
    required this.dayKey,
    this.hunger,
    this.energy,
    this.sleepQuality,
    this.mood,
    this.sleepHours,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['id'] = Variable<int>(id);
    map['day_key'] = Variable<int>(dayKey);
    if (!nullToAbsent || hunger != null) {
      map['hunger'] = Variable<int>(hunger);
    }
    if (!nullToAbsent || energy != null) {
      map['energy'] = Variable<int>(energy);
    }
    if (!nullToAbsent || sleepQuality != null) {
      map['sleep_quality'] = Variable<int>(sleepQuality);
    }
    if (!nullToAbsent || mood != null) {
      map['mood'] = Variable<int>(mood);
    }
    if (!nullToAbsent || sleepHours != null) {
      map['sleep_hours'] = Variable<double>(sleepHours);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  HealthJournalEntriesCompanion toCompanion(bool nullToAbsent) {
    return HealthJournalEntriesCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      id: Value(id),
      dayKey: Value(dayKey),
      hunger: hunger == null && nullToAbsent
          ? const Value.absent()
          : Value(hunger),
      energy: energy == null && nullToAbsent
          ? const Value.absent()
          : Value(energy),
      sleepQuality: sleepQuality == null && nullToAbsent
          ? const Value.absent()
          : Value(sleepQuality),
      mood: mood == null && nullToAbsent ? const Value.absent() : Value(mood),
      sleepHours: sleepHours == null && nullToAbsent
          ? const Value.absent()
          : Value(sleepHours),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory HealthJournalEntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HealthJournalEntryRow(
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      id: serializer.fromJson<int>(json['id']),
      dayKey: serializer.fromJson<int>(json['dayKey']),
      hunger: serializer.fromJson<int?>(json['hunger']),
      energy: serializer.fromJson<int?>(json['energy']),
      sleepQuality: serializer.fromJson<int?>(json['sleepQuality']),
      mood: serializer.fromJson<int?>(json['mood']),
      sleepHours: serializer.fromJson<double?>(json['sleepHours']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'id': serializer.toJson<int>(id),
      'dayKey': serializer.toJson<int>(dayKey),
      'hunger': serializer.toJson<int?>(hunger),
      'energy': serializer.toJson<int?>(energy),
      'sleepQuality': serializer.toJson<int?>(sleepQuality),
      'mood': serializer.toJson<int?>(mood),
      'sleepHours': serializer.toJson<double?>(sleepHours),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  HealthJournalEntryRow copyWith({
    int? createdAt,
    int? updatedAt,
    int? id,
    int? dayKey,
    Value<int?> hunger = const Value.absent(),
    Value<int?> energy = const Value.absent(),
    Value<int?> sleepQuality = const Value.absent(),
    Value<int?> mood = const Value.absent(),
    Value<double?> sleepHours = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => HealthJournalEntryRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    id: id ?? this.id,
    dayKey: dayKey ?? this.dayKey,
    hunger: hunger.present ? hunger.value : this.hunger,
    energy: energy.present ? energy.value : this.energy,
    sleepQuality: sleepQuality.present ? sleepQuality.value : this.sleepQuality,
    mood: mood.present ? mood.value : this.mood,
    sleepHours: sleepHours.present ? sleepHours.value : this.sleepHours,
    notes: notes.present ? notes.value : this.notes,
  );
  HealthJournalEntryRow copyWithCompanion(HealthJournalEntriesCompanion data) {
    return HealthJournalEntryRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      id: data.id.present ? data.id.value : this.id,
      dayKey: data.dayKey.present ? data.dayKey.value : this.dayKey,
      hunger: data.hunger.present ? data.hunger.value : this.hunger,
      energy: data.energy.present ? data.energy.value : this.energy,
      sleepQuality: data.sleepQuality.present
          ? data.sleepQuality.value
          : this.sleepQuality,
      mood: data.mood.present ? data.mood.value : this.mood,
      sleepHours: data.sleepHours.present
          ? data.sleepHours.value
          : this.sleepHours,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HealthJournalEntryRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('dayKey: $dayKey, ')
          ..write('hunger: $hunger, ')
          ..write('energy: $energy, ')
          ..write('sleepQuality: $sleepQuality, ')
          ..write('mood: $mood, ')
          ..write('sleepHours: $sleepHours, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdAt,
    updatedAt,
    id,
    dayKey,
    hunger,
    energy,
    sleepQuality,
    mood,
    sleepHours,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HealthJournalEntryRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.id == this.id &&
          other.dayKey == this.dayKey &&
          other.hunger == this.hunger &&
          other.energy == this.energy &&
          other.sleepQuality == this.sleepQuality &&
          other.mood == this.mood &&
          other.sleepHours == this.sleepHours &&
          other.notes == this.notes);
}

class HealthJournalEntriesCompanion
    extends UpdateCompanion<HealthJournalEntryRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> id;
  final Value<int> dayKey;
  final Value<int?> hunger;
  final Value<int?> energy;
  final Value<int?> sleepQuality;
  final Value<int?> mood;
  final Value<double?> sleepHours;
  final Value<String?> notes;
  const HealthJournalEntriesCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.dayKey = const Value.absent(),
    this.hunger = const Value.absent(),
    this.energy = const Value.absent(),
    this.sleepQuality = const Value.absent(),
    this.mood = const Value.absent(),
    this.sleepHours = const Value.absent(),
    this.notes = const Value.absent(),
  });
  HealthJournalEntriesCompanion.insert({
    required int createdAt,
    required int updatedAt,
    this.id = const Value.absent(),
    required int dayKey,
    this.hunger = const Value.absent(),
    this.energy = const Value.absent(),
    this.sleepQuality = const Value.absent(),
    this.mood = const Value.absent(),
    this.sleepHours = const Value.absent(),
    this.notes = const Value.absent(),
  }) : createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       dayKey = Value(dayKey);
  static Insertable<HealthJournalEntryRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? id,
    Expression<int>? dayKey,
    Expression<int>? hunger,
    Expression<int>? energy,
    Expression<int>? sleepQuality,
    Expression<int>? mood,
    Expression<double>? sleepHours,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (id != null) 'id': id,
      if (dayKey != null) 'day_key': dayKey,
      if (hunger != null) 'hunger': hunger,
      if (energy != null) 'energy': energy,
      if (sleepQuality != null) 'sleep_quality': sleepQuality,
      if (mood != null) 'mood': mood,
      if (sleepHours != null) 'sleep_hours': sleepHours,
      if (notes != null) 'notes': notes,
    });
  }

  HealthJournalEntriesCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? id,
    Value<int>? dayKey,
    Value<int?>? hunger,
    Value<int?>? energy,
    Value<int?>? sleepQuality,
    Value<int?>? mood,
    Value<double?>? sleepHours,
    Value<String?>? notes,
  }) {
    return HealthJournalEntriesCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      id: id ?? this.id,
      dayKey: dayKey ?? this.dayKey,
      hunger: hunger ?? this.hunger,
      energy: energy ?? this.energy,
      sleepQuality: sleepQuality ?? this.sleepQuality,
      mood: mood ?? this.mood,
      sleepHours: sleepHours ?? this.sleepHours,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (dayKey.present) {
      map['day_key'] = Variable<int>(dayKey.value);
    }
    if (hunger.present) {
      map['hunger'] = Variable<int>(hunger.value);
    }
    if (energy.present) {
      map['energy'] = Variable<int>(energy.value);
    }
    if (sleepQuality.present) {
      map['sleep_quality'] = Variable<int>(sleepQuality.value);
    }
    if (mood.present) {
      map['mood'] = Variable<int>(mood.value);
    }
    if (sleepHours.present) {
      map['sleep_hours'] = Variable<double>(sleepHours.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HealthJournalEntriesCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('dayKey: $dayKey, ')
          ..write('hunger: $hunger, ')
          ..write('energy: $energy, ')
          ..write('sleepQuality: $sleepQuality, ')
          ..write('mood: $mood, ')
          ..write('sleepHours: $sleepHours, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $FastingSessionsTable extends FastingSessions
    with TableInfo<$FastingSessionsTable, FastingSessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FastingSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _startUtcMeta = const VerificationMeta(
    'startUtc',
  );
  @override
  late final GeneratedColumn<int> startUtc = GeneratedColumn<int>(
    'start_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endUtcMeta = const VerificationMeta('endUtc');
  @override
  late final GeneratedColumn<int> endUtc = GeneratedColumn<int>(
    'end_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetMinutesMeta = const VerificationMeta(
    'targetMinutes',
  );
  @override
  late final GeneratedColumn<int> targetMinutes = GeneratedColumn<int>(
    'target_minutes',
    aliasedName,
    false,
    check: () => ComparableExpr(targetMinutes).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    id,
    startUtc,
    endUtc,
    targetMinutes,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fasting_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<FastingSessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('start_utc')) {
      context.handle(
        _startUtcMeta,
        startUtc.isAcceptableOrUnknown(data['start_utc']!, _startUtcMeta),
      );
    } else if (isInserting) {
      context.missing(_startUtcMeta);
    }
    if (data.containsKey('end_utc')) {
      context.handle(
        _endUtcMeta,
        endUtc.isAcceptableOrUnknown(data['end_utc']!, _endUtcMeta),
      );
    }
    if (data.containsKey('target_minutes')) {
      context.handle(
        _targetMinutesMeta,
        targetMinutes.isAcceptableOrUnknown(
          data['target_minutes']!,
          _targetMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetMinutesMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FastingSessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FastingSessionRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      startUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_utc'],
      )!,
      endUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_utc'],
      ),
      targetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_minutes'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $FastingSessionsTable createAlias(String alias) {
    return $FastingSessionsTable(attachedDatabase, alias);
  }
}

class FastingSessionRow extends DataClass
    implements Insertable<FastingSessionRow> {
  final int createdAt;
  final int updatedAt;
  final int id;
  final int startUtc;
  final int? endUtc;
  final int targetMinutes;
  final String? notes;
  const FastingSessionRow({
    required this.createdAt,
    required this.updatedAt,
    required this.id,
    required this.startUtc,
    this.endUtc,
    required this.targetMinutes,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['id'] = Variable<int>(id);
    map['start_utc'] = Variable<int>(startUtc);
    if (!nullToAbsent || endUtc != null) {
      map['end_utc'] = Variable<int>(endUtc);
    }
    map['target_minutes'] = Variable<int>(targetMinutes);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  FastingSessionsCompanion toCompanion(bool nullToAbsent) {
    return FastingSessionsCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      id: Value(id),
      startUtc: Value(startUtc),
      endUtc: endUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(endUtc),
      targetMinutes: Value(targetMinutes),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory FastingSessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FastingSessionRow(
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      id: serializer.fromJson<int>(json['id']),
      startUtc: serializer.fromJson<int>(json['startUtc']),
      endUtc: serializer.fromJson<int?>(json['endUtc']),
      targetMinutes: serializer.fromJson<int>(json['targetMinutes']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'id': serializer.toJson<int>(id),
      'startUtc': serializer.toJson<int>(startUtc),
      'endUtc': serializer.toJson<int?>(endUtc),
      'targetMinutes': serializer.toJson<int>(targetMinutes),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  FastingSessionRow copyWith({
    int? createdAt,
    int? updatedAt,
    int? id,
    int? startUtc,
    Value<int?> endUtc = const Value.absent(),
    int? targetMinutes,
    Value<String?> notes = const Value.absent(),
  }) => FastingSessionRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    id: id ?? this.id,
    startUtc: startUtc ?? this.startUtc,
    endUtc: endUtc.present ? endUtc.value : this.endUtc,
    targetMinutes: targetMinutes ?? this.targetMinutes,
    notes: notes.present ? notes.value : this.notes,
  );
  FastingSessionRow copyWithCompanion(FastingSessionsCompanion data) {
    return FastingSessionRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      id: data.id.present ? data.id.value : this.id,
      startUtc: data.startUtc.present ? data.startUtc.value : this.startUtc,
      endUtc: data.endUtc.present ? data.endUtc.value : this.endUtc,
      targetMinutes: data.targetMinutes.present
          ? data.targetMinutes.value
          : this.targetMinutes,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FastingSessionRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('startUtc: $startUtc, ')
          ..write('endUtc: $endUtc, ')
          ..write('targetMinutes: $targetMinutes, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdAt,
    updatedAt,
    id,
    startUtc,
    endUtc,
    targetMinutes,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FastingSessionRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.id == this.id &&
          other.startUtc == this.startUtc &&
          other.endUtc == this.endUtc &&
          other.targetMinutes == this.targetMinutes &&
          other.notes == this.notes);
}

class FastingSessionsCompanion extends UpdateCompanion<FastingSessionRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> id;
  final Value<int> startUtc;
  final Value<int?> endUtc;
  final Value<int> targetMinutes;
  final Value<String?> notes;
  const FastingSessionsCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.startUtc = const Value.absent(),
    this.endUtc = const Value.absent(),
    this.targetMinutes = const Value.absent(),
    this.notes = const Value.absent(),
  });
  FastingSessionsCompanion.insert({
    required int createdAt,
    required int updatedAt,
    this.id = const Value.absent(),
    required int startUtc,
    this.endUtc = const Value.absent(),
    required int targetMinutes,
    this.notes = const Value.absent(),
  }) : createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       startUtc = Value(startUtc),
       targetMinutes = Value(targetMinutes);
  static Insertable<FastingSessionRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? id,
    Expression<int>? startUtc,
    Expression<int>? endUtc,
    Expression<int>? targetMinutes,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (id != null) 'id': id,
      if (startUtc != null) 'start_utc': startUtc,
      if (endUtc != null) 'end_utc': endUtc,
      if (targetMinutes != null) 'target_minutes': targetMinutes,
      if (notes != null) 'notes': notes,
    });
  }

  FastingSessionsCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? id,
    Value<int>? startUtc,
    Value<int?>? endUtc,
    Value<int>? targetMinutes,
    Value<String?>? notes,
  }) {
    return FastingSessionsCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      id: id ?? this.id,
      startUtc: startUtc ?? this.startUtc,
      endUtc: endUtc ?? this.endUtc,
      targetMinutes: targetMinutes ?? this.targetMinutes,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (startUtc.present) {
      map['start_utc'] = Variable<int>(startUtc.value);
    }
    if (endUtc.present) {
      map['end_utc'] = Variable<int>(endUtc.value);
    }
    if (targetMinutes.present) {
      map['target_minutes'] = Variable<int>(targetMinutes.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FastingSessionsCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('startUtc: $startUtc, ')
          ..write('endUtc: $endUtc, ')
          ..write('targetMinutes: $targetMinutes, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $ShoppingListsTable extends ShoppingLists
    with TableInfo<$ShoppingListsTable, ShoppingListRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShoppingListsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceStartDayKeyMeta = const VerificationMeta(
    'sourceStartDayKey',
  );
  @override
  late final GeneratedColumn<int> sourceStartDayKey = GeneratedColumn<int>(
    'source_start_day_key',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceEndDayKeyMeta = const VerificationMeta(
    'sourceEndDayKey',
  );
  @override
  late final GeneratedColumn<int> sourceEndDayKey = GeneratedColumn<int>(
    'source_end_day_key',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    id,
    name,
    sourceStartDayKey,
    sourceEndDayKey,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shopping_lists';
  @override
  VerificationContext validateIntegrity(
    Insertable<ShoppingListRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('source_start_day_key')) {
      context.handle(
        _sourceStartDayKeyMeta,
        sourceStartDayKey.isAcceptableOrUnknown(
          data['source_start_day_key']!,
          _sourceStartDayKeyMeta,
        ),
      );
    }
    if (data.containsKey('source_end_day_key')) {
      context.handle(
        _sourceEndDayKeyMeta,
        sourceEndDayKey.isAcceptableOrUnknown(
          data['source_end_day_key']!,
          _sourceEndDayKeyMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ShoppingListRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShoppingListRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sourceStartDayKey: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_start_day_key'],
      ),
      sourceEndDayKey: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_end_day_key'],
      ),
    );
  }

  @override
  $ShoppingListsTable createAlias(String alias) {
    return $ShoppingListsTable(attachedDatabase, alias);
  }
}

class ShoppingListRow extends DataClass implements Insertable<ShoppingListRow> {
  final int createdAt;
  final int updatedAt;
  final int id;
  final String name;
  final int? sourceStartDayKey;
  final int? sourceEndDayKey;
  const ShoppingListRow({
    required this.createdAt,
    required this.updatedAt,
    required this.id,
    required this.name,
    this.sourceStartDayKey,
    this.sourceEndDayKey,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || sourceStartDayKey != null) {
      map['source_start_day_key'] = Variable<int>(sourceStartDayKey);
    }
    if (!nullToAbsent || sourceEndDayKey != null) {
      map['source_end_day_key'] = Variable<int>(sourceEndDayKey);
    }
    return map;
  }

  ShoppingListsCompanion toCompanion(bool nullToAbsent) {
    return ShoppingListsCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      id: Value(id),
      name: Value(name),
      sourceStartDayKey: sourceStartDayKey == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceStartDayKey),
      sourceEndDayKey: sourceEndDayKey == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceEndDayKey),
    );
  }

  factory ShoppingListRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShoppingListRow(
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      sourceStartDayKey: serializer.fromJson<int?>(json['sourceStartDayKey']),
      sourceEndDayKey: serializer.fromJson<int?>(json['sourceEndDayKey']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'sourceStartDayKey': serializer.toJson<int?>(sourceStartDayKey),
      'sourceEndDayKey': serializer.toJson<int?>(sourceEndDayKey),
    };
  }

  ShoppingListRow copyWith({
    int? createdAt,
    int? updatedAt,
    int? id,
    String? name,
    Value<int?> sourceStartDayKey = const Value.absent(),
    Value<int?> sourceEndDayKey = const Value.absent(),
  }) => ShoppingListRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    id: id ?? this.id,
    name: name ?? this.name,
    sourceStartDayKey: sourceStartDayKey.present
        ? sourceStartDayKey.value
        : this.sourceStartDayKey,
    sourceEndDayKey: sourceEndDayKey.present
        ? sourceEndDayKey.value
        : this.sourceEndDayKey,
  );
  ShoppingListRow copyWithCompanion(ShoppingListsCompanion data) {
    return ShoppingListRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      sourceStartDayKey: data.sourceStartDayKey.present
          ? data.sourceStartDayKey.value
          : this.sourceStartDayKey,
      sourceEndDayKey: data.sourceEndDayKey.present
          ? data.sourceEndDayKey.value
          : this.sourceEndDayKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShoppingListRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sourceStartDayKey: $sourceStartDayKey, ')
          ..write('sourceEndDayKey: $sourceEndDayKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdAt,
    updatedAt,
    id,
    name,
    sourceStartDayKey,
    sourceEndDayKey,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShoppingListRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.id == this.id &&
          other.name == this.name &&
          other.sourceStartDayKey == this.sourceStartDayKey &&
          other.sourceEndDayKey == this.sourceEndDayKey);
}

class ShoppingListsCompanion extends UpdateCompanion<ShoppingListRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> id;
  final Value<String> name;
  final Value<int?> sourceStartDayKey;
  final Value<int?> sourceEndDayKey;
  const ShoppingListsCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.sourceStartDayKey = const Value.absent(),
    this.sourceEndDayKey = const Value.absent(),
  });
  ShoppingListsCompanion.insert({
    required int createdAt,
    required int updatedAt,
    this.id = const Value.absent(),
    required String name,
    this.sourceStartDayKey = const Value.absent(),
    this.sourceEndDayKey = const Value.absent(),
  }) : createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       name = Value(name);
  static Insertable<ShoppingListRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? sourceStartDayKey,
    Expression<int>? sourceEndDayKey,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (sourceStartDayKey != null) 'source_start_day_key': sourceStartDayKey,
      if (sourceEndDayKey != null) 'source_end_day_key': sourceEndDayKey,
    });
  }

  ShoppingListsCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? id,
    Value<String>? name,
    Value<int?>? sourceStartDayKey,
    Value<int?>? sourceEndDayKey,
  }) {
    return ShoppingListsCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      id: id ?? this.id,
      name: name ?? this.name,
      sourceStartDayKey: sourceStartDayKey ?? this.sourceStartDayKey,
      sourceEndDayKey: sourceEndDayKey ?? this.sourceEndDayKey,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sourceStartDayKey.present) {
      map['source_start_day_key'] = Variable<int>(sourceStartDayKey.value);
    }
    if (sourceEndDayKey.present) {
      map['source_end_day_key'] = Variable<int>(sourceEndDayKey.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShoppingListsCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sourceStartDayKey: $sourceStartDayKey, ')
          ..write('sourceEndDayKey: $sourceEndDayKey')
          ..write(')'))
        .toString();
  }
}

class $ShoppingListItemsTable extends ShoppingListItems
    with TableInfo<$ShoppingListItemsTable, ShoppingListItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShoppingListItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _listIdMeta = const VerificationMeta('listId');
  @override
  late final GeneratedColumn<int> listId = GeneratedColumn<int>(
    'list_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES shopping_lists (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    true,
    check: () => ComparableExpr(quantity).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryLabelMeta = const VerificationMeta(
    'categoryLabel',
  );
  @override
  late final GeneratedColumn<String> categoryLabel = GeneratedColumn<String>(
    'category_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _purchasedMeta = const VerificationMeta(
    'purchased',
  );
  @override
  late final GeneratedColumn<bool> purchased = GeneratedColumn<bool>(
    'purchased',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("purchased" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sourceTemplateIdMeta = const VerificationMeta(
    'sourceTemplateId',
  );
  @override
  late final GeneratedColumn<int> sourceTemplateId = GeneratedColumn<int>(
    'source_template_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES food_templates (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    id,
    listId,
    name,
    quantity,
    unit,
    categoryLabel,
    purchased,
    sourceTemplateId,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shopping_list_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<ShoppingListItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('list_id')) {
      context.handle(
        _listIdMeta,
        listId.isAcceptableOrUnknown(data['list_id']!, _listIdMeta),
      );
    } else if (isInserting) {
      context.missing(_listIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('category_label')) {
      context.handle(
        _categoryLabelMeta,
        categoryLabel.isAcceptableOrUnknown(
          data['category_label']!,
          _categoryLabelMeta,
        ),
      );
    }
    if (data.containsKey('purchased')) {
      context.handle(
        _purchasedMeta,
        purchased.isAcceptableOrUnknown(data['purchased']!, _purchasedMeta),
      );
    }
    if (data.containsKey('source_template_id')) {
      context.handle(
        _sourceTemplateIdMeta,
        sourceTemplateId.isAcceptableOrUnknown(
          data['source_template_id']!,
          _sourceTemplateIdMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ShoppingListItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShoppingListItemRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      listId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}list_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity'],
      ),
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      ),
      categoryLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_label'],
      ),
      purchased: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}purchased'],
      )!,
      sourceTemplateId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_template_id'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $ShoppingListItemsTable createAlias(String alias) {
    return $ShoppingListItemsTable(attachedDatabase, alias);
  }
}

class ShoppingListItemRow extends DataClass
    implements Insertable<ShoppingListItemRow> {
  final int createdAt;
  final int updatedAt;
  final int id;
  final int listId;
  final String name;
  final double? quantity;
  final String? unit;
  final String? categoryLabel;
  final bool purchased;
  final int? sourceTemplateId;
  final int sortOrder;
  const ShoppingListItemRow({
    required this.createdAt,
    required this.updatedAt,
    required this.id,
    required this.listId,
    required this.name,
    this.quantity,
    this.unit,
    this.categoryLabel,
    required this.purchased,
    this.sourceTemplateId,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['id'] = Variable<int>(id);
    map['list_id'] = Variable<int>(listId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || quantity != null) {
      map['quantity'] = Variable<double>(quantity);
    }
    if (!nullToAbsent || unit != null) {
      map['unit'] = Variable<String>(unit);
    }
    if (!nullToAbsent || categoryLabel != null) {
      map['category_label'] = Variable<String>(categoryLabel);
    }
    map['purchased'] = Variable<bool>(purchased);
    if (!nullToAbsent || sourceTemplateId != null) {
      map['source_template_id'] = Variable<int>(sourceTemplateId);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  ShoppingListItemsCompanion toCompanion(bool nullToAbsent) {
    return ShoppingListItemsCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      id: Value(id),
      listId: Value(listId),
      name: Value(name),
      quantity: quantity == null && nullToAbsent
          ? const Value.absent()
          : Value(quantity),
      unit: unit == null && nullToAbsent ? const Value.absent() : Value(unit),
      categoryLabel: categoryLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryLabel),
      purchased: Value(purchased),
      sourceTemplateId: sourceTemplateId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceTemplateId),
      sortOrder: Value(sortOrder),
    );
  }

  factory ShoppingListItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShoppingListItemRow(
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      id: serializer.fromJson<int>(json['id']),
      listId: serializer.fromJson<int>(json['listId']),
      name: serializer.fromJson<String>(json['name']),
      quantity: serializer.fromJson<double?>(json['quantity']),
      unit: serializer.fromJson<String?>(json['unit']),
      categoryLabel: serializer.fromJson<String?>(json['categoryLabel']),
      purchased: serializer.fromJson<bool>(json['purchased']),
      sourceTemplateId: serializer.fromJson<int?>(json['sourceTemplateId']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'id': serializer.toJson<int>(id),
      'listId': serializer.toJson<int>(listId),
      'name': serializer.toJson<String>(name),
      'quantity': serializer.toJson<double?>(quantity),
      'unit': serializer.toJson<String?>(unit),
      'categoryLabel': serializer.toJson<String?>(categoryLabel),
      'purchased': serializer.toJson<bool>(purchased),
      'sourceTemplateId': serializer.toJson<int?>(sourceTemplateId),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  ShoppingListItemRow copyWith({
    int? createdAt,
    int? updatedAt,
    int? id,
    int? listId,
    String? name,
    Value<double?> quantity = const Value.absent(),
    Value<String?> unit = const Value.absent(),
    Value<String?> categoryLabel = const Value.absent(),
    bool? purchased,
    Value<int?> sourceTemplateId = const Value.absent(),
    int? sortOrder,
  }) => ShoppingListItemRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    id: id ?? this.id,
    listId: listId ?? this.listId,
    name: name ?? this.name,
    quantity: quantity.present ? quantity.value : this.quantity,
    unit: unit.present ? unit.value : this.unit,
    categoryLabel: categoryLabel.present
        ? categoryLabel.value
        : this.categoryLabel,
    purchased: purchased ?? this.purchased,
    sourceTemplateId: sourceTemplateId.present
        ? sourceTemplateId.value
        : this.sourceTemplateId,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  ShoppingListItemRow copyWithCompanion(ShoppingListItemsCompanion data) {
    return ShoppingListItemRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      id: data.id.present ? data.id.value : this.id,
      listId: data.listId.present ? data.listId.value : this.listId,
      name: data.name.present ? data.name.value : this.name,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      unit: data.unit.present ? data.unit.value : this.unit,
      categoryLabel: data.categoryLabel.present
          ? data.categoryLabel.value
          : this.categoryLabel,
      purchased: data.purchased.present ? data.purchased.value : this.purchased,
      sourceTemplateId: data.sourceTemplateId.present
          ? data.sourceTemplateId.value
          : this.sourceTemplateId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShoppingListItemRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('listId: $listId, ')
          ..write('name: $name, ')
          ..write('quantity: $quantity, ')
          ..write('unit: $unit, ')
          ..write('categoryLabel: $categoryLabel, ')
          ..write('purchased: $purchased, ')
          ..write('sourceTemplateId: $sourceTemplateId, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdAt,
    updatedAt,
    id,
    listId,
    name,
    quantity,
    unit,
    categoryLabel,
    purchased,
    sourceTemplateId,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShoppingListItemRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.id == this.id &&
          other.listId == this.listId &&
          other.name == this.name &&
          other.quantity == this.quantity &&
          other.unit == this.unit &&
          other.categoryLabel == this.categoryLabel &&
          other.purchased == this.purchased &&
          other.sourceTemplateId == this.sourceTemplateId &&
          other.sortOrder == this.sortOrder);
}

class ShoppingListItemsCompanion extends UpdateCompanion<ShoppingListItemRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> id;
  final Value<int> listId;
  final Value<String> name;
  final Value<double?> quantity;
  final Value<String?> unit;
  final Value<String?> categoryLabel;
  final Value<bool> purchased;
  final Value<int?> sourceTemplateId;
  final Value<int> sortOrder;
  const ShoppingListItemsCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.listId = const Value.absent(),
    this.name = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unit = const Value.absent(),
    this.categoryLabel = const Value.absent(),
    this.purchased = const Value.absent(),
    this.sourceTemplateId = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  ShoppingListItemsCompanion.insert({
    required int createdAt,
    required int updatedAt,
    this.id = const Value.absent(),
    required int listId,
    required String name,
    this.quantity = const Value.absent(),
    this.unit = const Value.absent(),
    this.categoryLabel = const Value.absent(),
    this.purchased = const Value.absent(),
    this.sourceTemplateId = const Value.absent(),
    this.sortOrder = const Value.absent(),
  }) : createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       listId = Value(listId),
       name = Value(name);
  static Insertable<ShoppingListItemRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? id,
    Expression<int>? listId,
    Expression<String>? name,
    Expression<double>? quantity,
    Expression<String>? unit,
    Expression<String>? categoryLabel,
    Expression<bool>? purchased,
    Expression<int>? sourceTemplateId,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (id != null) 'id': id,
      if (listId != null) 'list_id': listId,
      if (name != null) 'name': name,
      if (quantity != null) 'quantity': quantity,
      if (unit != null) 'unit': unit,
      if (categoryLabel != null) 'category_label': categoryLabel,
      if (purchased != null) 'purchased': purchased,
      if (sourceTemplateId != null) 'source_template_id': sourceTemplateId,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  ShoppingListItemsCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? id,
    Value<int>? listId,
    Value<String>? name,
    Value<double?>? quantity,
    Value<String?>? unit,
    Value<String?>? categoryLabel,
    Value<bool>? purchased,
    Value<int?>? sourceTemplateId,
    Value<int>? sortOrder,
  }) {
    return ShoppingListItemsCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      id: id ?? this.id,
      listId: listId ?? this.listId,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      categoryLabel: categoryLabel ?? this.categoryLabel,
      purchased: purchased ?? this.purchased,
      sourceTemplateId: sourceTemplateId ?? this.sourceTemplateId,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (listId.present) {
      map['list_id'] = Variable<int>(listId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (categoryLabel.present) {
      map['category_label'] = Variable<String>(categoryLabel.value);
    }
    if (purchased.present) {
      map['purchased'] = Variable<bool>(purchased.value);
    }
    if (sourceTemplateId.present) {
      map['source_template_id'] = Variable<int>(sourceTemplateId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShoppingListItemsCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('listId: $listId, ')
          ..write('name: $name, ')
          ..write('quantity: $quantity, ')
          ..write('unit: $unit, ')
          ..write('categoryLabel: $categoryLabel, ')
          ..write('purchased: $purchased, ')
          ..write('sourceTemplateId: $sourceTemplateId, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $FoodTemplatesTable foodTemplates = $FoodTemplatesTable(this);
  late final $FoodTemplateIngredientsTable foodTemplateIngredients =
      $FoodTemplateIngredientsTable(this);
  late final $FoodEntriesTable foodEntries = $FoodEntriesTable(this);
  late final $DailyNutritionGoalsTable dailyNutritionGoals =
      $DailyNutritionGoalsTable(this);
  late final $WaterLogsTable waterLogs = $WaterLogsTable(this);
  late final $DailyStepsTable dailySteps = $DailyStepsTable(this);
  late final $StepEntriesTable stepEntries = $StepEntriesTable(this);
  late final $WeightLogsTable weightLogs = $WeightLogsTable(this);
  late final $BodyMeasurementsTable bodyMeasurements = $BodyMeasurementsTable(
    this,
  );
  late final $UserNutritionProfileTable userNutritionProfile =
      $UserNutritionProfileTable(this);
  late final $RemindersTable reminders = $RemindersTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $MealPlansTable mealPlans = $MealPlansTable(this);
  late final $MealPlanItemsTable mealPlanItems = $MealPlanItemsTable(this);
  late final $HealthJournalEntriesTable healthJournalEntries =
      $HealthJournalEntriesTable(this);
  late final $FastingSessionsTable fastingSessions = $FastingSessionsTable(
    this,
  );
  late final $ShoppingListsTable shoppingLists = $ShoppingListsTable(this);
  late final $ShoppingListItemsTable shoppingListItems =
      $ShoppingListItemsTable(this);
  late final Index idxCategoriesSortOrder = Index(
    'idx_categories_sort_order',
    'CREATE INDEX idx_categories_sort_order ON categories (sort_order)',
  );
  late final Index idxFoodTemplatesTitle = Index(
    'idx_food_templates_title',
    'CREATE INDEX idx_food_templates_title ON food_templates (title)',
  );
  late final Index idxFoodTemplatesFavorite = Index(
    'idx_food_templates_favorite',
    'CREATE INDEX idx_food_templates_favorite ON food_templates (is_favorite)',
  );
  late final Index idxFoodTemplatesCategory = Index(
    'idx_food_templates_category',
    'CREATE INDEX idx_food_templates_category ON food_templates (category_id)',
  );
  late final Index idxTemplateIngredientsTemplate = Index(
    'idx_template_ingredients_template',
    'CREATE INDEX idx_template_ingredients_template ON food_template_ingredients (template_id)',
  );
  late final Index idxFoodEntriesDayMeal = Index(
    'idx_food_entries_day_meal',
    'CREATE INDEX idx_food_entries_day_meal ON food_entries (day_key, meal_type)',
  );
  late final Index idxFoodEntriesCategory = Index(
    'idx_food_entries_category',
    'CREATE INDEX idx_food_entries_category ON food_entries (category_id)',
  );
  late final Index idxFoodEntriesTemplate = Index(
    'idx_food_entries_template',
    'CREATE INDEX idx_food_entries_template ON food_entries (template_id)',
  );
  late final Index idxFoodEntriesTitle = Index(
    'idx_food_entries_title',
    'CREATE INDEX idx_food_entries_title ON food_entries (title)',
  );
  late final Index idxWaterLogsDay = Index(
    'idx_water_logs_day',
    'CREATE INDEX idx_water_logs_day ON water_logs (day_key)',
  );
  late final Index idxStepEntriesDay = Index(
    'idx_step_entries_day',
    'CREATE INDEX idx_step_entries_day ON step_entries (day_key)',
  );
  late final Index idxWeightLogsDay = Index(
    'idx_weight_logs_day',
    'CREATE INDEX idx_weight_logs_day ON weight_logs (day_key)',
  );
  late final Index idxBodyMeasurementsTypeDay = Index(
    'idx_body_measurements_type_day',
    'CREATE INDEX idx_body_measurements_type_day ON body_measurements (type_key, day_key)',
  );
  late final Index idxBodyMeasurementsDay = Index(
    'idx_body_measurements_day',
    'CREATE INDEX idx_body_measurements_day ON body_measurements (day_key)',
  );
  late final Index idxRemindersEnabled = Index(
    'idx_reminders_enabled',
    'CREATE INDEX idx_reminders_enabled ON notifications (enabled)',
  );
  late final Index idxMealPlanItemsPlan = Index(
    'idx_meal_plan_items_plan',
    'CREATE INDEX idx_meal_plan_items_plan ON meal_plan_items (plan_id)',
  );
  late final Index idxMealPlanItemsTemplate = Index(
    'idx_meal_plan_items_template',
    'CREATE INDEX idx_meal_plan_items_template ON meal_plan_items (template_id)',
  );
  late final Index idxFastingSessionsStart = Index(
    'idx_fasting_sessions_start',
    'CREATE INDEX idx_fasting_sessions_start ON fasting_sessions (start_utc)',
  );
  late final Index idxFastingSingleActive = Index(
    'idx_fasting_single_active',
    'CREATE UNIQUE INDEX idx_fasting_single_active ON fasting_sessions ((end_utc IS NULL)) WHERE end_utc IS NULL',
  );
  late final Index idxShoppingItemsListPurchased = Index(
    'idx_shopping_items_list_purchased',
    'CREATE INDEX idx_shopping_items_list_purchased ON shopping_list_items (list_id, purchased)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    categories,
    foodTemplates,
    foodTemplateIngredients,
    foodEntries,
    dailyNutritionGoals,
    waterLogs,
    dailySteps,
    stepEntries,
    weightLogs,
    bodyMeasurements,
    userNutritionProfile,
    reminders,
    appSettings,
    mealPlans,
    mealPlanItems,
    healthJournalEntries,
    fastingSessions,
    shoppingLists,
    shoppingListItems,
    idxCategoriesSortOrder,
    idxFoodTemplatesTitle,
    idxFoodTemplatesFavorite,
    idxFoodTemplatesCategory,
    idxTemplateIngredientsTemplate,
    idxFoodEntriesDayMeal,
    idxFoodEntriesCategory,
    idxFoodEntriesTemplate,
    idxFoodEntriesTitle,
    idxWaterLogsDay,
    idxStepEntriesDay,
    idxWeightLogsDay,
    idxBodyMeasurementsTypeDay,
    idxBodyMeasurementsDay,
    idxRemindersEnabled,
    idxMealPlanItemsPlan,
    idxMealPlanItemsTemplate,
    idxFastingSessionsStart,
    idxFastingSingleActive,
    idxShoppingItemsListPurchased,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'categories',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('food_templates', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'food_templates',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('food_template_ingredients', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'categories',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('food_entries', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'food_templates',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('food_entries', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'meal_plans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('meal_plan_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'food_templates',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('meal_plan_items', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'food_entries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('meal_plan_items', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'shopping_lists',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('shopping_list_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'food_templates',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('shopping_list_items', kind: UpdateKind.update)],
    ),
  ]);
}

typedef $$CategoriesTableCreateCompanionBuilder =
    CategoriesCompanion Function({
      required int createdAt,
      required int updatedAt,
      Value<int> id,
      required String nameEn,
      required String nameAr,
      Value<String?> iconKey,
      Value<int?> colorValue,
      Value<int> sortOrder,
      Value<bool> isDefault,
    });
typedef $$CategoriesTableUpdateCompanionBuilder =
    CategoriesCompanion Function({
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> id,
      Value<String> nameEn,
      Value<String> nameAr,
      Value<String?> iconKey,
      Value<int?> colorValue,
      Value<int> sortOrder,
      Value<bool> isDefault,
    });

final class $$CategoriesTableReferences
    extends BaseReferences<_$AppDatabase, $CategoriesTable, CategoryRow> {
  $$CategoriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$FoodTemplatesTable, List<FoodTemplateRow>>
  _foodTemplatesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.foodTemplates,
    aliasName: 'categories__id__food_templates__category_id',
  );

  $$FoodTemplatesTableProcessedTableManager get foodTemplatesRefs {
    final manager = $$FoodTemplatesTableTableManager(
      $_db,
      $_db.foodTemplates,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_foodTemplatesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FoodEntriesTable, List<FoodEntryRow>>
  _foodEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.foodEntries,
    aliasName: 'categories__id__food_entries__category_id',
  );

  $$FoodEntriesTableProcessedTableManager get foodEntriesRefs {
    final manager = $$FoodEntriesTableTableManager(
      $_db,
      $_db.foodEntries,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_foodEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameAr => $composableBuilder(
    column: $table.nameAr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> foodTemplatesRefs(
    Expression<bool> Function($$FoodTemplatesTableFilterComposer f) f,
  ) {
    final $$FoodTemplatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.foodTemplates,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodTemplatesTableFilterComposer(
            $db: $db,
            $table: $db.foodTemplates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> foodEntriesRefs(
    Expression<bool> Function($$FoodEntriesTableFilterComposer f) f,
  ) {
    final $$FoodEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.foodEntries,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodEntriesTableFilterComposer(
            $db: $db,
            $table: $db.foodEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameAr => $composableBuilder(
    column: $table.nameAr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);

  GeneratedColumn<String> get nameAr =>
      $composableBuilder(column: $table.nameAr, builder: (column) => column);

  GeneratedColumn<String> get iconKey =>
      $composableBuilder(column: $table.iconKey, builder: (column) => column);

  GeneratedColumn<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);

  Expression<T> foodTemplatesRefs<T extends Object>(
    Expression<T> Function($$FoodTemplatesTableAnnotationComposer a) f,
  ) {
    final $$FoodTemplatesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.foodTemplates,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodTemplatesTableAnnotationComposer(
            $db: $db,
            $table: $db.foodTemplates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> foodEntriesRefs<T extends Object>(
    Expression<T> Function($$FoodEntriesTableAnnotationComposer a) f,
  ) {
    final $$FoodEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.foodEntries,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.foodEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriesTable,
          CategoryRow,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (CategoryRow, $$CategoriesTableReferences),
          CategoryRow,
          PrefetchHooks Function({bool foodTemplatesRefs, bool foodEntriesRefs})
        > {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String> nameEn = const Value.absent(),
                Value<String> nameAr = const Value.absent(),
                Value<String?> iconKey = const Value.absent(),
                Value<int?> colorValue = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
              }) => CategoriesCompanion(
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                nameEn: nameEn,
                nameAr: nameAr,
                iconKey: iconKey,
                colorValue: colorValue,
                sortOrder: sortOrder,
                isDefault: isDefault,
              ),
          createCompanionCallback:
              ({
                required int createdAt,
                required int updatedAt,
                Value<int> id = const Value.absent(),
                required String nameEn,
                required String nameAr,
                Value<String?> iconKey = const Value.absent(),
                Value<int?> colorValue = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
              }) => CategoriesCompanion.insert(
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                nameEn: nameEn,
                nameAr: nameAr,
                iconKey: iconKey,
                colorValue: colorValue,
                sortOrder: sortOrder,
                isDefault: isDefault,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriesTable, CategoryRow>(table),
                  $$CategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({foodTemplatesRefs = false, foodEntriesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (foodTemplatesRefs) db.foodTemplates,
                    if (foodEntriesRefs) db.foodEntries,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (foodTemplatesRefs)
                        await $_getPrefetchedDataByColumns<
                          CategoryRow,
                          $CategoriesTable,
                          FoodTemplateRow,
                          $FoodTemplatesTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriesTableReferences
                              ._foodTemplatesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).foodTemplatesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'category_id',
                          typedResults: items,
                        ),
                      if (foodEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          CategoryRow,
                          $CategoriesTable,
                          FoodEntryRow,
                          $FoodEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriesTableReferences
                              ._foodEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).foodEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'category_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriesTable,
      CategoryRow,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (CategoryRow, $$CategoriesTableReferences),
      CategoryRow,
      PrefetchHooks Function({bool foodTemplatesRefs, bool foodEntriesRefs})
    >;
typedef $$FoodTemplatesTableCreateCompanionBuilder =
    FoodTemplatesCompanion Function({
      Value<double?> referenceAmount,
      Value<NutritionUnit?> referenceUnit,
      Value<double?> servingSizeGrams,
      Value<double?> calories,
      Value<double?> protein,
      Value<double?> carbs,
      Value<double?> fat,
      Value<double?> fiber,
      Value<double?> sugar,
      Value<double?> sodium,
      Value<double?> cholesterol,
      required int createdAt,
      required int updatedAt,
      Value<int> id,
      required String title,
      Value<String?> description,
      Value<String?> imagePath,
      Value<int?> categoryId,
      Value<MealType?> mealType,
      Value<double?> defaultQuantity,
      Value<NutritionUnit?> defaultUnit,
      Value<String?> portionDescription,
      Value<bool> isFavorite,
      Value<int> useCount,
      Value<int?> lastUsedAt,
      Value<String?> notes,
    });
typedef $$FoodTemplatesTableUpdateCompanionBuilder =
    FoodTemplatesCompanion Function({
      Value<double?> referenceAmount,
      Value<NutritionUnit?> referenceUnit,
      Value<double?> servingSizeGrams,
      Value<double?> calories,
      Value<double?> protein,
      Value<double?> carbs,
      Value<double?> fat,
      Value<double?> fiber,
      Value<double?> sugar,
      Value<double?> sodium,
      Value<double?> cholesterol,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> id,
      Value<String> title,
      Value<String?> description,
      Value<String?> imagePath,
      Value<int?> categoryId,
      Value<MealType?> mealType,
      Value<double?> defaultQuantity,
      Value<NutritionUnit?> defaultUnit,
      Value<String?> portionDescription,
      Value<bool> isFavorite,
      Value<int> useCount,
      Value<int?> lastUsedAt,
      Value<String?> notes,
    });

final class $$FoodTemplatesTableReferences
    extends
        BaseReferences<_$AppDatabase, $FoodTemplatesTable, FoodTemplateRow> {
  $$FoodTemplatesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CategoriesTable _categoryIdTable(_$AppDatabase db) =>
      db.categories.createAlias('food_templates__category_id__categories__id');

  $$CategoriesTableProcessedTableManager? get categoryId {
    final $_column = $_itemColumn<int>('category_id');
    if ($_column == null) return null;
    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $FoodTemplateIngredientsTable,
    List<FoodTemplateIngredientRow>
  >
  _foodTemplateIngredientsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.foodTemplateIngredients,
        aliasName: 'food_templates__id__food_template_ingredients__template_id',
      );

  $$FoodTemplateIngredientsTableProcessedTableManager
  get foodTemplateIngredientsRefs {
    final manager = $$FoodTemplateIngredientsTableTableManager(
      $_db,
      $_db.foodTemplateIngredients,
    ).filter((f) => f.templateId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _foodTemplateIngredientsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FoodEntriesTable, List<FoodEntryRow>>
  _foodEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.foodEntries,
    aliasName: 'food_templates__id__food_entries__template_id',
  );

  $$FoodEntriesTableProcessedTableManager get foodEntriesRefs {
    final manager = $$FoodEntriesTableTableManager(
      $_db,
      $_db.foodEntries,
    ).filter((f) => f.templateId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_foodEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MealPlanItemsTable, List<MealPlanItemRow>>
  _mealPlanItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.mealPlanItems,
    aliasName: 'food_templates__id__meal_plan_items__template_id',
  );

  $$MealPlanItemsTableProcessedTableManager get mealPlanItemsRefs {
    final manager = $$MealPlanItemsTableTableManager(
      $_db,
      $_db.mealPlanItems,
    ).filter((f) => f.templateId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_mealPlanItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ShoppingListItemsTable, List<ShoppingListItemRow>>
  _shoppingListItemsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.shoppingListItems,
        aliasName:
            'food_templates__id__shopping_list_items__source_template_id',
      );

  $$ShoppingListItemsTableProcessedTableManager get shoppingListItemsRefs {
    final manager = $$ShoppingListItemsTableTableManager(
      $_db,
      $_db.shoppingListItems,
    ).filter((f) => f.sourceTemplateId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _shoppingListItemsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FoodTemplatesTableFilterComposer
    extends Composer<_$AppDatabase, $FoodTemplatesTable> {
  $$FoodTemplatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<double> get referenceAmount => $composableBuilder(
    column: $table.referenceAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<NutritionUnit?, NutritionUnit, String>
  get referenceUnit => $composableBuilder(
    column: $table.referenceUnit,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<double> get servingSizeGrams => $composableBuilder(
    column: $table.servingSizeGrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get calories => $composableBuilder(
    column: $table.calories,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get protein => $composableBuilder(
    column: $table.protein,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get carbs => $composableBuilder(
    column: $table.carbs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fat => $composableBuilder(
    column: $table.fat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fiber => $composableBuilder(
    column: $table.fiber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sugar => $composableBuilder(
    column: $table.sugar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sodium => $composableBuilder(
    column: $table.sodium,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cholesterol => $composableBuilder(
    column: $table.cholesterol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MealType?, MealType, String> get mealType =>
      $composableBuilder(
        column: $table.mealType,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get defaultQuantity => $composableBuilder(
    column: $table.defaultQuantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<NutritionUnit?, NutritionUnit, String>
  get defaultUnit => $composableBuilder(
    column: $table.defaultUnit,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get portionDescription => $composableBuilder(
    column: $table.portionDescription,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get useCount => $composableBuilder(
    column: $table.useCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> foodTemplateIngredientsRefs(
    Expression<bool> Function($$FoodTemplateIngredientsTableFilterComposer f) f,
  ) {
    final $$FoodTemplateIngredientsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.foodTemplateIngredients,
          getReferencedColumn: (t) => t.templateId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$FoodTemplateIngredientsTableFilterComposer(
                $db: $db,
                $table: $db.foodTemplateIngredients,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> foodEntriesRefs(
    Expression<bool> Function($$FoodEntriesTableFilterComposer f) f,
  ) {
    final $$FoodEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.foodEntries,
      getReferencedColumn: (t) => t.templateId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodEntriesTableFilterComposer(
            $db: $db,
            $table: $db.foodEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> mealPlanItemsRefs(
    Expression<bool> Function($$MealPlanItemsTableFilterComposer f) f,
  ) {
    final $$MealPlanItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mealPlanItems,
      getReferencedColumn: (t) => t.templateId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealPlanItemsTableFilterComposer(
            $db: $db,
            $table: $db.mealPlanItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> shoppingListItemsRefs(
    Expression<bool> Function($$ShoppingListItemsTableFilterComposer f) f,
  ) {
    final $$ShoppingListItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.shoppingListItems,
      getReferencedColumn: (t) => t.sourceTemplateId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShoppingListItemsTableFilterComposer(
            $db: $db,
            $table: $db.shoppingListItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FoodTemplatesTableOrderingComposer
    extends Composer<_$AppDatabase, $FoodTemplatesTable> {
  $$FoodTemplatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<double> get referenceAmount => $composableBuilder(
    column: $table.referenceAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referenceUnit => $composableBuilder(
    column: $table.referenceUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get servingSizeGrams => $composableBuilder(
    column: $table.servingSizeGrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get calories => $composableBuilder(
    column: $table.calories,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get protein => $composableBuilder(
    column: $table.protein,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get carbs => $composableBuilder(
    column: $table.carbs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fat => $composableBuilder(
    column: $table.fat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fiber => $composableBuilder(
    column: $table.fiber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sugar => $composableBuilder(
    column: $table.sugar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sodium => $composableBuilder(
    column: $table.sodium,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cholesterol => $composableBuilder(
    column: $table.cholesterol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mealType => $composableBuilder(
    column: $table.mealType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get defaultQuantity => $composableBuilder(
    column: $table.defaultQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultUnit => $composableBuilder(
    column: $table.defaultUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get portionDescription => $composableBuilder(
    column: $table.portionDescription,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get useCount => $composableBuilder(
    column: $table.useCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FoodTemplatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FoodTemplatesTable> {
  $$FoodTemplatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<double> get referenceAmount => $composableBuilder(
    column: $table.referenceAmount,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<NutritionUnit?, String> get referenceUnit =>
      $composableBuilder(
        column: $table.referenceUnit,
        builder: (column) => column,
      );

  GeneratedColumn<double> get servingSizeGrams => $composableBuilder(
    column: $table.servingSizeGrams,
    builder: (column) => column,
  );

  GeneratedColumn<double> get calories =>
      $composableBuilder(column: $table.calories, builder: (column) => column);

  GeneratedColumn<double> get protein =>
      $composableBuilder(column: $table.protein, builder: (column) => column);

  GeneratedColumn<double> get carbs =>
      $composableBuilder(column: $table.carbs, builder: (column) => column);

  GeneratedColumn<double> get fat =>
      $composableBuilder(column: $table.fat, builder: (column) => column);

  GeneratedColumn<double> get fiber =>
      $composableBuilder(column: $table.fiber, builder: (column) => column);

  GeneratedColumn<double> get sugar =>
      $composableBuilder(column: $table.sugar, builder: (column) => column);

  GeneratedColumn<double> get sodium =>
      $composableBuilder(column: $table.sodium, builder: (column) => column);

  GeneratedColumn<double> get cholesterol => $composableBuilder(
    column: $table.cholesterol,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MealType?, String> get mealType =>
      $composableBuilder(column: $table.mealType, builder: (column) => column);

  GeneratedColumn<double> get defaultQuantity => $composableBuilder(
    column: $table.defaultQuantity,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<NutritionUnit?, String> get defaultUnit =>
      $composableBuilder(
        column: $table.defaultUnit,
        builder: (column) => column,
      );

  GeneratedColumn<String> get portionDescription => $composableBuilder(
    column: $table.portionDescription,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  GeneratedColumn<int> get useCount =>
      $composableBuilder(column: $table.useCount, builder: (column) => column);

  GeneratedColumn<int> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> foodTemplateIngredientsRefs<T extends Object>(
    Expression<T> Function($$FoodTemplateIngredientsTableAnnotationComposer a)
    f,
  ) {
    final $$FoodTemplateIngredientsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.foodTemplateIngredients,
          getReferencedColumn: (t) => t.templateId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$FoodTemplateIngredientsTableAnnotationComposer(
                $db: $db,
                $table: $db.foodTemplateIngredients,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> foodEntriesRefs<T extends Object>(
    Expression<T> Function($$FoodEntriesTableAnnotationComposer a) f,
  ) {
    final $$FoodEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.foodEntries,
      getReferencedColumn: (t) => t.templateId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.foodEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> mealPlanItemsRefs<T extends Object>(
    Expression<T> Function($$MealPlanItemsTableAnnotationComposer a) f,
  ) {
    final $$MealPlanItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mealPlanItems,
      getReferencedColumn: (t) => t.templateId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealPlanItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.mealPlanItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> shoppingListItemsRefs<T extends Object>(
    Expression<T> Function($$ShoppingListItemsTableAnnotationComposer a) f,
  ) {
    final $$ShoppingListItemsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.shoppingListItems,
          getReferencedColumn: (t) => t.sourceTemplateId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ShoppingListItemsTableAnnotationComposer(
                $db: $db,
                $table: $db.shoppingListItems,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$FoodTemplatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FoodTemplatesTable,
          FoodTemplateRow,
          $$FoodTemplatesTableFilterComposer,
          $$FoodTemplatesTableOrderingComposer,
          $$FoodTemplatesTableAnnotationComposer,
          $$FoodTemplatesTableCreateCompanionBuilder,
          $$FoodTemplatesTableUpdateCompanionBuilder,
          (FoodTemplateRow, $$FoodTemplatesTableReferences),
          FoodTemplateRow,
          PrefetchHooks Function({
            bool categoryId,
            bool foodTemplateIngredientsRefs,
            bool foodEntriesRefs,
            bool mealPlanItemsRefs,
            bool shoppingListItemsRefs,
          })
        > {
  $$FoodTemplatesTableTableManager(_$AppDatabase db, $FoodTemplatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FoodTemplatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FoodTemplatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FoodTemplatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<double?> referenceAmount = const Value.absent(),
                Value<NutritionUnit?> referenceUnit = const Value.absent(),
                Value<double?> servingSizeGrams = const Value.absent(),
                Value<double?> calories = const Value.absent(),
                Value<double?> protein = const Value.absent(),
                Value<double?> carbs = const Value.absent(),
                Value<double?> fat = const Value.absent(),
                Value<double?> fiber = const Value.absent(),
                Value<double?> sugar = const Value.absent(),
                Value<double?> sodium = const Value.absent(),
                Value<double?> cholesterol = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<int?> categoryId = const Value.absent(),
                Value<MealType?> mealType = const Value.absent(),
                Value<double?> defaultQuantity = const Value.absent(),
                Value<NutritionUnit?> defaultUnit = const Value.absent(),
                Value<String?> portionDescription = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<int> useCount = const Value.absent(),
                Value<int?> lastUsedAt = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => FoodTemplatesCompanion(
                referenceAmount: referenceAmount,
                referenceUnit: referenceUnit,
                servingSizeGrams: servingSizeGrams,
                calories: calories,
                protein: protein,
                carbs: carbs,
                fat: fat,
                fiber: fiber,
                sugar: sugar,
                sodium: sodium,
                cholesterol: cholesterol,
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                title: title,
                description: description,
                imagePath: imagePath,
                categoryId: categoryId,
                mealType: mealType,
                defaultQuantity: defaultQuantity,
                defaultUnit: defaultUnit,
                portionDescription: portionDescription,
                isFavorite: isFavorite,
                useCount: useCount,
                lastUsedAt: lastUsedAt,
                notes: notes,
              ),
          createCompanionCallback:
              ({
                Value<double?> referenceAmount = const Value.absent(),
                Value<NutritionUnit?> referenceUnit = const Value.absent(),
                Value<double?> servingSizeGrams = const Value.absent(),
                Value<double?> calories = const Value.absent(),
                Value<double?> protein = const Value.absent(),
                Value<double?> carbs = const Value.absent(),
                Value<double?> fat = const Value.absent(),
                Value<double?> fiber = const Value.absent(),
                Value<double?> sugar = const Value.absent(),
                Value<double?> sodium = const Value.absent(),
                Value<double?> cholesterol = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> id = const Value.absent(),
                required String title,
                Value<String?> description = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<int?> categoryId = const Value.absent(),
                Value<MealType?> mealType = const Value.absent(),
                Value<double?> defaultQuantity = const Value.absent(),
                Value<NutritionUnit?> defaultUnit = const Value.absent(),
                Value<String?> portionDescription = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<int> useCount = const Value.absent(),
                Value<int?> lastUsedAt = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => FoodTemplatesCompanion.insert(
                referenceAmount: referenceAmount,
                referenceUnit: referenceUnit,
                servingSizeGrams: servingSizeGrams,
                calories: calories,
                protein: protein,
                carbs: carbs,
                fat: fat,
                fiber: fiber,
                sugar: sugar,
                sodium: sodium,
                cholesterol: cholesterol,
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                title: title,
                description: description,
                imagePath: imagePath,
                categoryId: categoryId,
                mealType: mealType,
                defaultQuantity: defaultQuantity,
                defaultUnit: defaultUnit,
                portionDescription: portionDescription,
                isFavorite: isFavorite,
                useCount: useCount,
                lastUsedAt: lastUsedAt,
                notes: notes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FoodTemplatesTable, FoodTemplateRow>(table),
                  $$FoodTemplatesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                categoryId = false,
                foodTemplateIngredientsRefs = false,
                foodEntriesRefs = false,
                mealPlanItemsRefs = false,
                shoppingListItemsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (foodTemplateIngredientsRefs) db.foodTemplateIngredients,
                    if (foodEntriesRefs) db.foodEntries,
                    if (mealPlanItemsRefs) db.mealPlanItems,
                    if (shoppingListItemsRefs) db.shoppingListItems,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (categoryId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.categoryId,
                                    referencedTable:
                                        $$FoodTemplatesTableReferences
                                            ._categoryIdTable(db),
                                    referencedColumn:
                                        $$FoodTemplatesTableReferences
                                            ._categoryIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (foodTemplateIngredientsRefs)
                        await $_getPrefetchedDataByColumns<
                          FoodTemplateRow,
                          $FoodTemplatesTable,
                          FoodTemplateIngredientRow,
                          $FoodTemplateIngredientsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FoodTemplatesTableReferences
                              ._foodTemplateIngredientsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FoodTemplatesTableReferences(
                                db,
                                table,
                                p0,
                              ).foodTemplateIngredientsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'template_id',
                          typedResults: items,
                        ),
                      if (foodEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          FoodTemplateRow,
                          $FoodTemplatesTable,
                          FoodEntryRow,
                          $FoodEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$FoodTemplatesTableReferences
                              ._foodEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FoodTemplatesTableReferences(
                                db,
                                table,
                                p0,
                              ).foodEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'template_id',
                          typedResults: items,
                        ),
                      if (mealPlanItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          FoodTemplateRow,
                          $FoodTemplatesTable,
                          MealPlanItemRow,
                          $MealPlanItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FoodTemplatesTableReferences
                              ._mealPlanItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FoodTemplatesTableReferences(
                                db,
                                table,
                                p0,
                              ).mealPlanItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'template_id',
                          typedResults: items,
                        ),
                      if (shoppingListItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          FoodTemplateRow,
                          $FoodTemplatesTable,
                          ShoppingListItemRow,
                          $ShoppingListItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FoodTemplatesTableReferences
                              ._shoppingListItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FoodTemplatesTableReferences(
                                db,
                                table,
                                p0,
                              ).shoppingListItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'source_template_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$FoodTemplatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FoodTemplatesTable,
      FoodTemplateRow,
      $$FoodTemplatesTableFilterComposer,
      $$FoodTemplatesTableOrderingComposer,
      $$FoodTemplatesTableAnnotationComposer,
      $$FoodTemplatesTableCreateCompanionBuilder,
      $$FoodTemplatesTableUpdateCompanionBuilder,
      (FoodTemplateRow, $$FoodTemplatesTableReferences),
      FoodTemplateRow,
      PrefetchHooks Function({
        bool categoryId,
        bool foodTemplateIngredientsRefs,
        bool foodEntriesRefs,
        bool mealPlanItemsRefs,
        bool shoppingListItemsRefs,
      })
    >;
typedef $$FoodTemplateIngredientsTableCreateCompanionBuilder =
    FoodTemplateIngredientsCompanion Function({
      Value<int> id,
      required int templateId,
      required String name,
      Value<double?> quantity,
      Value<String?> unit,
      Value<int> sortOrder,
    });
typedef $$FoodTemplateIngredientsTableUpdateCompanionBuilder =
    FoodTemplateIngredientsCompanion Function({
      Value<int> id,
      Value<int> templateId,
      Value<String> name,
      Value<double?> quantity,
      Value<String?> unit,
      Value<int> sortOrder,
    });

final class $$FoodTemplateIngredientsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $FoodTemplateIngredientsTable,
          FoodTemplateIngredientRow
        > {
  $$FoodTemplateIngredientsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $FoodTemplatesTable _templateIdTable(_$AppDatabase db) =>
      db.foodTemplates.createAlias(
        'food_template_ingredients__template_id__food_templates__id',
      );

  $$FoodTemplatesTableProcessedTableManager get templateId {
    final $_column = $_itemColumn<int>('template_id')!;

    final manager = $$FoodTemplatesTableTableManager(
      $_db,
      $_db.foodTemplates,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_templateIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FoodTemplateIngredientsTableFilterComposer
    extends Composer<_$AppDatabase, $FoodTemplateIngredientsTable> {
  $$FoodTemplateIngredientsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$FoodTemplatesTableFilterComposer get templateId {
    final $$FoodTemplatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.templateId,
      referencedTable: $db.foodTemplates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodTemplatesTableFilterComposer(
            $db: $db,
            $table: $db.foodTemplates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FoodTemplateIngredientsTableOrderingComposer
    extends Composer<_$AppDatabase, $FoodTemplateIngredientsTable> {
  $$FoodTemplateIngredientsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$FoodTemplatesTableOrderingComposer get templateId {
    final $$FoodTemplatesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.templateId,
      referencedTable: $db.foodTemplates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodTemplatesTableOrderingComposer(
            $db: $db,
            $table: $db.foodTemplates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FoodTemplateIngredientsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FoodTemplateIngredientsTable> {
  $$FoodTemplateIngredientsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  $$FoodTemplatesTableAnnotationComposer get templateId {
    final $$FoodTemplatesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.templateId,
      referencedTable: $db.foodTemplates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodTemplatesTableAnnotationComposer(
            $db: $db,
            $table: $db.foodTemplates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FoodTemplateIngredientsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FoodTemplateIngredientsTable,
          FoodTemplateIngredientRow,
          $$FoodTemplateIngredientsTableFilterComposer,
          $$FoodTemplateIngredientsTableOrderingComposer,
          $$FoodTemplateIngredientsTableAnnotationComposer,
          $$FoodTemplateIngredientsTableCreateCompanionBuilder,
          $$FoodTemplateIngredientsTableUpdateCompanionBuilder,
          (FoodTemplateIngredientRow, $$FoodTemplateIngredientsTableReferences),
          FoodTemplateIngredientRow,
          PrefetchHooks Function({bool templateId})
        > {
  $$FoodTemplateIngredientsTableTableManager(
    _$AppDatabase db,
    $FoodTemplateIngredientsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FoodTemplateIngredientsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$FoodTemplateIngredientsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$FoodTemplateIngredientsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> templateId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double?> quantity = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => FoodTemplateIngredientsCompanion(
                id: id,
                templateId: templateId,
                name: name,
                quantity: quantity,
                unit: unit,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int templateId,
                required String name,
                Value<double?> quantity = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => FoodTemplateIngredientsCompanion.insert(
                id: id,
                templateId: templateId,
                name: name,
                quantity: quantity,
                unit: unit,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $FoodTemplateIngredientsTable,
                    FoodTemplateIngredientRow
                  >(table),
                  $$FoodTemplateIngredientsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({templateId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (templateId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.templateId,
                                referencedTable:
                                    $$FoodTemplateIngredientsTableReferences
                                        ._templateIdTable(db),
                                referencedColumn:
                                    $$FoodTemplateIngredientsTableReferences
                                        ._templateIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$FoodTemplateIngredientsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FoodTemplateIngredientsTable,
      FoodTemplateIngredientRow,
      $$FoodTemplateIngredientsTableFilterComposer,
      $$FoodTemplateIngredientsTableOrderingComposer,
      $$FoodTemplateIngredientsTableAnnotationComposer,
      $$FoodTemplateIngredientsTableCreateCompanionBuilder,
      $$FoodTemplateIngredientsTableUpdateCompanionBuilder,
      (FoodTemplateIngredientRow, $$FoodTemplateIngredientsTableReferences),
      FoodTemplateIngredientRow,
      PrefetchHooks Function({bool templateId})
    >;
typedef $$FoodEntriesTableCreateCompanionBuilder =
    FoodEntriesCompanion Function({
      Value<double?> referenceAmount,
      Value<NutritionUnit?> referenceUnit,
      Value<double?> servingSizeGrams,
      Value<double?> calories,
      Value<double?> protein,
      Value<double?> carbs,
      Value<double?> fat,
      Value<double?> fiber,
      Value<double?> sugar,
      Value<double?> sodium,
      Value<double?> cholesterol,
      Value<double?> caloriesTotal,
      Value<double?> proteinTotal,
      Value<double?> carbsTotal,
      Value<double?> fatTotal,
      Value<double?> fiberTotal,
      Value<double?> sugarTotal,
      Value<double?> sodiumTotal,
      Value<double?> cholesterolTotal,
      required int createdAt,
      required int updatedAt,
      Value<int> id,
      required String title,
      Value<String?> description,
      Value<String?> imagePath,
      Value<int?> categoryId,
      Value<int?> templateId,
      Value<MealType?> mealType,
      required int consumedAt,
      required int dayKey,
      Value<double?> consumedQuantity,
      Value<NutritionUnit?> consumedUnit,
      Value<String?> portionDescription,
      Value<String?> notes,
    });
typedef $$FoodEntriesTableUpdateCompanionBuilder =
    FoodEntriesCompanion Function({
      Value<double?> referenceAmount,
      Value<NutritionUnit?> referenceUnit,
      Value<double?> servingSizeGrams,
      Value<double?> calories,
      Value<double?> protein,
      Value<double?> carbs,
      Value<double?> fat,
      Value<double?> fiber,
      Value<double?> sugar,
      Value<double?> sodium,
      Value<double?> cholesterol,
      Value<double?> caloriesTotal,
      Value<double?> proteinTotal,
      Value<double?> carbsTotal,
      Value<double?> fatTotal,
      Value<double?> fiberTotal,
      Value<double?> sugarTotal,
      Value<double?> sodiumTotal,
      Value<double?> cholesterolTotal,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> id,
      Value<String> title,
      Value<String?> description,
      Value<String?> imagePath,
      Value<int?> categoryId,
      Value<int?> templateId,
      Value<MealType?> mealType,
      Value<int> consumedAt,
      Value<int> dayKey,
      Value<double?> consumedQuantity,
      Value<NutritionUnit?> consumedUnit,
      Value<String?> portionDescription,
      Value<String?> notes,
    });

final class $$FoodEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $FoodEntriesTable, FoodEntryRow> {
  $$FoodEntriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CategoriesTable _categoryIdTable(_$AppDatabase db) =>
      db.categories.createAlias('food_entries__category_id__categories__id');

  $$CategoriesTableProcessedTableManager? get categoryId {
    final $_column = $_itemColumn<int>('category_id');
    if ($_column == null) return null;
    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $FoodTemplatesTable _templateIdTable(_$AppDatabase db) => db
      .foodTemplates
      .createAlias('food_entries__template_id__food_templates__id');

  $$FoodTemplatesTableProcessedTableManager? get templateId {
    final $_column = $_itemColumn<int>('template_id');
    if ($_column == null) return null;
    final manager = $$FoodTemplatesTableTableManager(
      $_db,
      $_db.foodTemplates,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_templateIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$MealPlanItemsTable, List<MealPlanItemRow>>
  _mealPlanItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.mealPlanItems,
    aliasName: 'food_entries__id__meal_plan_items__consumed_entry_id',
  );

  $$MealPlanItemsTableProcessedTableManager get mealPlanItemsRefs {
    final manager = $$MealPlanItemsTableTableManager(
      $_db,
      $_db.mealPlanItems,
    ).filter((f) => f.consumedEntryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_mealPlanItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FoodEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $FoodEntriesTable> {
  $$FoodEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<double> get referenceAmount => $composableBuilder(
    column: $table.referenceAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<NutritionUnit?, NutritionUnit, String>
  get referenceUnit => $composableBuilder(
    column: $table.referenceUnit,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<double> get servingSizeGrams => $composableBuilder(
    column: $table.servingSizeGrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get calories => $composableBuilder(
    column: $table.calories,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get protein => $composableBuilder(
    column: $table.protein,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get carbs => $composableBuilder(
    column: $table.carbs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fat => $composableBuilder(
    column: $table.fat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fiber => $composableBuilder(
    column: $table.fiber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sugar => $composableBuilder(
    column: $table.sugar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sodium => $composableBuilder(
    column: $table.sodium,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cholesterol => $composableBuilder(
    column: $table.cholesterol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get caloriesTotal => $composableBuilder(
    column: $table.caloriesTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get proteinTotal => $composableBuilder(
    column: $table.proteinTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get carbsTotal => $composableBuilder(
    column: $table.carbsTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fatTotal => $composableBuilder(
    column: $table.fatTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fiberTotal => $composableBuilder(
    column: $table.fiberTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sugarTotal => $composableBuilder(
    column: $table.sugarTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sodiumTotal => $composableBuilder(
    column: $table.sodiumTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cholesterolTotal => $composableBuilder(
    column: $table.cholesterolTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MealType?, MealType, String> get mealType =>
      $composableBuilder(
        column: $table.mealType,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get consumedAt => $composableBuilder(
    column: $table.consumedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dayKey => $composableBuilder(
    column: $table.dayKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get consumedQuantity => $composableBuilder(
    column: $table.consumedQuantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<NutritionUnit?, NutritionUnit, String>
  get consumedUnit => $composableBuilder(
    column: $table.consumedUnit,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get portionDescription => $composableBuilder(
    column: $table.portionDescription,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FoodTemplatesTableFilterComposer get templateId {
    final $$FoodTemplatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.templateId,
      referencedTable: $db.foodTemplates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodTemplatesTableFilterComposer(
            $db: $db,
            $table: $db.foodTemplates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> mealPlanItemsRefs(
    Expression<bool> Function($$MealPlanItemsTableFilterComposer f) f,
  ) {
    final $$MealPlanItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mealPlanItems,
      getReferencedColumn: (t) => t.consumedEntryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealPlanItemsTableFilterComposer(
            $db: $db,
            $table: $db.mealPlanItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FoodEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $FoodEntriesTable> {
  $$FoodEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<double> get referenceAmount => $composableBuilder(
    column: $table.referenceAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referenceUnit => $composableBuilder(
    column: $table.referenceUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get servingSizeGrams => $composableBuilder(
    column: $table.servingSizeGrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get calories => $composableBuilder(
    column: $table.calories,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get protein => $composableBuilder(
    column: $table.protein,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get carbs => $composableBuilder(
    column: $table.carbs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fat => $composableBuilder(
    column: $table.fat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fiber => $composableBuilder(
    column: $table.fiber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sugar => $composableBuilder(
    column: $table.sugar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sodium => $composableBuilder(
    column: $table.sodium,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cholesterol => $composableBuilder(
    column: $table.cholesterol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get caloriesTotal => $composableBuilder(
    column: $table.caloriesTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get proteinTotal => $composableBuilder(
    column: $table.proteinTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get carbsTotal => $composableBuilder(
    column: $table.carbsTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fatTotal => $composableBuilder(
    column: $table.fatTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fiberTotal => $composableBuilder(
    column: $table.fiberTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sugarTotal => $composableBuilder(
    column: $table.sugarTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sodiumTotal => $composableBuilder(
    column: $table.sodiumTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cholesterolTotal => $composableBuilder(
    column: $table.cholesterolTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mealType => $composableBuilder(
    column: $table.mealType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get consumedAt => $composableBuilder(
    column: $table.consumedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dayKey => $composableBuilder(
    column: $table.dayKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get consumedQuantity => $composableBuilder(
    column: $table.consumedQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get consumedUnit => $composableBuilder(
    column: $table.consumedUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get portionDescription => $composableBuilder(
    column: $table.portionDescription,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FoodTemplatesTableOrderingComposer get templateId {
    final $$FoodTemplatesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.templateId,
      referencedTable: $db.foodTemplates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodTemplatesTableOrderingComposer(
            $db: $db,
            $table: $db.foodTemplates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FoodEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FoodEntriesTable> {
  $$FoodEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<double> get referenceAmount => $composableBuilder(
    column: $table.referenceAmount,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<NutritionUnit?, String> get referenceUnit =>
      $composableBuilder(
        column: $table.referenceUnit,
        builder: (column) => column,
      );

  GeneratedColumn<double> get servingSizeGrams => $composableBuilder(
    column: $table.servingSizeGrams,
    builder: (column) => column,
  );

  GeneratedColumn<double> get calories =>
      $composableBuilder(column: $table.calories, builder: (column) => column);

  GeneratedColumn<double> get protein =>
      $composableBuilder(column: $table.protein, builder: (column) => column);

  GeneratedColumn<double> get carbs =>
      $composableBuilder(column: $table.carbs, builder: (column) => column);

  GeneratedColumn<double> get fat =>
      $composableBuilder(column: $table.fat, builder: (column) => column);

  GeneratedColumn<double> get fiber =>
      $composableBuilder(column: $table.fiber, builder: (column) => column);

  GeneratedColumn<double> get sugar =>
      $composableBuilder(column: $table.sugar, builder: (column) => column);

  GeneratedColumn<double> get sodium =>
      $composableBuilder(column: $table.sodium, builder: (column) => column);

  GeneratedColumn<double> get cholesterol => $composableBuilder(
    column: $table.cholesterol,
    builder: (column) => column,
  );

  GeneratedColumn<double> get caloriesTotal => $composableBuilder(
    column: $table.caloriesTotal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get proteinTotal => $composableBuilder(
    column: $table.proteinTotal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get carbsTotal => $composableBuilder(
    column: $table.carbsTotal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get fatTotal =>
      $composableBuilder(column: $table.fatTotal, builder: (column) => column);

  GeneratedColumn<double> get fiberTotal => $composableBuilder(
    column: $table.fiberTotal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get sugarTotal => $composableBuilder(
    column: $table.sugarTotal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get sodiumTotal => $composableBuilder(
    column: $table.sodiumTotal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get cholesterolTotal => $composableBuilder(
    column: $table.cholesterolTotal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MealType?, String> get mealType =>
      $composableBuilder(column: $table.mealType, builder: (column) => column);

  GeneratedColumn<int> get consumedAt => $composableBuilder(
    column: $table.consumedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dayKey =>
      $composableBuilder(column: $table.dayKey, builder: (column) => column);

  GeneratedColumn<double> get consumedQuantity => $composableBuilder(
    column: $table.consumedQuantity,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<NutritionUnit?, String> get consumedUnit =>
      $composableBuilder(
        column: $table.consumedUnit,
        builder: (column) => column,
      );

  GeneratedColumn<String> get portionDescription => $composableBuilder(
    column: $table.portionDescription,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FoodTemplatesTableAnnotationComposer get templateId {
    final $$FoodTemplatesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.templateId,
      referencedTable: $db.foodTemplates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodTemplatesTableAnnotationComposer(
            $db: $db,
            $table: $db.foodTemplates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> mealPlanItemsRefs<T extends Object>(
    Expression<T> Function($$MealPlanItemsTableAnnotationComposer a) f,
  ) {
    final $$MealPlanItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mealPlanItems,
      getReferencedColumn: (t) => t.consumedEntryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealPlanItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.mealPlanItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FoodEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FoodEntriesTable,
          FoodEntryRow,
          $$FoodEntriesTableFilterComposer,
          $$FoodEntriesTableOrderingComposer,
          $$FoodEntriesTableAnnotationComposer,
          $$FoodEntriesTableCreateCompanionBuilder,
          $$FoodEntriesTableUpdateCompanionBuilder,
          (FoodEntryRow, $$FoodEntriesTableReferences),
          FoodEntryRow,
          PrefetchHooks Function({
            bool categoryId,
            bool templateId,
            bool mealPlanItemsRefs,
          })
        > {
  $$FoodEntriesTableTableManager(_$AppDatabase db, $FoodEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FoodEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FoodEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FoodEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<double?> referenceAmount = const Value.absent(),
                Value<NutritionUnit?> referenceUnit = const Value.absent(),
                Value<double?> servingSizeGrams = const Value.absent(),
                Value<double?> calories = const Value.absent(),
                Value<double?> protein = const Value.absent(),
                Value<double?> carbs = const Value.absent(),
                Value<double?> fat = const Value.absent(),
                Value<double?> fiber = const Value.absent(),
                Value<double?> sugar = const Value.absent(),
                Value<double?> sodium = const Value.absent(),
                Value<double?> cholesterol = const Value.absent(),
                Value<double?> caloriesTotal = const Value.absent(),
                Value<double?> proteinTotal = const Value.absent(),
                Value<double?> carbsTotal = const Value.absent(),
                Value<double?> fatTotal = const Value.absent(),
                Value<double?> fiberTotal = const Value.absent(),
                Value<double?> sugarTotal = const Value.absent(),
                Value<double?> sodiumTotal = const Value.absent(),
                Value<double?> cholesterolTotal = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<int?> categoryId = const Value.absent(),
                Value<int?> templateId = const Value.absent(),
                Value<MealType?> mealType = const Value.absent(),
                Value<int> consumedAt = const Value.absent(),
                Value<int> dayKey = const Value.absent(),
                Value<double?> consumedQuantity = const Value.absent(),
                Value<NutritionUnit?> consumedUnit = const Value.absent(),
                Value<String?> portionDescription = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => FoodEntriesCompanion(
                referenceAmount: referenceAmount,
                referenceUnit: referenceUnit,
                servingSizeGrams: servingSizeGrams,
                calories: calories,
                protein: protein,
                carbs: carbs,
                fat: fat,
                fiber: fiber,
                sugar: sugar,
                sodium: sodium,
                cholesterol: cholesterol,
                caloriesTotal: caloriesTotal,
                proteinTotal: proteinTotal,
                carbsTotal: carbsTotal,
                fatTotal: fatTotal,
                fiberTotal: fiberTotal,
                sugarTotal: sugarTotal,
                sodiumTotal: sodiumTotal,
                cholesterolTotal: cholesterolTotal,
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                title: title,
                description: description,
                imagePath: imagePath,
                categoryId: categoryId,
                templateId: templateId,
                mealType: mealType,
                consumedAt: consumedAt,
                dayKey: dayKey,
                consumedQuantity: consumedQuantity,
                consumedUnit: consumedUnit,
                portionDescription: portionDescription,
                notes: notes,
              ),
          createCompanionCallback:
              ({
                Value<double?> referenceAmount = const Value.absent(),
                Value<NutritionUnit?> referenceUnit = const Value.absent(),
                Value<double?> servingSizeGrams = const Value.absent(),
                Value<double?> calories = const Value.absent(),
                Value<double?> protein = const Value.absent(),
                Value<double?> carbs = const Value.absent(),
                Value<double?> fat = const Value.absent(),
                Value<double?> fiber = const Value.absent(),
                Value<double?> sugar = const Value.absent(),
                Value<double?> sodium = const Value.absent(),
                Value<double?> cholesterol = const Value.absent(),
                Value<double?> caloriesTotal = const Value.absent(),
                Value<double?> proteinTotal = const Value.absent(),
                Value<double?> carbsTotal = const Value.absent(),
                Value<double?> fatTotal = const Value.absent(),
                Value<double?> fiberTotal = const Value.absent(),
                Value<double?> sugarTotal = const Value.absent(),
                Value<double?> sodiumTotal = const Value.absent(),
                Value<double?> cholesterolTotal = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> id = const Value.absent(),
                required String title,
                Value<String?> description = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<int?> categoryId = const Value.absent(),
                Value<int?> templateId = const Value.absent(),
                Value<MealType?> mealType = const Value.absent(),
                required int consumedAt,
                required int dayKey,
                Value<double?> consumedQuantity = const Value.absent(),
                Value<NutritionUnit?> consumedUnit = const Value.absent(),
                Value<String?> portionDescription = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => FoodEntriesCompanion.insert(
                referenceAmount: referenceAmount,
                referenceUnit: referenceUnit,
                servingSizeGrams: servingSizeGrams,
                calories: calories,
                protein: protein,
                carbs: carbs,
                fat: fat,
                fiber: fiber,
                sugar: sugar,
                sodium: sodium,
                cholesterol: cholesterol,
                caloriesTotal: caloriesTotal,
                proteinTotal: proteinTotal,
                carbsTotal: carbsTotal,
                fatTotal: fatTotal,
                fiberTotal: fiberTotal,
                sugarTotal: sugarTotal,
                sodiumTotal: sodiumTotal,
                cholesterolTotal: cholesterolTotal,
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                title: title,
                description: description,
                imagePath: imagePath,
                categoryId: categoryId,
                templateId: templateId,
                mealType: mealType,
                consumedAt: consumedAt,
                dayKey: dayKey,
                consumedQuantity: consumedQuantity,
                consumedUnit: consumedUnit,
                portionDescription: portionDescription,
                notes: notes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FoodEntriesTable, FoodEntryRow>(table),
                  $$FoodEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                categoryId = false,
                templateId = false,
                mealPlanItemsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (mealPlanItemsRefs) db.mealPlanItems,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (categoryId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.categoryId,
                                    referencedTable:
                                        $$FoodEntriesTableReferences
                                            ._categoryIdTable(db),
                                    referencedColumn:
                                        $$FoodEntriesTableReferences
                                            ._categoryIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (templateId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.templateId,
                                    referencedTable:
                                        $$FoodEntriesTableReferences
                                            ._templateIdTable(db),
                                    referencedColumn:
                                        $$FoodEntriesTableReferences
                                            ._templateIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (mealPlanItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          FoodEntryRow,
                          $FoodEntriesTable,
                          MealPlanItemRow,
                          $MealPlanItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FoodEntriesTableReferences
                              ._mealPlanItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FoodEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).mealPlanItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'consumed_entry_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$FoodEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FoodEntriesTable,
      FoodEntryRow,
      $$FoodEntriesTableFilterComposer,
      $$FoodEntriesTableOrderingComposer,
      $$FoodEntriesTableAnnotationComposer,
      $$FoodEntriesTableCreateCompanionBuilder,
      $$FoodEntriesTableUpdateCompanionBuilder,
      (FoodEntryRow, $$FoodEntriesTableReferences),
      FoodEntryRow,
      PrefetchHooks Function({
        bool categoryId,
        bool templateId,
        bool mealPlanItemsRefs,
      })
    >;
typedef $$DailyNutritionGoalsTableCreateCompanionBuilder =
    DailyNutritionGoalsCompanion Function({
      required int createdAt,
      required int updatedAt,
      Value<int> id,
      required int effectiveFromDayKey,
      Value<double?> calories,
      Value<double?> protein,
      Value<double?> carbs,
      Value<double?> fat,
      Value<double?> fiber,
    });
typedef $$DailyNutritionGoalsTableUpdateCompanionBuilder =
    DailyNutritionGoalsCompanion Function({
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> id,
      Value<int> effectiveFromDayKey,
      Value<double?> calories,
      Value<double?> protein,
      Value<double?> carbs,
      Value<double?> fat,
      Value<double?> fiber,
    });

class $$DailyNutritionGoalsTableFilterComposer
    extends Composer<_$AppDatabase, $DailyNutritionGoalsTable> {
  $$DailyNutritionGoalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get effectiveFromDayKey => $composableBuilder(
    column: $table.effectiveFromDayKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get calories => $composableBuilder(
    column: $table.calories,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get protein => $composableBuilder(
    column: $table.protein,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get carbs => $composableBuilder(
    column: $table.carbs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fat => $composableBuilder(
    column: $table.fat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fiber => $composableBuilder(
    column: $table.fiber,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyNutritionGoalsTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyNutritionGoalsTable> {
  $$DailyNutritionGoalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get effectiveFromDayKey => $composableBuilder(
    column: $table.effectiveFromDayKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get calories => $composableBuilder(
    column: $table.calories,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get protein => $composableBuilder(
    column: $table.protein,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get carbs => $composableBuilder(
    column: $table.carbs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fat => $composableBuilder(
    column: $table.fat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fiber => $composableBuilder(
    column: $table.fiber,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyNutritionGoalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyNutritionGoalsTable> {
  $$DailyNutritionGoalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get effectiveFromDayKey => $composableBuilder(
    column: $table.effectiveFromDayKey,
    builder: (column) => column,
  );

  GeneratedColumn<double> get calories =>
      $composableBuilder(column: $table.calories, builder: (column) => column);

  GeneratedColumn<double> get protein =>
      $composableBuilder(column: $table.protein, builder: (column) => column);

  GeneratedColumn<double> get carbs =>
      $composableBuilder(column: $table.carbs, builder: (column) => column);

  GeneratedColumn<double> get fat =>
      $composableBuilder(column: $table.fat, builder: (column) => column);

  GeneratedColumn<double> get fiber =>
      $composableBuilder(column: $table.fiber, builder: (column) => column);
}

class $$DailyNutritionGoalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailyNutritionGoalsTable,
          DailyNutritionGoalRow,
          $$DailyNutritionGoalsTableFilterComposer,
          $$DailyNutritionGoalsTableOrderingComposer,
          $$DailyNutritionGoalsTableAnnotationComposer,
          $$DailyNutritionGoalsTableCreateCompanionBuilder,
          $$DailyNutritionGoalsTableUpdateCompanionBuilder,
          (
            DailyNutritionGoalRow,
            BaseReferences<
              _$AppDatabase,
              $DailyNutritionGoalsTable,
              DailyNutritionGoalRow
            >,
          ),
          DailyNutritionGoalRow,
          PrefetchHooks Function()
        > {
  $$DailyNutritionGoalsTableTableManager(
    _$AppDatabase db,
    $DailyNutritionGoalsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyNutritionGoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyNutritionGoalsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DailyNutritionGoalsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int> effectiveFromDayKey = const Value.absent(),
                Value<double?> calories = const Value.absent(),
                Value<double?> protein = const Value.absent(),
                Value<double?> carbs = const Value.absent(),
                Value<double?> fat = const Value.absent(),
                Value<double?> fiber = const Value.absent(),
              }) => DailyNutritionGoalsCompanion(
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                effectiveFromDayKey: effectiveFromDayKey,
                calories: calories,
                protein: protein,
                carbs: carbs,
                fat: fat,
                fiber: fiber,
              ),
          createCompanionCallback:
              ({
                required int createdAt,
                required int updatedAt,
                Value<int> id = const Value.absent(),
                required int effectiveFromDayKey,
                Value<double?> calories = const Value.absent(),
                Value<double?> protein = const Value.absent(),
                Value<double?> carbs = const Value.absent(),
                Value<double?> fat = const Value.absent(),
                Value<double?> fiber = const Value.absent(),
              }) => DailyNutritionGoalsCompanion.insert(
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                effectiveFromDayKey: effectiveFromDayKey,
                calories: calories,
                protein: protein,
                carbs: carbs,
                fat: fat,
                fiber: fiber,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DailyNutritionGoalsTable, DailyNutritionGoalRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $DailyNutritionGoalsTable,
                    DailyNutritionGoalRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyNutritionGoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailyNutritionGoalsTable,
      DailyNutritionGoalRow,
      $$DailyNutritionGoalsTableFilterComposer,
      $$DailyNutritionGoalsTableOrderingComposer,
      $$DailyNutritionGoalsTableAnnotationComposer,
      $$DailyNutritionGoalsTableCreateCompanionBuilder,
      $$DailyNutritionGoalsTableUpdateCompanionBuilder,
      (
        DailyNutritionGoalRow,
        BaseReferences<
          _$AppDatabase,
          $DailyNutritionGoalsTable,
          DailyNutritionGoalRow
        >,
      ),
      DailyNutritionGoalRow,
      PrefetchHooks Function()
    >;
typedef $$WaterLogsTableCreateCompanionBuilder =
    WaterLogsCompanion Function({
      required int createdAt,
      required int updatedAt,
      Value<int> id,
      required int amountMl,
      required int loggedAt,
      required int dayKey,
    });
typedef $$WaterLogsTableUpdateCompanionBuilder =
    WaterLogsCompanion Function({
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> id,
      Value<int> amountMl,
      Value<int> loggedAt,
      Value<int> dayKey,
    });

class $$WaterLogsTableFilterComposer
    extends Composer<_$AppDatabase, $WaterLogsTable> {
  $$WaterLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountMl => $composableBuilder(
    column: $table.amountMl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get loggedAt => $composableBuilder(
    column: $table.loggedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dayKey => $composableBuilder(
    column: $table.dayKey,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WaterLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $WaterLogsTable> {
  $$WaterLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountMl => $composableBuilder(
    column: $table.amountMl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get loggedAt => $composableBuilder(
    column: $table.loggedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dayKey => $composableBuilder(
    column: $table.dayKey,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WaterLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WaterLogsTable> {
  $$WaterLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amountMl =>
      $composableBuilder(column: $table.amountMl, builder: (column) => column);

  GeneratedColumn<int> get loggedAt =>
      $composableBuilder(column: $table.loggedAt, builder: (column) => column);

  GeneratedColumn<int> get dayKey =>
      $composableBuilder(column: $table.dayKey, builder: (column) => column);
}

class $$WaterLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WaterLogsTable,
          WaterLogRow,
          $$WaterLogsTableFilterComposer,
          $$WaterLogsTableOrderingComposer,
          $$WaterLogsTableAnnotationComposer,
          $$WaterLogsTableCreateCompanionBuilder,
          $$WaterLogsTableUpdateCompanionBuilder,
          (
            WaterLogRow,
            BaseReferences<_$AppDatabase, $WaterLogsTable, WaterLogRow>,
          ),
          WaterLogRow,
          PrefetchHooks Function()
        > {
  $$WaterLogsTableTableManager(_$AppDatabase db, $WaterLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WaterLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WaterLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WaterLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int> amountMl = const Value.absent(),
                Value<int> loggedAt = const Value.absent(),
                Value<int> dayKey = const Value.absent(),
              }) => WaterLogsCompanion(
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                amountMl: amountMl,
                loggedAt: loggedAt,
                dayKey: dayKey,
              ),
          createCompanionCallback:
              ({
                required int createdAt,
                required int updatedAt,
                Value<int> id = const Value.absent(),
                required int amountMl,
                required int loggedAt,
                required int dayKey,
              }) => WaterLogsCompanion.insert(
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                amountMl: amountMl,
                loggedAt: loggedAt,
                dayKey: dayKey,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WaterLogsTable, WaterLogRow>(table),
                  BaseReferences<_$AppDatabase, $WaterLogsTable, WaterLogRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WaterLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WaterLogsTable,
      WaterLogRow,
      $$WaterLogsTableFilterComposer,
      $$WaterLogsTableOrderingComposer,
      $$WaterLogsTableAnnotationComposer,
      $$WaterLogsTableCreateCompanionBuilder,
      $$WaterLogsTableUpdateCompanionBuilder,
      (
        WaterLogRow,
        BaseReferences<_$AppDatabase, $WaterLogsTable, WaterLogRow>,
      ),
      WaterLogRow,
      PrefetchHooks Function()
    >;
typedef $$DailyStepsTableCreateCompanionBuilder =
    DailyStepsCompanion Function({
      Value<int> dayKey,
      required int steps,
      required int updatedAt,
    });
typedef $$DailyStepsTableUpdateCompanionBuilder =
    DailyStepsCompanion Function({
      Value<int> dayKey,
      Value<int> steps,
      Value<int> updatedAt,
    });

class $$DailyStepsTableFilterComposer
    extends Composer<_$AppDatabase, $DailyStepsTable> {
  $$DailyStepsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get dayKey => $composableBuilder(
    column: $table.dayKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get steps => $composableBuilder(
    column: $table.steps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyStepsTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyStepsTable> {
  $$DailyStepsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get dayKey => $composableBuilder(
    column: $table.dayKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get steps => $composableBuilder(
    column: $table.steps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyStepsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyStepsTable> {
  $$DailyStepsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get dayKey =>
      $composableBuilder(column: $table.dayKey, builder: (column) => column);

  GeneratedColumn<int> get steps =>
      $composableBuilder(column: $table.steps, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$DailyStepsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailyStepsTable,
          DailyStepsRow,
          $$DailyStepsTableFilterComposer,
          $$DailyStepsTableOrderingComposer,
          $$DailyStepsTableAnnotationComposer,
          $$DailyStepsTableCreateCompanionBuilder,
          $$DailyStepsTableUpdateCompanionBuilder,
          (
            DailyStepsRow,
            BaseReferences<_$AppDatabase, $DailyStepsTable, DailyStepsRow>,
          ),
          DailyStepsRow,
          PrefetchHooks Function()
        > {
  $$DailyStepsTableTableManager(_$AppDatabase db, $DailyStepsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyStepsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyStepsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyStepsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> dayKey = const Value.absent(),
                Value<int> steps = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
              }) => DailyStepsCompanion(
                dayKey: dayKey,
                steps: steps,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> dayKey = const Value.absent(),
                required int steps,
                required int updatedAt,
              }) => DailyStepsCompanion.insert(
                dayKey: dayKey,
                steps: steps,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DailyStepsTable, DailyStepsRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DailyStepsTable,
                    DailyStepsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyStepsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailyStepsTable,
      DailyStepsRow,
      $$DailyStepsTableFilterComposer,
      $$DailyStepsTableOrderingComposer,
      $$DailyStepsTableAnnotationComposer,
      $$DailyStepsTableCreateCompanionBuilder,
      $$DailyStepsTableUpdateCompanionBuilder,
      (
        DailyStepsRow,
        BaseReferences<_$AppDatabase, $DailyStepsTable, DailyStepsRow>,
      ),
      DailyStepsRow,
      PrefetchHooks Function()
    >;
typedef $$StepEntriesTableCreateCompanionBuilder =
    StepEntriesCompanion Function({
      required int createdAt,
      required int updatedAt,
      Value<int> id,
      required int dayKey,
      required int steps,
    });
typedef $$StepEntriesTableUpdateCompanionBuilder =
    StepEntriesCompanion Function({
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> id,
      Value<int> dayKey,
      Value<int> steps,
    });

class $$StepEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $StepEntriesTable> {
  $$StepEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dayKey => $composableBuilder(
    column: $table.dayKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get steps => $composableBuilder(
    column: $table.steps,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StepEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $StepEntriesTable> {
  $$StepEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dayKey => $composableBuilder(
    column: $table.dayKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get steps => $composableBuilder(
    column: $table.steps,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StepEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $StepEntriesTable> {
  $$StepEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get dayKey =>
      $composableBuilder(column: $table.dayKey, builder: (column) => column);

  GeneratedColumn<int> get steps =>
      $composableBuilder(column: $table.steps, builder: (column) => column);
}

class $$StepEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StepEntriesTable,
          StepEntryRow,
          $$StepEntriesTableFilterComposer,
          $$StepEntriesTableOrderingComposer,
          $$StepEntriesTableAnnotationComposer,
          $$StepEntriesTableCreateCompanionBuilder,
          $$StepEntriesTableUpdateCompanionBuilder,
          (
            StepEntryRow,
            BaseReferences<_$AppDatabase, $StepEntriesTable, StepEntryRow>,
          ),
          StepEntryRow,
          PrefetchHooks Function()
        > {
  $$StepEntriesTableTableManager(_$AppDatabase db, $StepEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StepEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StepEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StepEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int> dayKey = const Value.absent(),
                Value<int> steps = const Value.absent(),
              }) => StepEntriesCompanion(
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                dayKey: dayKey,
                steps: steps,
              ),
          createCompanionCallback:
              ({
                required int createdAt,
                required int updatedAt,
                Value<int> id = const Value.absent(),
                required int dayKey,
                required int steps,
              }) => StepEntriesCompanion.insert(
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                dayKey: dayKey,
                steps: steps,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StepEntriesTable, StepEntryRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $StepEntriesTable,
                    StepEntryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StepEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StepEntriesTable,
      StepEntryRow,
      $$StepEntriesTableFilterComposer,
      $$StepEntriesTableOrderingComposer,
      $$StepEntriesTableAnnotationComposer,
      $$StepEntriesTableCreateCompanionBuilder,
      $$StepEntriesTableUpdateCompanionBuilder,
      (
        StepEntryRow,
        BaseReferences<_$AppDatabase, $StepEntriesTable, StepEntryRow>,
      ),
      StepEntryRow,
      PrefetchHooks Function()
    >;
typedef $$WeightLogsTableCreateCompanionBuilder =
    WeightLogsCompanion Function({
      required int createdAt,
      required int updatedAt,
      Value<int> id,
      required double weightKg,
      required int loggedAt,
      required int dayKey,
      Value<String?> notes,
    });
typedef $$WeightLogsTableUpdateCompanionBuilder =
    WeightLogsCompanion Function({
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> id,
      Value<double> weightKg,
      Value<int> loggedAt,
      Value<int> dayKey,
      Value<String?> notes,
    });

class $$WeightLogsTableFilterComposer
    extends Composer<_$AppDatabase, $WeightLogsTable> {
  $$WeightLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get loggedAt => $composableBuilder(
    column: $table.loggedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dayKey => $composableBuilder(
    column: $table.dayKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WeightLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $WeightLogsTable> {
  $$WeightLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get loggedAt => $composableBuilder(
    column: $table.loggedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dayKey => $composableBuilder(
    column: $table.dayKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WeightLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WeightLogsTable> {
  $$WeightLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<int> get loggedAt =>
      $composableBuilder(column: $table.loggedAt, builder: (column) => column);

  GeneratedColumn<int> get dayKey =>
      $composableBuilder(column: $table.dayKey, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$WeightLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WeightLogsTable,
          WeightLogRow,
          $$WeightLogsTableFilterComposer,
          $$WeightLogsTableOrderingComposer,
          $$WeightLogsTableAnnotationComposer,
          $$WeightLogsTableCreateCompanionBuilder,
          $$WeightLogsTableUpdateCompanionBuilder,
          (
            WeightLogRow,
            BaseReferences<_$AppDatabase, $WeightLogsTable, WeightLogRow>,
          ),
          WeightLogRow,
          PrefetchHooks Function()
        > {
  $$WeightLogsTableTableManager(_$AppDatabase db, $WeightLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WeightLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WeightLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WeightLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<double> weightKg = const Value.absent(),
                Value<int> loggedAt = const Value.absent(),
                Value<int> dayKey = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => WeightLogsCompanion(
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                weightKg: weightKg,
                loggedAt: loggedAt,
                dayKey: dayKey,
                notes: notes,
              ),
          createCompanionCallback:
              ({
                required int createdAt,
                required int updatedAt,
                Value<int> id = const Value.absent(),
                required double weightKg,
                required int loggedAt,
                required int dayKey,
                Value<String?> notes = const Value.absent(),
              }) => WeightLogsCompanion.insert(
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                weightKg: weightKg,
                loggedAt: loggedAt,
                dayKey: dayKey,
                notes: notes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WeightLogsTable, WeightLogRow>(table),
                  BaseReferences<_$AppDatabase, $WeightLogsTable, WeightLogRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WeightLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WeightLogsTable,
      WeightLogRow,
      $$WeightLogsTableFilterComposer,
      $$WeightLogsTableOrderingComposer,
      $$WeightLogsTableAnnotationComposer,
      $$WeightLogsTableCreateCompanionBuilder,
      $$WeightLogsTableUpdateCompanionBuilder,
      (
        WeightLogRow,
        BaseReferences<_$AppDatabase, $WeightLogsTable, WeightLogRow>,
      ),
      WeightLogRow,
      PrefetchHooks Function()
    >;
typedef $$BodyMeasurementsTableCreateCompanionBuilder =
    BodyMeasurementsCompanion Function({
      required int createdAt,
      required int updatedAt,
      Value<int> id,
      required int measuredAt,
      required int dayKey,
      required MeasurementType typeKey,
      Value<String?> customName,
      required double valueCm,
      Value<String?> notes,
    });
typedef $$BodyMeasurementsTableUpdateCompanionBuilder =
    BodyMeasurementsCompanion Function({
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> id,
      Value<int> measuredAt,
      Value<int> dayKey,
      Value<MeasurementType> typeKey,
      Value<String?> customName,
      Value<double> valueCm,
      Value<String?> notes,
    });

class $$BodyMeasurementsTableFilterComposer
    extends Composer<_$AppDatabase, $BodyMeasurementsTable> {
  $$BodyMeasurementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get measuredAt => $composableBuilder(
    column: $table.measuredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dayKey => $composableBuilder(
    column: $table.dayKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MeasurementType, MeasurementType, String>
  get typeKey => $composableBuilder(
    column: $table.typeKey,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get customName => $composableBuilder(
    column: $table.customName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get valueCm => $composableBuilder(
    column: $table.valueCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BodyMeasurementsTableOrderingComposer
    extends Composer<_$AppDatabase, $BodyMeasurementsTable> {
  $$BodyMeasurementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get measuredAt => $composableBuilder(
    column: $table.measuredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dayKey => $composableBuilder(
    column: $table.dayKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get typeKey => $composableBuilder(
    column: $table.typeKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customName => $composableBuilder(
    column: $table.customName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get valueCm => $composableBuilder(
    column: $table.valueCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BodyMeasurementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BodyMeasurementsTable> {
  $$BodyMeasurementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get measuredAt => $composableBuilder(
    column: $table.measuredAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dayKey =>
      $composableBuilder(column: $table.dayKey, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MeasurementType, String> get typeKey =>
      $composableBuilder(column: $table.typeKey, builder: (column) => column);

  GeneratedColumn<String> get customName => $composableBuilder(
    column: $table.customName,
    builder: (column) => column,
  );

  GeneratedColumn<double> get valueCm =>
      $composableBuilder(column: $table.valueCm, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$BodyMeasurementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BodyMeasurementsTable,
          BodyMeasurementRow,
          $$BodyMeasurementsTableFilterComposer,
          $$BodyMeasurementsTableOrderingComposer,
          $$BodyMeasurementsTableAnnotationComposer,
          $$BodyMeasurementsTableCreateCompanionBuilder,
          $$BodyMeasurementsTableUpdateCompanionBuilder,
          (
            BodyMeasurementRow,
            BaseReferences<
              _$AppDatabase,
              $BodyMeasurementsTable,
              BodyMeasurementRow
            >,
          ),
          BodyMeasurementRow,
          PrefetchHooks Function()
        > {
  $$BodyMeasurementsTableTableManager(
    _$AppDatabase db,
    $BodyMeasurementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BodyMeasurementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BodyMeasurementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BodyMeasurementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int> measuredAt = const Value.absent(),
                Value<int> dayKey = const Value.absent(),
                Value<MeasurementType> typeKey = const Value.absent(),
                Value<String?> customName = const Value.absent(),
                Value<double> valueCm = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => BodyMeasurementsCompanion(
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                measuredAt: measuredAt,
                dayKey: dayKey,
                typeKey: typeKey,
                customName: customName,
                valueCm: valueCm,
                notes: notes,
              ),
          createCompanionCallback:
              ({
                required int createdAt,
                required int updatedAt,
                Value<int> id = const Value.absent(),
                required int measuredAt,
                required int dayKey,
                required MeasurementType typeKey,
                Value<String?> customName = const Value.absent(),
                required double valueCm,
                Value<String?> notes = const Value.absent(),
              }) => BodyMeasurementsCompanion.insert(
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                measuredAt: measuredAt,
                dayKey: dayKey,
                typeKey: typeKey,
                customName: customName,
                valueCm: valueCm,
                notes: notes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BodyMeasurementsTable, BodyMeasurementRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $BodyMeasurementsTable,
                    BodyMeasurementRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BodyMeasurementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BodyMeasurementsTable,
      BodyMeasurementRow,
      $$BodyMeasurementsTableFilterComposer,
      $$BodyMeasurementsTableOrderingComposer,
      $$BodyMeasurementsTableAnnotationComposer,
      $$BodyMeasurementsTableCreateCompanionBuilder,
      $$BodyMeasurementsTableUpdateCompanionBuilder,
      (
        BodyMeasurementRow,
        BaseReferences<
          _$AppDatabase,
          $BodyMeasurementsTable,
          BodyMeasurementRow
        >,
      ),
      BodyMeasurementRow,
      PrefetchHooks Function()
    >;
typedef $$UserNutritionProfileTableCreateCompanionBuilder =
    UserNutritionProfileCompanion Function({
      Value<int> id,
      Value<double?> heightCm,
      Value<double?> targetWeightKg,
      Value<int?> birthYear,
      required int updatedAt,
    });
typedef $$UserNutritionProfileTableUpdateCompanionBuilder =
    UserNutritionProfileCompanion Function({
      Value<int> id,
      Value<double?> heightCm,
      Value<double?> targetWeightKg,
      Value<int?> birthYear,
      Value<int> updatedAt,
    });

class $$UserNutritionProfileTableFilterComposer
    extends Composer<_$AppDatabase, $UserNutritionProfileTable> {
  $$UserNutritionProfileTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get heightCm => $composableBuilder(
    column: $table.heightCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get targetWeightKg => $composableBuilder(
    column: $table.targetWeightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get birthYear => $composableBuilder(
    column: $table.birthYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserNutritionProfileTableOrderingComposer
    extends Composer<_$AppDatabase, $UserNutritionProfileTable> {
  $$UserNutritionProfileTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get heightCm => $composableBuilder(
    column: $table.heightCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get targetWeightKg => $composableBuilder(
    column: $table.targetWeightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get birthYear => $composableBuilder(
    column: $table.birthYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserNutritionProfileTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserNutritionProfileTable> {
  $$UserNutritionProfileTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get heightCm =>
      $composableBuilder(column: $table.heightCm, builder: (column) => column);

  GeneratedColumn<double> get targetWeightKg => $composableBuilder(
    column: $table.targetWeightKg,
    builder: (column) => column,
  );

  GeneratedColumn<int> get birthYear =>
      $composableBuilder(column: $table.birthYear, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$UserNutritionProfileTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserNutritionProfileTable,
          UserNutritionProfileRow,
          $$UserNutritionProfileTableFilterComposer,
          $$UserNutritionProfileTableOrderingComposer,
          $$UserNutritionProfileTableAnnotationComposer,
          $$UserNutritionProfileTableCreateCompanionBuilder,
          $$UserNutritionProfileTableUpdateCompanionBuilder,
          (
            UserNutritionProfileRow,
            BaseReferences<
              _$AppDatabase,
              $UserNutritionProfileTable,
              UserNutritionProfileRow
            >,
          ),
          UserNutritionProfileRow,
          PrefetchHooks Function()
        > {
  $$UserNutritionProfileTableTableManager(
    _$AppDatabase db,
    $UserNutritionProfileTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserNutritionProfileTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserNutritionProfileTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$UserNutritionProfileTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<double?> heightCm = const Value.absent(),
                Value<double?> targetWeightKg = const Value.absent(),
                Value<int?> birthYear = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
              }) => UserNutritionProfileCompanion(
                id: id,
                heightCm: heightCm,
                targetWeightKg: targetWeightKg,
                birthYear: birthYear,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<double?> heightCm = const Value.absent(),
                Value<double?> targetWeightKg = const Value.absent(),
                Value<int?> birthYear = const Value.absent(),
                required int updatedAt,
              }) => UserNutritionProfileCompanion.insert(
                id: id,
                heightCm: heightCm,
                targetWeightKg: targetWeightKg,
                birthYear: birthYear,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $UserNutritionProfileTable,
                    UserNutritionProfileRow
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $UserNutritionProfileTable,
                    UserNutritionProfileRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserNutritionProfileTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserNutritionProfileTable,
      UserNutritionProfileRow,
      $$UserNutritionProfileTableFilterComposer,
      $$UserNutritionProfileTableOrderingComposer,
      $$UserNutritionProfileTableAnnotationComposer,
      $$UserNutritionProfileTableCreateCompanionBuilder,
      $$UserNutritionProfileTableUpdateCompanionBuilder,
      (
        UserNutritionProfileRow,
        BaseReferences<
          _$AppDatabase,
          $UserNutritionProfileTable,
          UserNutritionProfileRow
        >,
      ),
      UserNutritionProfileRow,
      PrefetchHooks Function()
    >;
typedef $$RemindersTableCreateCompanionBuilder =
    RemindersCompanion Function({
      required int createdAt,
      required int updatedAt,
      Value<int> id,
      required String title,
      Value<String?> body,
      required int hour,
      required int minute,
      required ReminderRepeat repeat,
      Value<int> weekdaysMask,
      Value<int?> onceDayKey,
      required ReminderKind kind,
      Value<bool> enabled,
      Value<String?> soundUri,
      Value<String?> soundName,
    });
typedef $$RemindersTableUpdateCompanionBuilder =
    RemindersCompanion Function({
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> id,
      Value<String> title,
      Value<String?> body,
      Value<int> hour,
      Value<int> minute,
      Value<ReminderRepeat> repeat,
      Value<int> weekdaysMask,
      Value<int?> onceDayKey,
      Value<ReminderKind> kind,
      Value<bool> enabled,
      Value<String?> soundUri,
      Value<String?> soundName,
    });

class $$RemindersTableFilterComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hour => $composableBuilder(
    column: $table.hour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minute => $composableBuilder(
    column: $table.minute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ReminderRepeat, ReminderRepeat, String>
  get repeat => $composableBuilder(
    column: $table.repeat,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get weekdaysMask => $composableBuilder(
    column: $table.weekdaysMask,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get onceDayKey => $composableBuilder(
    column: $table.onceDayKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ReminderKind, ReminderKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get soundUri => $composableBuilder(
    column: $table.soundUri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get soundName => $composableBuilder(
    column: $table.soundName,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RemindersTableOrderingComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hour => $composableBuilder(
    column: $table.hour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minute => $composableBuilder(
    column: $table.minute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get repeat => $composableBuilder(
    column: $table.repeat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekdaysMask => $composableBuilder(
    column: $table.weekdaysMask,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get onceDayKey => $composableBuilder(
    column: $table.onceDayKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get soundUri => $composableBuilder(
    column: $table.soundUri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get soundName => $composableBuilder(
    column: $table.soundName,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RemindersTableAnnotationComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<int> get hour =>
      $composableBuilder(column: $table.hour, builder: (column) => column);

  GeneratedColumn<int> get minute =>
      $composableBuilder(column: $table.minute, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ReminderRepeat, String> get repeat =>
      $composableBuilder(column: $table.repeat, builder: (column) => column);

  GeneratedColumn<int> get weekdaysMask => $composableBuilder(
    column: $table.weekdaysMask,
    builder: (column) => column,
  );

  GeneratedColumn<int> get onceDayKey => $composableBuilder(
    column: $table.onceDayKey,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ReminderKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<String> get soundUri =>
      $composableBuilder(column: $table.soundUri, builder: (column) => column);

  GeneratedColumn<String> get soundName =>
      $composableBuilder(column: $table.soundName, builder: (column) => column);
}

class $$RemindersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RemindersTable,
          ReminderRow,
          $$RemindersTableFilterComposer,
          $$RemindersTableOrderingComposer,
          $$RemindersTableAnnotationComposer,
          $$RemindersTableCreateCompanionBuilder,
          $$RemindersTableUpdateCompanionBuilder,
          (
            ReminderRow,
            BaseReferences<_$AppDatabase, $RemindersTable, ReminderRow>,
          ),
          ReminderRow,
          PrefetchHooks Function()
        > {
  $$RemindersTableTableManager(_$AppDatabase db, $RemindersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RemindersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RemindersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RemindersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> body = const Value.absent(),
                Value<int> hour = const Value.absent(),
                Value<int> minute = const Value.absent(),
                Value<ReminderRepeat> repeat = const Value.absent(),
                Value<int> weekdaysMask = const Value.absent(),
                Value<int?> onceDayKey = const Value.absent(),
                Value<ReminderKind> kind = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<String?> soundUri = const Value.absent(),
                Value<String?> soundName = const Value.absent(),
              }) => RemindersCompanion(
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                title: title,
                body: body,
                hour: hour,
                minute: minute,
                repeat: repeat,
                weekdaysMask: weekdaysMask,
                onceDayKey: onceDayKey,
                kind: kind,
                enabled: enabled,
                soundUri: soundUri,
                soundName: soundName,
              ),
          createCompanionCallback:
              ({
                required int createdAt,
                required int updatedAt,
                Value<int> id = const Value.absent(),
                required String title,
                Value<String?> body = const Value.absent(),
                required int hour,
                required int minute,
                required ReminderRepeat repeat,
                Value<int> weekdaysMask = const Value.absent(),
                Value<int?> onceDayKey = const Value.absent(),
                required ReminderKind kind,
                Value<bool> enabled = const Value.absent(),
                Value<String?> soundUri = const Value.absent(),
                Value<String?> soundName = const Value.absent(),
              }) => RemindersCompanion.insert(
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                title: title,
                body: body,
                hour: hour,
                minute: minute,
                repeat: repeat,
                weekdaysMask: weekdaysMask,
                onceDayKey: onceDayKey,
                kind: kind,
                enabled: enabled,
                soundUri: soundUri,
                soundName: soundName,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RemindersTable, ReminderRow>(table),
                  BaseReferences<_$AppDatabase, $RemindersTable, ReminderRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RemindersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RemindersTable,
      ReminderRow,
      $$RemindersTableFilterComposer,
      $$RemindersTableOrderingComposer,
      $$RemindersTableAnnotationComposer,
      $$RemindersTableCreateCompanionBuilder,
      $$RemindersTableUpdateCompanionBuilder,
      (
        ReminderRow,
        BaseReferences<_$AppDatabase, $RemindersTable, ReminderRow>,
      ),
      ReminderRow,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSettingRow,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSettingRow,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingRow>,
          ),
          AppSettingRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSettingRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AppSettingsTable,
                    AppSettingRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSettingRow,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSettingRow,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingRow>,
      ),
      AppSettingRow,
      PrefetchHooks Function()
    >;
typedef $$MealPlansTableCreateCompanionBuilder =
    MealPlansCompanion Function({
      required int createdAt,
      required int updatedAt,
      Value<int> id,
      required int dayKey,
      Value<String?> notes,
    });
typedef $$MealPlansTableUpdateCompanionBuilder =
    MealPlansCompanion Function({
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> id,
      Value<int> dayKey,
      Value<String?> notes,
    });

final class $$MealPlansTableReferences
    extends BaseReferences<_$AppDatabase, $MealPlansTable, MealPlanRow> {
  $$MealPlansTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MealPlanItemsTable, List<MealPlanItemRow>>
  _mealPlanItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.mealPlanItems,
    aliasName: 'meal_plans__id__meal_plan_items__plan_id',
  );

  $$MealPlanItemsTableProcessedTableManager get mealPlanItemsRefs {
    final manager = $$MealPlanItemsTableTableManager(
      $_db,
      $_db.mealPlanItems,
    ).filter((f) => f.planId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_mealPlanItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MealPlansTableFilterComposer
    extends Composer<_$AppDatabase, $MealPlansTable> {
  $$MealPlansTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dayKey => $composableBuilder(
    column: $table.dayKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> mealPlanItemsRefs(
    Expression<bool> Function($$MealPlanItemsTableFilterComposer f) f,
  ) {
    final $$MealPlanItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mealPlanItems,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealPlanItemsTableFilterComposer(
            $db: $db,
            $table: $db.mealPlanItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MealPlansTableOrderingComposer
    extends Composer<_$AppDatabase, $MealPlansTable> {
  $$MealPlansTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dayKey => $composableBuilder(
    column: $table.dayKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MealPlansTableAnnotationComposer
    extends Composer<_$AppDatabase, $MealPlansTable> {
  $$MealPlansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get dayKey =>
      $composableBuilder(column: $table.dayKey, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  Expression<T> mealPlanItemsRefs<T extends Object>(
    Expression<T> Function($$MealPlanItemsTableAnnotationComposer a) f,
  ) {
    final $$MealPlanItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mealPlanItems,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealPlanItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.mealPlanItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MealPlansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MealPlansTable,
          MealPlanRow,
          $$MealPlansTableFilterComposer,
          $$MealPlansTableOrderingComposer,
          $$MealPlansTableAnnotationComposer,
          $$MealPlansTableCreateCompanionBuilder,
          $$MealPlansTableUpdateCompanionBuilder,
          (MealPlanRow, $$MealPlansTableReferences),
          MealPlanRow,
          PrefetchHooks Function({bool mealPlanItemsRefs})
        > {
  $$MealPlansTableTableManager(_$AppDatabase db, $MealPlansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MealPlansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MealPlansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MealPlansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int> dayKey = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => MealPlansCompanion(
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                dayKey: dayKey,
                notes: notes,
              ),
          createCompanionCallback:
              ({
                required int createdAt,
                required int updatedAt,
                Value<int> id = const Value.absent(),
                required int dayKey,
                Value<String?> notes = const Value.absent(),
              }) => MealPlansCompanion.insert(
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                dayKey: dayKey,
                notes: notes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MealPlansTable, MealPlanRow>(table),
                  $$MealPlansTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({mealPlanItemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (mealPlanItemsRefs) db.mealPlanItems,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (mealPlanItemsRefs)
                    await $_getPrefetchedDataByColumns<
                      MealPlanRow,
                      $MealPlansTable,
                      MealPlanItemRow,
                      $MealPlanItemsTable
                    >(
                      currentTable: table,
                      referencedTable: $$MealPlansTableReferences
                          ._mealPlanItemsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$MealPlansTableReferences(
                            db,
                            table,
                            p0,
                          ).mealPlanItemsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'plan_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$MealPlansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MealPlansTable,
      MealPlanRow,
      $$MealPlansTableFilterComposer,
      $$MealPlansTableOrderingComposer,
      $$MealPlansTableAnnotationComposer,
      $$MealPlansTableCreateCompanionBuilder,
      $$MealPlansTableUpdateCompanionBuilder,
      (MealPlanRow, $$MealPlansTableReferences),
      MealPlanRow,
      PrefetchHooks Function({bool mealPlanItemsRefs})
    >;
typedef $$MealPlanItemsTableCreateCompanionBuilder =
    MealPlanItemsCompanion Function({
      Value<double?> referenceAmount,
      Value<NutritionUnit?> referenceUnit,
      Value<double?> servingSizeGrams,
      Value<double?> calories,
      Value<double?> protein,
      Value<double?> carbs,
      Value<double?> fat,
      Value<double?> fiber,
      Value<double?> sugar,
      Value<double?> sodium,
      Value<double?> cholesterol,
      Value<double?> caloriesTotal,
      Value<double?> proteinTotal,
      Value<double?> carbsTotal,
      Value<double?> fatTotal,
      Value<double?> fiberTotal,
      Value<double?> sugarTotal,
      Value<double?> sodiumTotal,
      Value<double?> cholesterolTotal,
      required int createdAt,
      required int updatedAt,
      Value<int> id,
      required int planId,
      Value<int?> templateId,
      required MealType mealType,
      required String title,
      Value<double?> plannedQuantity,
      Value<NutritionUnit?> plannedUnit,
      Value<MealPlanItemStatus> status,
      Value<int?> consumedEntryId,
      Value<int> sortOrder,
    });
typedef $$MealPlanItemsTableUpdateCompanionBuilder =
    MealPlanItemsCompanion Function({
      Value<double?> referenceAmount,
      Value<NutritionUnit?> referenceUnit,
      Value<double?> servingSizeGrams,
      Value<double?> calories,
      Value<double?> protein,
      Value<double?> carbs,
      Value<double?> fat,
      Value<double?> fiber,
      Value<double?> sugar,
      Value<double?> sodium,
      Value<double?> cholesterol,
      Value<double?> caloriesTotal,
      Value<double?> proteinTotal,
      Value<double?> carbsTotal,
      Value<double?> fatTotal,
      Value<double?> fiberTotal,
      Value<double?> sugarTotal,
      Value<double?> sodiumTotal,
      Value<double?> cholesterolTotal,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> id,
      Value<int> planId,
      Value<int?> templateId,
      Value<MealType> mealType,
      Value<String> title,
      Value<double?> plannedQuantity,
      Value<NutritionUnit?> plannedUnit,
      Value<MealPlanItemStatus> status,
      Value<int?> consumedEntryId,
      Value<int> sortOrder,
    });

final class $$MealPlanItemsTableReferences
    extends
        BaseReferences<_$AppDatabase, $MealPlanItemsTable, MealPlanItemRow> {
  $$MealPlanItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MealPlansTable _planIdTable(_$AppDatabase db) =>
      db.mealPlans.createAlias('meal_plan_items__plan_id__meal_plans__id');

  $$MealPlansTableProcessedTableManager get planId {
    final $_column = $_itemColumn<int>('plan_id')!;

    final manager = $$MealPlansTableTableManager(
      $_db,
      $_db.mealPlans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_planIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $FoodTemplatesTable _templateIdTable(_$AppDatabase db) => db
      .foodTemplates
      .createAlias('meal_plan_items__template_id__food_templates__id');

  $$FoodTemplatesTableProcessedTableManager? get templateId {
    final $_column = $_itemColumn<int>('template_id');
    if ($_column == null) return null;
    final manager = $$FoodTemplatesTableTableManager(
      $_db,
      $_db.foodTemplates,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_templateIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $FoodEntriesTable _consumedEntryIdTable(_$AppDatabase db) => db
      .foodEntries
      .createAlias('meal_plan_items__consumed_entry_id__food_entries__id');

  $$FoodEntriesTableProcessedTableManager? get consumedEntryId {
    final $_column = $_itemColumn<int>('consumed_entry_id');
    if ($_column == null) return null;
    final manager = $$FoodEntriesTableTableManager(
      $_db,
      $_db.foodEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_consumedEntryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MealPlanItemsTableFilterComposer
    extends Composer<_$AppDatabase, $MealPlanItemsTable> {
  $$MealPlanItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<double> get referenceAmount => $composableBuilder(
    column: $table.referenceAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<NutritionUnit?, NutritionUnit, String>
  get referenceUnit => $composableBuilder(
    column: $table.referenceUnit,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<double> get servingSizeGrams => $composableBuilder(
    column: $table.servingSizeGrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get calories => $composableBuilder(
    column: $table.calories,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get protein => $composableBuilder(
    column: $table.protein,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get carbs => $composableBuilder(
    column: $table.carbs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fat => $composableBuilder(
    column: $table.fat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fiber => $composableBuilder(
    column: $table.fiber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sugar => $composableBuilder(
    column: $table.sugar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sodium => $composableBuilder(
    column: $table.sodium,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cholesterol => $composableBuilder(
    column: $table.cholesterol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get caloriesTotal => $composableBuilder(
    column: $table.caloriesTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get proteinTotal => $composableBuilder(
    column: $table.proteinTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get carbsTotal => $composableBuilder(
    column: $table.carbsTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fatTotal => $composableBuilder(
    column: $table.fatTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fiberTotal => $composableBuilder(
    column: $table.fiberTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sugarTotal => $composableBuilder(
    column: $table.sugarTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sodiumTotal => $composableBuilder(
    column: $table.sodiumTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cholesterolTotal => $composableBuilder(
    column: $table.cholesterolTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MealType, MealType, String> get mealType =>
      $composableBuilder(
        column: $table.mealType,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get plannedQuantity => $composableBuilder(
    column: $table.plannedQuantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<NutritionUnit?, NutritionUnit, String>
  get plannedUnit => $composableBuilder(
    column: $table.plannedUnit,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<MealPlanItemStatus, MealPlanItemStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$MealPlansTableFilterComposer get planId {
    final $$MealPlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.mealPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealPlansTableFilterComposer(
            $db: $db,
            $table: $db.mealPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FoodTemplatesTableFilterComposer get templateId {
    final $$FoodTemplatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.templateId,
      referencedTable: $db.foodTemplates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodTemplatesTableFilterComposer(
            $db: $db,
            $table: $db.foodTemplates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FoodEntriesTableFilterComposer get consumedEntryId {
    final $$FoodEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.consumedEntryId,
      referencedTable: $db.foodEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodEntriesTableFilterComposer(
            $db: $db,
            $table: $db.foodEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MealPlanItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $MealPlanItemsTable> {
  $$MealPlanItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<double> get referenceAmount => $composableBuilder(
    column: $table.referenceAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referenceUnit => $composableBuilder(
    column: $table.referenceUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get servingSizeGrams => $composableBuilder(
    column: $table.servingSizeGrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get calories => $composableBuilder(
    column: $table.calories,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get protein => $composableBuilder(
    column: $table.protein,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get carbs => $composableBuilder(
    column: $table.carbs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fat => $composableBuilder(
    column: $table.fat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fiber => $composableBuilder(
    column: $table.fiber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sugar => $composableBuilder(
    column: $table.sugar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sodium => $composableBuilder(
    column: $table.sodium,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cholesterol => $composableBuilder(
    column: $table.cholesterol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get caloriesTotal => $composableBuilder(
    column: $table.caloriesTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get proteinTotal => $composableBuilder(
    column: $table.proteinTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get carbsTotal => $composableBuilder(
    column: $table.carbsTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fatTotal => $composableBuilder(
    column: $table.fatTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fiberTotal => $composableBuilder(
    column: $table.fiberTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sugarTotal => $composableBuilder(
    column: $table.sugarTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sodiumTotal => $composableBuilder(
    column: $table.sodiumTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cholesterolTotal => $composableBuilder(
    column: $table.cholesterolTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mealType => $composableBuilder(
    column: $table.mealType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get plannedQuantity => $composableBuilder(
    column: $table.plannedQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get plannedUnit => $composableBuilder(
    column: $table.plannedUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$MealPlansTableOrderingComposer get planId {
    final $$MealPlansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.mealPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealPlansTableOrderingComposer(
            $db: $db,
            $table: $db.mealPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FoodTemplatesTableOrderingComposer get templateId {
    final $$FoodTemplatesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.templateId,
      referencedTable: $db.foodTemplates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodTemplatesTableOrderingComposer(
            $db: $db,
            $table: $db.foodTemplates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FoodEntriesTableOrderingComposer get consumedEntryId {
    final $$FoodEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.consumedEntryId,
      referencedTable: $db.foodEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.foodEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MealPlanItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MealPlanItemsTable> {
  $$MealPlanItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<double> get referenceAmount => $composableBuilder(
    column: $table.referenceAmount,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<NutritionUnit?, String> get referenceUnit =>
      $composableBuilder(
        column: $table.referenceUnit,
        builder: (column) => column,
      );

  GeneratedColumn<double> get servingSizeGrams => $composableBuilder(
    column: $table.servingSizeGrams,
    builder: (column) => column,
  );

  GeneratedColumn<double> get calories =>
      $composableBuilder(column: $table.calories, builder: (column) => column);

  GeneratedColumn<double> get protein =>
      $composableBuilder(column: $table.protein, builder: (column) => column);

  GeneratedColumn<double> get carbs =>
      $composableBuilder(column: $table.carbs, builder: (column) => column);

  GeneratedColumn<double> get fat =>
      $composableBuilder(column: $table.fat, builder: (column) => column);

  GeneratedColumn<double> get fiber =>
      $composableBuilder(column: $table.fiber, builder: (column) => column);

  GeneratedColumn<double> get sugar =>
      $composableBuilder(column: $table.sugar, builder: (column) => column);

  GeneratedColumn<double> get sodium =>
      $composableBuilder(column: $table.sodium, builder: (column) => column);

  GeneratedColumn<double> get cholesterol => $composableBuilder(
    column: $table.cholesterol,
    builder: (column) => column,
  );

  GeneratedColumn<double> get caloriesTotal => $composableBuilder(
    column: $table.caloriesTotal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get proteinTotal => $composableBuilder(
    column: $table.proteinTotal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get carbsTotal => $composableBuilder(
    column: $table.carbsTotal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get fatTotal =>
      $composableBuilder(column: $table.fatTotal, builder: (column) => column);

  GeneratedColumn<double> get fiberTotal => $composableBuilder(
    column: $table.fiberTotal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get sugarTotal => $composableBuilder(
    column: $table.sugarTotal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get sodiumTotal => $composableBuilder(
    column: $table.sodiumTotal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get cholesterolTotal => $composableBuilder(
    column: $table.cholesterolTotal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MealType, String> get mealType =>
      $composableBuilder(column: $table.mealType, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<double> get plannedQuantity => $composableBuilder(
    column: $table.plannedQuantity,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<NutritionUnit?, String> get plannedUnit =>
      $composableBuilder(
        column: $table.plannedUnit,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<MealPlanItemStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  $$MealPlansTableAnnotationComposer get planId {
    final $$MealPlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.mealPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealPlansTableAnnotationComposer(
            $db: $db,
            $table: $db.mealPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FoodTemplatesTableAnnotationComposer get templateId {
    final $$FoodTemplatesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.templateId,
      referencedTable: $db.foodTemplates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodTemplatesTableAnnotationComposer(
            $db: $db,
            $table: $db.foodTemplates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FoodEntriesTableAnnotationComposer get consumedEntryId {
    final $$FoodEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.consumedEntryId,
      referencedTable: $db.foodEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.foodEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MealPlanItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MealPlanItemsTable,
          MealPlanItemRow,
          $$MealPlanItemsTableFilterComposer,
          $$MealPlanItemsTableOrderingComposer,
          $$MealPlanItemsTableAnnotationComposer,
          $$MealPlanItemsTableCreateCompanionBuilder,
          $$MealPlanItemsTableUpdateCompanionBuilder,
          (MealPlanItemRow, $$MealPlanItemsTableReferences),
          MealPlanItemRow,
          PrefetchHooks Function({
            bool planId,
            bool templateId,
            bool consumedEntryId,
          })
        > {
  $$MealPlanItemsTableTableManager(_$AppDatabase db, $MealPlanItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MealPlanItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MealPlanItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MealPlanItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<double?> referenceAmount = const Value.absent(),
                Value<NutritionUnit?> referenceUnit = const Value.absent(),
                Value<double?> servingSizeGrams = const Value.absent(),
                Value<double?> calories = const Value.absent(),
                Value<double?> protein = const Value.absent(),
                Value<double?> carbs = const Value.absent(),
                Value<double?> fat = const Value.absent(),
                Value<double?> fiber = const Value.absent(),
                Value<double?> sugar = const Value.absent(),
                Value<double?> sodium = const Value.absent(),
                Value<double?> cholesterol = const Value.absent(),
                Value<double?> caloriesTotal = const Value.absent(),
                Value<double?> proteinTotal = const Value.absent(),
                Value<double?> carbsTotal = const Value.absent(),
                Value<double?> fatTotal = const Value.absent(),
                Value<double?> fiberTotal = const Value.absent(),
                Value<double?> sugarTotal = const Value.absent(),
                Value<double?> sodiumTotal = const Value.absent(),
                Value<double?> cholesterolTotal = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int> planId = const Value.absent(),
                Value<int?> templateId = const Value.absent(),
                Value<MealType> mealType = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<double?> plannedQuantity = const Value.absent(),
                Value<NutritionUnit?> plannedUnit = const Value.absent(),
                Value<MealPlanItemStatus> status = const Value.absent(),
                Value<int?> consumedEntryId = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => MealPlanItemsCompanion(
                referenceAmount: referenceAmount,
                referenceUnit: referenceUnit,
                servingSizeGrams: servingSizeGrams,
                calories: calories,
                protein: protein,
                carbs: carbs,
                fat: fat,
                fiber: fiber,
                sugar: sugar,
                sodium: sodium,
                cholesterol: cholesterol,
                caloriesTotal: caloriesTotal,
                proteinTotal: proteinTotal,
                carbsTotal: carbsTotal,
                fatTotal: fatTotal,
                fiberTotal: fiberTotal,
                sugarTotal: sugarTotal,
                sodiumTotal: sodiumTotal,
                cholesterolTotal: cholesterolTotal,
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                planId: planId,
                templateId: templateId,
                mealType: mealType,
                title: title,
                plannedQuantity: plannedQuantity,
                plannedUnit: plannedUnit,
                status: status,
                consumedEntryId: consumedEntryId,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<double?> referenceAmount = const Value.absent(),
                Value<NutritionUnit?> referenceUnit = const Value.absent(),
                Value<double?> servingSizeGrams = const Value.absent(),
                Value<double?> calories = const Value.absent(),
                Value<double?> protein = const Value.absent(),
                Value<double?> carbs = const Value.absent(),
                Value<double?> fat = const Value.absent(),
                Value<double?> fiber = const Value.absent(),
                Value<double?> sugar = const Value.absent(),
                Value<double?> sodium = const Value.absent(),
                Value<double?> cholesterol = const Value.absent(),
                Value<double?> caloriesTotal = const Value.absent(),
                Value<double?> proteinTotal = const Value.absent(),
                Value<double?> carbsTotal = const Value.absent(),
                Value<double?> fatTotal = const Value.absent(),
                Value<double?> fiberTotal = const Value.absent(),
                Value<double?> sugarTotal = const Value.absent(),
                Value<double?> sodiumTotal = const Value.absent(),
                Value<double?> cholesterolTotal = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> id = const Value.absent(),
                required int planId,
                Value<int?> templateId = const Value.absent(),
                required MealType mealType,
                required String title,
                Value<double?> plannedQuantity = const Value.absent(),
                Value<NutritionUnit?> plannedUnit = const Value.absent(),
                Value<MealPlanItemStatus> status = const Value.absent(),
                Value<int?> consumedEntryId = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => MealPlanItemsCompanion.insert(
                referenceAmount: referenceAmount,
                referenceUnit: referenceUnit,
                servingSizeGrams: servingSizeGrams,
                calories: calories,
                protein: protein,
                carbs: carbs,
                fat: fat,
                fiber: fiber,
                sugar: sugar,
                sodium: sodium,
                cholesterol: cholesterol,
                caloriesTotal: caloriesTotal,
                proteinTotal: proteinTotal,
                carbsTotal: carbsTotal,
                fatTotal: fatTotal,
                fiberTotal: fiberTotal,
                sugarTotal: sugarTotal,
                sodiumTotal: sodiumTotal,
                cholesterolTotal: cholesterolTotal,
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                planId: planId,
                templateId: templateId,
                mealType: mealType,
                title: title,
                plannedQuantity: plannedQuantity,
                plannedUnit: plannedUnit,
                status: status,
                consumedEntryId: consumedEntryId,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MealPlanItemsTable, MealPlanItemRow>(table),
                  $$MealPlanItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({planId = false, templateId = false, consumedEntryId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (planId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.planId,
                                    referencedTable:
                                        $$MealPlanItemsTableReferences
                                            ._planIdTable(db),
                                    referencedColumn:
                                        $$MealPlanItemsTableReferences
                                            ._planIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (templateId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.templateId,
                                    referencedTable:
                                        $$MealPlanItemsTableReferences
                                            ._templateIdTable(db),
                                    referencedColumn:
                                        $$MealPlanItemsTableReferences
                                            ._templateIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (consumedEntryId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.consumedEntryId,
                                    referencedTable:
                                        $$MealPlanItemsTableReferences
                                            ._consumedEntryIdTable(db),
                                    referencedColumn:
                                        $$MealPlanItemsTableReferences
                                            ._consumedEntryIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$MealPlanItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MealPlanItemsTable,
      MealPlanItemRow,
      $$MealPlanItemsTableFilterComposer,
      $$MealPlanItemsTableOrderingComposer,
      $$MealPlanItemsTableAnnotationComposer,
      $$MealPlanItemsTableCreateCompanionBuilder,
      $$MealPlanItemsTableUpdateCompanionBuilder,
      (MealPlanItemRow, $$MealPlanItemsTableReferences),
      MealPlanItemRow,
      PrefetchHooks Function({
        bool planId,
        bool templateId,
        bool consumedEntryId,
      })
    >;
typedef $$HealthJournalEntriesTableCreateCompanionBuilder =
    HealthJournalEntriesCompanion Function({
      required int createdAt,
      required int updatedAt,
      Value<int> id,
      required int dayKey,
      Value<int?> hunger,
      Value<int?> energy,
      Value<int?> sleepQuality,
      Value<int?> mood,
      Value<double?> sleepHours,
      Value<String?> notes,
    });
typedef $$HealthJournalEntriesTableUpdateCompanionBuilder =
    HealthJournalEntriesCompanion Function({
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> id,
      Value<int> dayKey,
      Value<int?> hunger,
      Value<int?> energy,
      Value<int?> sleepQuality,
      Value<int?> mood,
      Value<double?> sleepHours,
      Value<String?> notes,
    });

class $$HealthJournalEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $HealthJournalEntriesTable> {
  $$HealthJournalEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dayKey => $composableBuilder(
    column: $table.dayKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hunger => $composableBuilder(
    column: $table.hunger,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get energy => $composableBuilder(
    column: $table.energy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sleepQuality => $composableBuilder(
    column: $table.sleepQuality,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sleepHours => $composableBuilder(
    column: $table.sleepHours,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HealthJournalEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $HealthJournalEntriesTable> {
  $$HealthJournalEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dayKey => $composableBuilder(
    column: $table.dayKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hunger => $composableBuilder(
    column: $table.hunger,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get energy => $composableBuilder(
    column: $table.energy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sleepQuality => $composableBuilder(
    column: $table.sleepQuality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sleepHours => $composableBuilder(
    column: $table.sleepHours,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HealthJournalEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $HealthJournalEntriesTable> {
  $$HealthJournalEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get dayKey =>
      $composableBuilder(column: $table.dayKey, builder: (column) => column);

  GeneratedColumn<int> get hunger =>
      $composableBuilder(column: $table.hunger, builder: (column) => column);

  GeneratedColumn<int> get energy =>
      $composableBuilder(column: $table.energy, builder: (column) => column);

  GeneratedColumn<int> get sleepQuality => $composableBuilder(
    column: $table.sleepQuality,
    builder: (column) => column,
  );

  GeneratedColumn<int> get mood =>
      $composableBuilder(column: $table.mood, builder: (column) => column);

  GeneratedColumn<double> get sleepHours => $composableBuilder(
    column: $table.sleepHours,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$HealthJournalEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HealthJournalEntriesTable,
          HealthJournalEntryRow,
          $$HealthJournalEntriesTableFilterComposer,
          $$HealthJournalEntriesTableOrderingComposer,
          $$HealthJournalEntriesTableAnnotationComposer,
          $$HealthJournalEntriesTableCreateCompanionBuilder,
          $$HealthJournalEntriesTableUpdateCompanionBuilder,
          (
            HealthJournalEntryRow,
            BaseReferences<
              _$AppDatabase,
              $HealthJournalEntriesTable,
              HealthJournalEntryRow
            >,
          ),
          HealthJournalEntryRow,
          PrefetchHooks Function()
        > {
  $$HealthJournalEntriesTableTableManager(
    _$AppDatabase db,
    $HealthJournalEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HealthJournalEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HealthJournalEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$HealthJournalEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int> dayKey = const Value.absent(),
                Value<int?> hunger = const Value.absent(),
                Value<int?> energy = const Value.absent(),
                Value<int?> sleepQuality = const Value.absent(),
                Value<int?> mood = const Value.absent(),
                Value<double?> sleepHours = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => HealthJournalEntriesCompanion(
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                dayKey: dayKey,
                hunger: hunger,
                energy: energy,
                sleepQuality: sleepQuality,
                mood: mood,
                sleepHours: sleepHours,
                notes: notes,
              ),
          createCompanionCallback:
              ({
                required int createdAt,
                required int updatedAt,
                Value<int> id = const Value.absent(),
                required int dayKey,
                Value<int?> hunger = const Value.absent(),
                Value<int?> energy = const Value.absent(),
                Value<int?> sleepQuality = const Value.absent(),
                Value<int?> mood = const Value.absent(),
                Value<double?> sleepHours = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => HealthJournalEntriesCompanion.insert(
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                dayKey: dayKey,
                hunger: hunger,
                energy: energy,
                sleepQuality: sleepQuality,
                mood: mood,
                sleepHours: sleepHours,
                notes: notes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $HealthJournalEntriesTable,
                    HealthJournalEntryRow
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $HealthJournalEntriesTable,
                    HealthJournalEntryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HealthJournalEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HealthJournalEntriesTable,
      HealthJournalEntryRow,
      $$HealthJournalEntriesTableFilterComposer,
      $$HealthJournalEntriesTableOrderingComposer,
      $$HealthJournalEntriesTableAnnotationComposer,
      $$HealthJournalEntriesTableCreateCompanionBuilder,
      $$HealthJournalEntriesTableUpdateCompanionBuilder,
      (
        HealthJournalEntryRow,
        BaseReferences<
          _$AppDatabase,
          $HealthJournalEntriesTable,
          HealthJournalEntryRow
        >,
      ),
      HealthJournalEntryRow,
      PrefetchHooks Function()
    >;
typedef $$FastingSessionsTableCreateCompanionBuilder =
    FastingSessionsCompanion Function({
      required int createdAt,
      required int updatedAt,
      Value<int> id,
      required int startUtc,
      Value<int?> endUtc,
      required int targetMinutes,
      Value<String?> notes,
    });
typedef $$FastingSessionsTableUpdateCompanionBuilder =
    FastingSessionsCompanion Function({
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> id,
      Value<int> startUtc,
      Value<int?> endUtc,
      Value<int> targetMinutes,
      Value<String?> notes,
    });

class $$FastingSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $FastingSessionsTable> {
  $$FastingSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startUtc => $composableBuilder(
    column: $table.startUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endUtc => $composableBuilder(
    column: $table.endUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetMinutes => $composableBuilder(
    column: $table.targetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FastingSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $FastingSessionsTable> {
  $$FastingSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startUtc => $composableBuilder(
    column: $table.startUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endUtc => $composableBuilder(
    column: $table.endUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetMinutes => $composableBuilder(
    column: $table.targetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FastingSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FastingSessionsTable> {
  $$FastingSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get startUtc =>
      $composableBuilder(column: $table.startUtc, builder: (column) => column);

  GeneratedColumn<int> get endUtc =>
      $composableBuilder(column: $table.endUtc, builder: (column) => column);

  GeneratedColumn<int> get targetMinutes => $composableBuilder(
    column: $table.targetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$FastingSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FastingSessionsTable,
          FastingSessionRow,
          $$FastingSessionsTableFilterComposer,
          $$FastingSessionsTableOrderingComposer,
          $$FastingSessionsTableAnnotationComposer,
          $$FastingSessionsTableCreateCompanionBuilder,
          $$FastingSessionsTableUpdateCompanionBuilder,
          (
            FastingSessionRow,
            BaseReferences<
              _$AppDatabase,
              $FastingSessionsTable,
              FastingSessionRow
            >,
          ),
          FastingSessionRow,
          PrefetchHooks Function()
        > {
  $$FastingSessionsTableTableManager(
    _$AppDatabase db,
    $FastingSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FastingSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FastingSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FastingSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int> startUtc = const Value.absent(),
                Value<int?> endUtc = const Value.absent(),
                Value<int> targetMinutes = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => FastingSessionsCompanion(
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                startUtc: startUtc,
                endUtc: endUtc,
                targetMinutes: targetMinutes,
                notes: notes,
              ),
          createCompanionCallback:
              ({
                required int createdAt,
                required int updatedAt,
                Value<int> id = const Value.absent(),
                required int startUtc,
                Value<int?> endUtc = const Value.absent(),
                required int targetMinutes,
                Value<String?> notes = const Value.absent(),
              }) => FastingSessionsCompanion.insert(
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                startUtc: startUtc,
                endUtc: endUtc,
                targetMinutes: targetMinutes,
                notes: notes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FastingSessionsTable, FastingSessionRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $FastingSessionsTable,
                    FastingSessionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FastingSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FastingSessionsTable,
      FastingSessionRow,
      $$FastingSessionsTableFilterComposer,
      $$FastingSessionsTableOrderingComposer,
      $$FastingSessionsTableAnnotationComposer,
      $$FastingSessionsTableCreateCompanionBuilder,
      $$FastingSessionsTableUpdateCompanionBuilder,
      (
        FastingSessionRow,
        BaseReferences<_$AppDatabase, $FastingSessionsTable, FastingSessionRow>,
      ),
      FastingSessionRow,
      PrefetchHooks Function()
    >;
typedef $$ShoppingListsTableCreateCompanionBuilder =
    ShoppingListsCompanion Function({
      required int createdAt,
      required int updatedAt,
      Value<int> id,
      required String name,
      Value<int?> sourceStartDayKey,
      Value<int?> sourceEndDayKey,
    });
typedef $$ShoppingListsTableUpdateCompanionBuilder =
    ShoppingListsCompanion Function({
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> id,
      Value<String> name,
      Value<int?> sourceStartDayKey,
      Value<int?> sourceEndDayKey,
    });

final class $$ShoppingListsTableReferences
    extends
        BaseReferences<_$AppDatabase, $ShoppingListsTable, ShoppingListRow> {
  $$ShoppingListsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$ShoppingListItemsTable, List<ShoppingListItemRow>>
  _shoppingListItemsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.shoppingListItems,
        aliasName: 'shopping_lists__id__shopping_list_items__list_id',
      );

  $$ShoppingListItemsTableProcessedTableManager get shoppingListItemsRefs {
    final manager = $$ShoppingListItemsTableTableManager(
      $_db,
      $_db.shoppingListItems,
    ).filter((f) => f.listId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _shoppingListItemsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ShoppingListsTableFilterComposer
    extends Composer<_$AppDatabase, $ShoppingListsTable> {
  $$ShoppingListsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sourceStartDayKey => $composableBuilder(
    column: $table.sourceStartDayKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sourceEndDayKey => $composableBuilder(
    column: $table.sourceEndDayKey,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> shoppingListItemsRefs(
    Expression<bool> Function($$ShoppingListItemsTableFilterComposer f) f,
  ) {
    final $$ShoppingListItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.shoppingListItems,
      getReferencedColumn: (t) => t.listId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShoppingListItemsTableFilterComposer(
            $db: $db,
            $table: $db.shoppingListItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ShoppingListsTableOrderingComposer
    extends Composer<_$AppDatabase, $ShoppingListsTable> {
  $$ShoppingListsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sourceStartDayKey => $composableBuilder(
    column: $table.sourceStartDayKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sourceEndDayKey => $composableBuilder(
    column: $table.sourceEndDayKey,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ShoppingListsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ShoppingListsTable> {
  $$ShoppingListsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get sourceStartDayKey => $composableBuilder(
    column: $table.sourceStartDayKey,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sourceEndDayKey => $composableBuilder(
    column: $table.sourceEndDayKey,
    builder: (column) => column,
  );

  Expression<T> shoppingListItemsRefs<T extends Object>(
    Expression<T> Function($$ShoppingListItemsTableAnnotationComposer a) f,
  ) {
    final $$ShoppingListItemsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.shoppingListItems,
          getReferencedColumn: (t) => t.listId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ShoppingListItemsTableAnnotationComposer(
                $db: $db,
                $table: $db.shoppingListItems,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ShoppingListsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ShoppingListsTable,
          ShoppingListRow,
          $$ShoppingListsTableFilterComposer,
          $$ShoppingListsTableOrderingComposer,
          $$ShoppingListsTableAnnotationComposer,
          $$ShoppingListsTableCreateCompanionBuilder,
          $$ShoppingListsTableUpdateCompanionBuilder,
          (ShoppingListRow, $$ShoppingListsTableReferences),
          ShoppingListRow,
          PrefetchHooks Function({bool shoppingListItemsRefs})
        > {
  $$ShoppingListsTableTableManager(_$AppDatabase db, $ShoppingListsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShoppingListsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShoppingListsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ShoppingListsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int?> sourceStartDayKey = const Value.absent(),
                Value<int?> sourceEndDayKey = const Value.absent(),
              }) => ShoppingListsCompanion(
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                name: name,
                sourceStartDayKey: sourceStartDayKey,
                sourceEndDayKey: sourceEndDayKey,
              ),
          createCompanionCallback:
              ({
                required int createdAt,
                required int updatedAt,
                Value<int> id = const Value.absent(),
                required String name,
                Value<int?> sourceStartDayKey = const Value.absent(),
                Value<int?> sourceEndDayKey = const Value.absent(),
              }) => ShoppingListsCompanion.insert(
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                name: name,
                sourceStartDayKey: sourceStartDayKey,
                sourceEndDayKey: sourceEndDayKey,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ShoppingListsTable, ShoppingListRow>(table),
                  $$ShoppingListsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({shoppingListItemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (shoppingListItemsRefs) db.shoppingListItems,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (shoppingListItemsRefs)
                    await $_getPrefetchedDataByColumns<
                      ShoppingListRow,
                      $ShoppingListsTable,
                      ShoppingListItemRow,
                      $ShoppingListItemsTable
                    >(
                      currentTable: table,
                      referencedTable: $$ShoppingListsTableReferences
                          ._shoppingListItemsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ShoppingListsTableReferences(
                            db,
                            table,
                            p0,
                          ).shoppingListItemsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'list_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ShoppingListsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ShoppingListsTable,
      ShoppingListRow,
      $$ShoppingListsTableFilterComposer,
      $$ShoppingListsTableOrderingComposer,
      $$ShoppingListsTableAnnotationComposer,
      $$ShoppingListsTableCreateCompanionBuilder,
      $$ShoppingListsTableUpdateCompanionBuilder,
      (ShoppingListRow, $$ShoppingListsTableReferences),
      ShoppingListRow,
      PrefetchHooks Function({bool shoppingListItemsRefs})
    >;
typedef $$ShoppingListItemsTableCreateCompanionBuilder =
    ShoppingListItemsCompanion Function({
      required int createdAt,
      required int updatedAt,
      Value<int> id,
      required int listId,
      required String name,
      Value<double?> quantity,
      Value<String?> unit,
      Value<String?> categoryLabel,
      Value<bool> purchased,
      Value<int?> sourceTemplateId,
      Value<int> sortOrder,
    });
typedef $$ShoppingListItemsTableUpdateCompanionBuilder =
    ShoppingListItemsCompanion Function({
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> id,
      Value<int> listId,
      Value<String> name,
      Value<double?> quantity,
      Value<String?> unit,
      Value<String?> categoryLabel,
      Value<bool> purchased,
      Value<int?> sourceTemplateId,
      Value<int> sortOrder,
    });

final class $$ShoppingListItemsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ShoppingListItemsTable,
          ShoppingListItemRow
        > {
  $$ShoppingListItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ShoppingListsTable _listIdTable(_$AppDatabase db) => db.shoppingLists
      .createAlias('shopping_list_items__list_id__shopping_lists__id');

  $$ShoppingListsTableProcessedTableManager get listId {
    final $_column = $_itemColumn<int>('list_id')!;

    final manager = $$ShoppingListsTableTableManager(
      $_db,
      $_db.shoppingLists,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_listIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $FoodTemplatesTable _sourceTemplateIdTable(_$AppDatabase db) =>
      db.foodTemplates.createAlias(
        'shopping_list_items__source_template_id__food_templates__id',
      );

  $$FoodTemplatesTableProcessedTableManager? get sourceTemplateId {
    final $_column = $_itemColumn<int>('source_template_id');
    if ($_column == null) return null;
    final manager = $$FoodTemplatesTableTableManager(
      $_db,
      $_db.foodTemplates,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceTemplateIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ShoppingListItemsTableFilterComposer
    extends Composer<_$AppDatabase, $ShoppingListItemsTable> {
  $$ShoppingListItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryLabel => $composableBuilder(
    column: $table.categoryLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get purchased => $composableBuilder(
    column: $table.purchased,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$ShoppingListsTableFilterComposer get listId {
    final $$ShoppingListsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.shoppingLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShoppingListsTableFilterComposer(
            $db: $db,
            $table: $db.shoppingLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FoodTemplatesTableFilterComposer get sourceTemplateId {
    final $$FoodTemplatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceTemplateId,
      referencedTable: $db.foodTemplates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodTemplatesTableFilterComposer(
            $db: $db,
            $table: $db.foodTemplates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ShoppingListItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ShoppingListItemsTable> {
  $$ShoppingListItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryLabel => $composableBuilder(
    column: $table.categoryLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get purchased => $composableBuilder(
    column: $table.purchased,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$ShoppingListsTableOrderingComposer get listId {
    final $$ShoppingListsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.shoppingLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShoppingListsTableOrderingComposer(
            $db: $db,
            $table: $db.shoppingLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FoodTemplatesTableOrderingComposer get sourceTemplateId {
    final $$FoodTemplatesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceTemplateId,
      referencedTable: $db.foodTemplates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodTemplatesTableOrderingComposer(
            $db: $db,
            $table: $db.foodTemplates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ShoppingListItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ShoppingListItemsTable> {
  $$ShoppingListItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<String> get categoryLabel => $composableBuilder(
    column: $table.categoryLabel,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get purchased =>
      $composableBuilder(column: $table.purchased, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  $$ShoppingListsTableAnnotationComposer get listId {
    final $$ShoppingListsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.shoppingLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShoppingListsTableAnnotationComposer(
            $db: $db,
            $table: $db.shoppingLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FoodTemplatesTableAnnotationComposer get sourceTemplateId {
    final $$FoodTemplatesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceTemplateId,
      referencedTable: $db.foodTemplates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodTemplatesTableAnnotationComposer(
            $db: $db,
            $table: $db.foodTemplates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ShoppingListItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ShoppingListItemsTable,
          ShoppingListItemRow,
          $$ShoppingListItemsTableFilterComposer,
          $$ShoppingListItemsTableOrderingComposer,
          $$ShoppingListItemsTableAnnotationComposer,
          $$ShoppingListItemsTableCreateCompanionBuilder,
          $$ShoppingListItemsTableUpdateCompanionBuilder,
          (ShoppingListItemRow, $$ShoppingListItemsTableReferences),
          ShoppingListItemRow,
          PrefetchHooks Function({bool listId, bool sourceTemplateId})
        > {
  $$ShoppingListItemsTableTableManager(
    _$AppDatabase db,
    $ShoppingListItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShoppingListItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShoppingListItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ShoppingListItemsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int> listId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double?> quantity = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<String?> categoryLabel = const Value.absent(),
                Value<bool> purchased = const Value.absent(),
                Value<int?> sourceTemplateId = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => ShoppingListItemsCompanion(
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                listId: listId,
                name: name,
                quantity: quantity,
                unit: unit,
                categoryLabel: categoryLabel,
                purchased: purchased,
                sourceTemplateId: sourceTemplateId,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                required int createdAt,
                required int updatedAt,
                Value<int> id = const Value.absent(),
                required int listId,
                required String name,
                Value<double?> quantity = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<String?> categoryLabel = const Value.absent(),
                Value<bool> purchased = const Value.absent(),
                Value<int?> sourceTemplateId = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => ShoppingListItemsCompanion.insert(
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                listId: listId,
                name: name,
                quantity: quantity,
                unit: unit,
                categoryLabel: categoryLabel,
                purchased: purchased,
                sourceTemplateId: sourceTemplateId,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ShoppingListItemsTable, ShoppingListItemRow>(
                    table,
                  ),
                  $$ShoppingListItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({listId = false, sourceTemplateId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (listId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.listId,
                                referencedTable:
                                    $$ShoppingListItemsTableReferences
                                        ._listIdTable(db),
                                referencedColumn:
                                    $$ShoppingListItemsTableReferences
                                        ._listIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (sourceTemplateId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.sourceTemplateId,
                                referencedTable:
                                    $$ShoppingListItemsTableReferences
                                        ._sourceTemplateIdTable(db),
                                referencedColumn:
                                    $$ShoppingListItemsTableReferences
                                        ._sourceTemplateIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ShoppingListItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ShoppingListItemsTable,
      ShoppingListItemRow,
      $$ShoppingListItemsTableFilterComposer,
      $$ShoppingListItemsTableOrderingComposer,
      $$ShoppingListItemsTableAnnotationComposer,
      $$ShoppingListItemsTableCreateCompanionBuilder,
      $$ShoppingListItemsTableUpdateCompanionBuilder,
      (ShoppingListItemRow, $$ShoppingListItemsTableReferences),
      ShoppingListItemRow,
      PrefetchHooks Function({bool listId, bool sourceTemplateId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$FoodTemplatesTableTableManager get foodTemplates =>
      $$FoodTemplatesTableTableManager(_db, _db.foodTemplates);
  $$FoodTemplateIngredientsTableTableManager get foodTemplateIngredients =>
      $$FoodTemplateIngredientsTableTableManager(
        _db,
        _db.foodTemplateIngredients,
      );
  $$FoodEntriesTableTableManager get foodEntries =>
      $$FoodEntriesTableTableManager(_db, _db.foodEntries);
  $$DailyNutritionGoalsTableTableManager get dailyNutritionGoals =>
      $$DailyNutritionGoalsTableTableManager(_db, _db.dailyNutritionGoals);
  $$WaterLogsTableTableManager get waterLogs =>
      $$WaterLogsTableTableManager(_db, _db.waterLogs);
  $$DailyStepsTableTableManager get dailySteps =>
      $$DailyStepsTableTableManager(_db, _db.dailySteps);
  $$StepEntriesTableTableManager get stepEntries =>
      $$StepEntriesTableTableManager(_db, _db.stepEntries);
  $$WeightLogsTableTableManager get weightLogs =>
      $$WeightLogsTableTableManager(_db, _db.weightLogs);
  $$BodyMeasurementsTableTableManager get bodyMeasurements =>
      $$BodyMeasurementsTableTableManager(_db, _db.bodyMeasurements);
  $$UserNutritionProfileTableTableManager get userNutritionProfile =>
      $$UserNutritionProfileTableTableManager(_db, _db.userNutritionProfile);
  $$RemindersTableTableManager get reminders =>
      $$RemindersTableTableManager(_db, _db.reminders);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$MealPlansTableTableManager get mealPlans =>
      $$MealPlansTableTableManager(_db, _db.mealPlans);
  $$MealPlanItemsTableTableManager get mealPlanItems =>
      $$MealPlanItemsTableTableManager(_db, _db.mealPlanItems);
  $$HealthJournalEntriesTableTableManager get healthJournalEntries =>
      $$HealthJournalEntriesTableTableManager(_db, _db.healthJournalEntries);
  $$FastingSessionsTableTableManager get fastingSessions =>
      $$FastingSessionsTableTableManager(_db, _db.fastingSessions);
  $$ShoppingListsTableTableManager get shoppingLists =>
      $$ShoppingListsTableTableManager(_db, _db.shoppingLists);
  $$ShoppingListItemsTableTableManager get shoppingListItems =>
      $$ShoppingListItemsTableTableManager(_db, _db.shoppingListItems);
}
