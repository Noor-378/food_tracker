import 'package:get/get.dart';

import '../../app/core/services/steps_service.dart';
import '../../data/local/data_change_notifier.dart';
import '../../data/repositories/steps_repository.dart';
import 'steps_controller.dart';

class StepsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<StepsController>(() => createController());
  }

  static StepsController createController() => StepsController(
        service: Get.find<StepsService>(),
        repository: Get.find<StepsRepository>(),
        notifier: Get.find<DataChangeNotifier>(),
      );
}
