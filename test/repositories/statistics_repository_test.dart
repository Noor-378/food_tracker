import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/data/models/nutrients.dart';

import '../helpers/test_environment.dart';

void main() {
  late TestEnvironment environment;

  setUp(() async {
    environment = await TestEnvironment.create();
    final entries = environment.entries;
    await entries.add(sampleEntry(title: 'Eggs', at: DateTime(2026, 12, 9, 8), calories: 200.555, protein: 12));
    await entries.add(sampleEntry(title: 'Rice', mealType: MealType.lunch, at: DateTime(2026, 12, 9, 13), calories: 400, protein: null));
    await entries.add(sampleEntry(title: 'eggs ', at: DateTime(2026, 12, 10, 8), calories: null, protein: 10));
    await entries.add(sampleEntry(title: 'Gum', mealType: null, at: DateTime(2026, 12, 11, 10), calories: 10, protein: 0));
    await entries.add(sampleEntry(title: 'Old', at: DateTime(2026, 11, 1, 8), calories: 999));
    await entries.add(sampleEntry(title: 'Future', at: DateTime(2026, 12, 20, 8), calories: 999));
  });

  test('daily nutrition sums known values and counts what is missing', () async {
    final days = await environment.statistics.dailyNutrition(20261205, 20261211);
    expect(days.map((day) => day.dayKey), [20261209, 20261210, 20261211]);
    final first = days.first;
    expect(first.entryCount, 2);
    expect(first[NutrientKey.calories].sum, 600.56);
    expect(first[NutrientKey.calories].isComplete, isTrue);
    expect(first[NutrientKey.protein].sum, 12);
    expect(first[NutrientKey.protein].knownCount, 1);
    expect(first[NutrientKey.fat].hasData, isFalse);
    expect(first[NutrientKey.fat].missingCount, 2);
    final second = days[1];
    expect(second[NutrientKey.calories].hasData, isFalse);
    expect(second[NutrientKey.calories].sum, 0);
    expect(days.last[NutrientKey.protein].isComplete, isTrue);
    expect(await environment.statistics.dailyNutrition(20260101, 20260102), isEmpty);
  });

  test('meal breakdown follows meal order with unassigned last', () async {
    final summary = await environment.statistics.mealBreakdown(20261205, 20261211);
    expect(summary.meals.map((meal) => meal.mealType), [MealType.breakfast, MealType.lunch, null]);
    final breakfast = summary.meals.first;
    expect(breakfast.entryCount, 2);
    expect(breakfast.calories.knownCount, 1);
    expect(breakfast.calories.sum, 200.56);
    expect(summary.hasMissing, isTrue);
    expect(summary.meals.last.entryCount, 1);
  });

  test('top foods group titles regardless of case and spacing', () async {
    final top = await environment.statistics.topFoods(20261205, 20261211);
    expect(top.first.count, 2);
    expect(top.first.title.trim().toLowerCase(), 'eggs');
    expect(top.first.calories.knownCount, 1);
    expect(top.length, 3);
    expect(await environment.statistics.topFoods(20261205, 20261211, limit: 1), hasLength(1));
  });

  test('tracked days stop at the given day', () async {
    expect(await environment.statistics.trackedDays(upTo: 20261211), [20261101, 20261209, 20261210, 20261211]);
    expect(await environment.statistics.trackedDays(upTo: 20261031), isEmpty);
  });
}
