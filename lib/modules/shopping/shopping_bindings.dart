import 'package:get/get.dart';

import '../../app/core/utils/date_range.dart';
import '../../data/local/data_change_notifier.dart';
import '../../data/repositories/shopping_repository.dart';
import 'shopping_list_controller.dart';
import 'shopping_lists_controller.dart';

class ShoppingListsBinding extends Bindings {
  @override
  void dependencies() {
    final arguments = Get.arguments;
    Get.lazyPut<ShoppingListsController>(
      () => ShoppingListsController(
        shopping: Get.find<ShoppingRepository>(),
        notifier: Get.find<DataChangeNotifier>(),
        initialRange: arguments is DayRange ? arguments : null,
      ),
    );
  }
}

class ShoppingListBinding extends Bindings {
  @override
  void dependencies() {
    final arguments = Get.arguments;
    Get.lazyPut<ShoppingListController>(
      () => ShoppingListController(
        listId: arguments is int ? arguments : -1,
        shopping: Get.find<ShoppingRepository>(),
        notifier: Get.find<DataChangeNotifier>(),
      ),
    );
  }
}
