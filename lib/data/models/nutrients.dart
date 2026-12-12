enum NutrientKey {
  calories('unit_kcal', 20000),
  protein('unit_gram', 5000),
  carbs('unit_gram', 5000),
  fat('unit_gram', 5000),
  fiber('unit_gram', 5000),
  sugar('unit_gram', 5000),
  sodium('unit_milligram', 100000),
  cholesterol('unit_milligram', 100000);

  const NutrientKey(this.unitKey, this.maxValue);

  final String unitKey;
  final double maxValue;

  String get labelKey => 'nutrient_$name';

  static const List<NutrientKey> macros = [protein, carbs, fat, fiber];
}

class Nutrients {
  const Nutrients({
    this.calories,
    this.protein,
    this.carbs,
    this.fat,
    this.fiber,
    this.sugar,
    this.sodium,
    this.cholesterol,
  });

  factory Nutrients.fromMap(Map<NutrientKey, double?> values) => Nutrients(
        calories: values[NutrientKey.calories],
        protein: values[NutrientKey.protein],
        carbs: values[NutrientKey.carbs],
        fat: values[NutrientKey.fat],
        fiber: values[NutrientKey.fiber],
        sugar: values[NutrientKey.sugar],
        sodium: values[NutrientKey.sodium],
        cholesterol: values[NutrientKey.cholesterol],
      );

  static const Nutrients empty = Nutrients();

  final double? calories;
  final double? protein;
  final double? carbs;
  final double? fat;
  final double? fiber;
  final double? sugar;
  final double? sodium;
  final double? cholesterol;

  double? operator [](NutrientKey key) => switch (key) {
        NutrientKey.calories => calories,
        NutrientKey.protein => protein,
        NutrientKey.carbs => carbs,
        NutrientKey.fat => fat,
        NutrientKey.fiber => fiber,
        NutrientKey.sugar => sugar,
        NutrientKey.sodium => sodium,
        NutrientKey.cholesterol => cholesterol,
      };

  bool get isEmpty => NutrientKey.values.every((key) => this[key] == null);

  int get knownCount => NutrientKey.values.where((key) => this[key] != null).length;

  Nutrients scale(double factor) => Nutrients.fromMap({
        for (final key in NutrientKey.values) key: _scaled(this[key], factor),
      });

  static double? _scaled(double? value, double factor) {
    if (value == null) return null;
    return (value * factor * 100).roundToDouble() / 100;
  }

  @override
  bool operator ==(Object other) =>
      other is Nutrients && NutrientKey.values.every((key) => this[key] == other[key]);

  @override
  int get hashCode => Object.hashAll(NutrientKey.values.map((key) => this[key]));

  @override
  String toString() => 'Nutrients(${NutrientKey.values.map((key) => '${key.name}: ${this[key]}').join(', ')})';
}
