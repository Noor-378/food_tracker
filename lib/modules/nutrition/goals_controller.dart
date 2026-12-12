import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../app/core/helpers/validators.dart';
import '../../app/core/services/app_logger.dart';
import '../../app/core/utils/day_key.dart';
import '../../app/core/widgets/app_feedback.dart';
import '../../data/models/nutrients.dart';
import '../../data/models/nutrition_goal.dart';
import '../../data/repositories/app_settings_repository.dart';
import '../../data/repositories/goal_repository.dart';

class GoalsController extends GetxController {
  GoalsController(this._goals, this._settings, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  static const String bodyId = 'body';
  static const String savingId = 'saving';
  static const int minWaterGoalMl = 250;
  static const int maxWaterGoalMl = 10000;

  final GoalRepository _goals;
  final AppSettingsRepository _settings;
  final DateTime Function() _clock;

  final Map<NutrientKey, TextEditingController> targetControllers = {
    for (final key in NutritionGoal.trackedNutrients) key: TextEditingController(),
  };
  final TextEditingController waterController = TextEditingController();

  bool isLoading = true;
  bool isSaving = false;
  bool showErrors = false;
  String? errorKey;
  List<NutritionGoal> history = const [];

  int get todayKey => DayKey.today(now: _clock());

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading = true;
    update([bodyId]);
    try {
      final (current, allGoals, waterGoal) =
          await (_goals.goalFor(todayKey), _goals.history(), _settings.waterGoalMl()).wait;
      for (final key in NutritionGoal.trackedNutrients) {
        targetControllers[key]!.text = _format(current?[key]);
      }
      waterController.text = '$waterGoal';
      history = allGoals.reversed.toList(growable: false);
      errorKey = null;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'GoalsController', function: 'load', error: error, stackTrace: stackTrace);
      errorKey = 'error_database';
    } finally {
      isLoading = false;
      update([bodyId]);
    }
  }

  String _format(double? value) {
    if (value == null) return '';
    return value == value.roundToDouble() ? '${value.toInt()}' : '$value';
  }

  String? validateTarget(NutrientKey key, String? value) => Validators.optionalPositive(value, max: key.maxValue);

  String? validateWater(String? value) {
    final error = Validators.requiredPositive(value, max: maxWaterGoalMl.toDouble());
    if (error != null) return error;
    if (Validators.parseNumber(value)! < minWaterGoalMl) return 'validation_water_goal_min';
    return null;
  }

  bool get isValid =>
      NutritionGoal.trackedNutrients.every((key) => validateTarget(key, targetControllers[key]!.text) == null) &&
      validateWater(waterController.text) == null;

  NutritionGoal buildGoal() {
    double? read(NutrientKey key) => Validators.parseNumber(targetControllers[key]!.text);
    return NutritionGoal(
      effectiveFromDayKey: todayKey,
      calories: read(NutrientKey.calories),
      protein: read(NutrientKey.protein),
      carbs: read(NutrientKey.carbs),
      fat: read(NutrientKey.fat),
      fiber: read(NutrientKey.fiber),
    );
  }

  Future<bool> save() async {
    if (isSaving) return false;
    if (!isValid) {
      showErrors = true;
      update([bodyId]);
      return false;
    }
    isSaving = true;
    update([savingId]);
    try {
      await _goals.saveFrom(buildGoal());
      await _settings.setWaterGoalMl(Validators.parseNumber(waterController.text)!.round());
      history = (await _goals.history()).reversed.toList(growable: false);
      AppFeedback.success('feedback_saved'.tr);
      update([bodyId]);
      return true;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'GoalsController', function: 'save', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
      return false;
    } finally {
      isSaving = false;
      update([savingId]);
    }
  }

  @override
  void onClose() {
    for (final controller in targetControllers.values) {
      controller.dispose();
    }
    waterController.dispose();
    super.onClose();
  }
}
