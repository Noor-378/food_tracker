import 'package:get/get.dart';

import '../../app/core/constants/app_enums.dart';
import '../../data/local/data_change_notifier.dart';
import '../../data/models/body_tracking.dart';
import '../../data/repositories/app_settings_repository.dart';
import '../../data/repositories/measurement_repository.dart';
import '../../data/repositories/water_repository.dart';
import '../../data/repositories/weight_repository.dart';
import 'measurements_controller.dart';
import 'water_controller.dart';
import 'weight_controller.dart';

class WaterBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<WaterController>(
      () => WaterController(
        water: Get.find<WaterRepository>(),
        settings: Get.find<AppSettingsRepository>(),
        notifier: Get.find<DataChangeNotifier>(),
      ),
    );
  }
}

class WeightBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<WeightController>(
      () => WeightController(
        weight: Get.find<WeightRepository>(),
        profile: Get.find<ProfileRepository>(),
        settings: Get.find<AppSettingsRepository>(),
        notifier: Get.find<DataChangeNotifier>(),
      ),
    );
  }
}

class MeasurementsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MeasurementsController>(
      () => MeasurementsController(
        measurements: Get.find<MeasurementRepository>(),
        settings: Get.find<AppSettingsRepository>(),
        notifier: Get.find<DataChangeNotifier>(),
      ),
    );
  }
}

class MeasurementHistoryBinding extends Bindings {
  @override
  void dependencies() {
    final arguments = Get.arguments;
    Get.lazyPut<MeasurementHistoryController>(
      () => MeasurementHistoryController(
        series: arguments is MeasurementSeries ? arguments : const MeasurementSeries(MeasurementType.waist),
        measurements: Get.find<MeasurementRepository>(),
        settings: Get.find<AppSettingsRepository>(),
        notifier: Get.find<DataChangeNotifier>(),
      ),
    );
  }
}

class MeasurementCompareBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MeasurementCompareController>(
      () => MeasurementCompareController(
        measurements: Get.find<MeasurementRepository>(),
        settings: Get.find<AppSettingsRepository>(),
      ),
    );
  }
}
