import 'nutrients.dart';

class NutrientTotal {
  const NutrientTotal({required this.sum, required this.knownCount, required this.entryCount});

  static const NutrientTotal none = NutrientTotal(sum: 0, knownCount: 0, entryCount: 0);

  final double sum;
  final int knownCount;
  final int entryCount;

  bool get hasData => knownCount > 0;

  bool get isComplete => entryCount > 0 && knownCount == entryCount;

  int get missingCount => entryCount - knownCount;

  double? get value => hasData ? sum : null;
}

class NutritionSummary {
  const NutritionSummary({required this.entryCount, required this.totals});

  factory NutritionSummary.fromNutrients(Iterable<Nutrients> items) {
    var entryCount = 0;
    final sums = {for (final key in NutrientKey.values) key: 0.0};
    final known = {for (final key in NutrientKey.values) key: 0};
    for (final nutrients in items) {
      entryCount++;
      for (final key in NutrientKey.values) {
        final value = nutrients[key];
        if (value != null) {
          sums[key] = sums[key]! + value;
          known[key] = known[key]! + 1;
        }
      }
    }
    return NutritionSummary(
      entryCount: entryCount,
      totals: {
        for (final key in NutrientKey.values)
          key: NutrientTotal(
            sum: (sums[key]! * 100).roundToDouble() / 100,
            knownCount: known[key]!,
            entryCount: entryCount,
          ),
      },
    );
  }

  static const NutritionSummary empty = NutritionSummary(entryCount: 0, totals: {});

  final int entryCount;
  final Map<NutrientKey, NutrientTotal> totals;

  NutrientTotal operator [](NutrientKey key) => totals[key] ?? NutrientTotal.none;

  bool get isEmpty => entryCount == 0;
}
