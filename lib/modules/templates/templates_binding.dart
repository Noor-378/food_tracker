import 'package:get/get.dart';

import '../../data/local/data_change_notifier.dart';
import '../../data/repositories/food_template_repository.dart';
import 'templates_controller.dart';

class TemplatesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TemplatesController>(
      () => TemplatesController(Get.find<FoodTemplateRepository>(), Get.find<DataChangeNotifier>()),
    );
  }
}
