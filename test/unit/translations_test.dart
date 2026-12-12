import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/localization/app_language.dart';
import 'package:food_tracker/app/localization/app_translations.dart';
import 'package:food_tracker/app/localization/ar_sa.dart';
import 'package:food_tracker/app/localization/en_us.dart';
import 'package:food_tracker/data/models/nutrients.dart';
import 'package:food_tracker/modules/food/food_form_controller.dart';

void main() {
  test('Arabic and English define exactly the same keys', () {
    expect(arSa.keys.toSet().difference(enUs.keys.toSet()), isEmpty);
    expect(enUs.keys.toSet().difference(arSa.keys.toSet()), isEmpty);
  });

  test('no translation value is blank', () {
    for (final map in [enUs, arSa]) {
      for (final entry in map.entries) {
        expect(entry.value.trim(), isNotEmpty, reason: entry.key);
      }
    }
  });

  test('Arabic translations are actually translated', () {
    const sharedOnPurpose = {'language_english', 'language_arabic'};
    final untranslated = enUs.keys
        .where((key) => !sharedOnPurpose.contains(key) && enUs[key] == arSa[key])
        .toList();
    expect(untranslated, isEmpty);
  });

  test('translation table is registered for every supported language', () {
    final keys = AppTranslations().keys;
    for (final language in AppLanguage.values) {
      expect(keys.containsKey('${language.languageCode}_${language.countryCode}'), isTrue);
    }
  });

  test('every enum label key has a translation', () {
    final labelKeys = [
      ...MealType.values.map((value) => value.labelKey),
      ...NutritionUnit.values.map((value) => value.labelKey),
      ...MeasurementType.values.map((value) => value.labelKey),
      ...LengthUnit.values.map((value) => value.labelKey),
      ...ReminderRepeat.values.map((value) => value.labelKey),
      ...ReminderKind.values.map((value) => value.labelKey),
      ...AppLanguage.values.map((value) => value.labelKey),
      ...NutrientKey.values.map((value) => value.labelKey),
      ...NutrientKey.values.map((value) => value.unitKey),
      ...NutritionUnit.values.map((value) => 'reference_per_unit_${value.name}'),
      ...FoodFormStep.values.map((value) => 'food_step_${value.name}'),
      'food_form_add_title',
      'food_form_edit_title',
      'template_form_add_title',
      'template_form_edit_title',
      'category_edit',
      'feedback_logged_again',
      'picker_favorites_empty',
    ];
    for (final key in labelKeys) {
      expect(enUs.containsKey(key), isTrue, reason: key);
    }
  });

  group('AppLanguage', () {
    test('fromCode falls back to English for unknown or missing codes', () {
      expect(AppLanguage.fromCode('ar'), AppLanguage.arabic);
      expect(AppLanguage.fromCode('en'), AppLanguage.english);
      expect(AppLanguage.fromCode('fr'), AppLanguage.english);
      expect(AppLanguage.fromCode(null), AppLanguage.english);
    });

    test('only Arabic is right to left', () {
      expect(AppLanguage.arabic.isRtl, isTrue);
      expect(AppLanguage.english.isRtl, isFalse);
    });
  });
}
