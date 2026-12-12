import 'package:get/get.dart';

import '../../app/core/constants/app_enums.dart';
import '../../app/core/services/app_logger.dart';
import '../../app/core/widgets/app_feedback.dart';
import '../../data/repositories/app_settings_repository.dart';

class UnitsController extends GetxController {
  UnitsController(this._settings);

  static const String unitsId = 'units';

  final AppSettingsRepository _settings;

  WeightUnit weightUnit = WeightUnit.kilogram;
  LengthUnit lengthUnit = LengthUnit.centimeter;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    try {
      final (weight, length) = await (_settings.weightUnit(), _settings.lengthUnit()).wait;
      weightUnit = weight;
      lengthUnit = length;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'UnitsController', function: 'load', error: error, stackTrace: stackTrace);
    } finally {
      update([unitsId]);
    }
  }

  Future<void> changeWeightUnit(WeightUnit unit) async {
    if (unit == weightUnit) return;
    final previous = weightUnit;
    weightUnit = unit;
    update([unitsId]);
    try {
      await _settings.setWeightUnit(unit);
    } catch (error, stackTrace) {
      AppLogger.error(source: 'UnitsController', function: 'changeWeightUnit', error: error, stackTrace: stackTrace);
      weightUnit = previous;
      update([unitsId]);
      AppFeedback.error('error_settings_save'.tr);
    }
  }

  Future<void> changeLengthUnit(LengthUnit unit) async {
    if (unit == lengthUnit) return;
    final previous = lengthUnit;
    lengthUnit = unit;
    update([unitsId]);
    try {
      await _settings.setLengthUnit(unit);
    } catch (error, stackTrace) {
      AppLogger.error(source: 'UnitsController', function: 'changeLengthUnit', error: error, stackTrace: stackTrace);
      lengthUnit = previous;
      update([unitsId]);
      AppFeedback.error('error_settings_save'.tr);
    }
  }
}
