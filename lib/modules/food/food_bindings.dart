import 'package:get/get.dart';

import '../../app/core/services/image_storage_service.dart';
import '../../data/local/data_change_notifier.dart';
import '../../data/repositories/category_repository.dart';
import '../../data/repositories/food_entry_repository.dart';
import '../../data/repositories/food_template_repository.dart';
import 'food_detail_controller.dart';
import 'food_form_args.dart';
import 'food_form_controller.dart';
import 'food_picker_controller.dart';

class FoodFormBinding extends Bindings {
  @override
  void dependencies() {
    final arguments = Get.arguments;
    Get.lazyPut<FoodFormController>(
      () => FoodFormController(
        args: arguments is FoodFormArgs ? arguments : const FoodFormArgs.newEntry(),
        entries: Get.find<FoodEntryRepository>(),
        templates: Get.find<FoodTemplateRepository>(),
        categories: Get.find<CategoryRepository>(),
        images: Get.find<ImageStorageService>(),
      ),
    );
  }
}

class FoodDetailBinding extends Bindings {
  @override
  void dependencies() {
    final arguments = Get.arguments;
    Get.lazyPut<FoodDetailController>(
      () => FoodDetailController(
        entryId: arguments is int ? arguments : -1,
        entries: Get.find<FoodEntryRepository>(),
        templates: Get.find<FoodTemplateRepository>(),
        categories: Get.find<CategoryRepository>(),
        notifier: Get.find<DataChangeNotifier>(),
      ),
    );
  }
}

class FoodPickerBinding extends Bindings {
  @override
  void dependencies() {
    final arguments = Get.arguments;
    Get.lazyPut<FoodPickerController>(
      () => FoodPickerController(
        args: arguments is FoodPickerArgs ? arguments : const FoodPickerArgs(),
        entries: Get.find<FoodEntryRepository>(),
        templates: Get.find<FoodTemplateRepository>(),
      ),
    );
  }
}
