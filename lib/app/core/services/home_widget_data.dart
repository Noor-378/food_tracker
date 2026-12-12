import 'dart:ui';

import 'package:get/get.dart';

import '../../../data/models/goal_progress.dart';
import '../../../data/models/nutrients.dart';
import '../../localization/app_language.dart';
import '../utils/app_formatters.dart';
import '../utils/nutrition_format.dart';

abstract final class HomeWidgetData {
  static const String dayKey = 'day_key';
  static const String language = 'language';
  static const String rtl = 'rtl';
  static const String mainColor = 'main_color';
  static const String title = 'title';
  static const String todayLabel = 'today_label';
  static const String caloriesLabel = 'calories_label';
  static const String caloriesValue = 'calories_value';
  static const String caloriesUnit = 'calories_unit';
  static const String caloriesNote = 'calories_note';
  static const String caloriesProgress = 'calories_progress';
  static const String caloriesOver = 'calories_over';
  static const String incompleteNote = 'incomplete_note';
  static const String staleNote = 'stale_note';
  static const String empty = 'empty';
  static const String missing = '—';

  static const List<NutrientKey> macros = [NutrientKey.protein, NutrientKey.carbs, NutrientKey.fat];

  static String labelOf(NutrientKey key) => '${key.name}_label';

  static String valueOf(NutrientKey key) => '${key.name}_value';

  static String progressOf(NutrientKey key) => '${key.name}_progress';

  static String overOf(NutrientKey key) => '${key.name}_over';

  static Map<String, String> build({
    required int day,
    required DailyGoalProgress progress,
    required AppLanguage appLanguage,
    required Color color,
  }) {
    final calories = progress[NutrientKey.calories];
    return {
      dayKey: '$day',
      language: appLanguage.languageCode,
      rtl: '${appLanguage.isRtl}',
      mainColor: '${color.toARGB32()}',
      title: 'dashboard_today'.tr,
      todayLabel: 'dashboard_today'.tr,
      caloriesLabel: 'nutrient_calories'.tr,
      caloriesValue: calories.consumed == null ? missing : AppFormatters.number(calories.consumed, maxDecimals: 0),
      caloriesUnit: calories.target == null
          ? 'unit_kcal'.tr
          : '/ ${AppFormatters.number(calories.target, maxDecimals: 0)} ${'unit_kcal'.tr}',
      caloriesNote: _noteFor(calories),
      caloriesProgress: '${_percentOf(calories)}',
      caloriesOver: '${calories.isOver}',
      for (final key in macros) ...{
        labelOf(key): key.labelKey.tr,
        valueOf(key): _amountOf(progress[key]),
        progressOf(key): '${_percentOf(progress[key])}',
        overOf(key): '${progress[key].isOver}',
      },
      incompleteNote: calories.isIncomplete ? 'widget_incomplete'.tr : '',
      staleNote: 'widget_open_app'.tr,
      empty: missing,
    };
  }

  static int _percentOf(NutrientProgress progress) =>
      progress.target == null ? 0 : (progress.progressFraction * 100).round();

  static String _amountOf(NutrientProgress progress) {
    final consumed = progress.consumed == null ? missing : NutritionFormat.value(progress.nutrient, progress.consumed);
    if (progress.target == null) return consumed;
    return '$consumed / ${NutritionFormat.value(progress.nutrient, progress.target)}';
  }

  static String _noteFor(NutrientProgress calories) {
    if (calories.target == null) return '${'dashboard_target'.tr}: ${'goals_not_set'.tr}';
    final remaining = calories.remaining;
    if (remaining == null) return '${'dashboard_remaining'.tr}: ${'value_missing'.tr}';
    if (remaining < 0) return '${'dashboard_over'.tr} ${NutritionFormat.calories(-remaining)}';
    return '${'dashboard_remaining'.tr}: ${NutritionFormat.calories(remaining)}';
  }
}
