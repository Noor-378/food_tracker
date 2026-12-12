import 'package:get/get.dart';

import '../../data/local/data_change_notifier.dart';
import '../../data/repositories/health_repositories.dart';
import 'fasting_controller.dart';
import 'journal_controller.dart';

class JournalBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<JournalController>(
      () => JournalController(journal: Get.find<JournalRepository>(), notifier: Get.find<DataChangeNotifier>()),
    );
  }
}

class FastingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FastingController>(
      () => FastingController(fasting: Get.find<FastingRepository>(), notifier: Get.find<DataChangeNotifier>()),
    );
  }
}
