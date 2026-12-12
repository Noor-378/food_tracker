import 'package:get/get.dart';

import '../../app/core/services/reminder_service.dart';
import '../../data/local/data_change_notifier.dart';
import '../../data/repositories/reminder_repository.dart';
import 'reminder_form_controller.dart';
import 'reminders_controller.dart';

class RemindersBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RemindersController>(
      () => RemindersController(
        reminders: Get.find<ReminderRepository>(),
        service: Get.find<ReminderService>(),
        notifier: Get.find<DataChangeNotifier>(),
      ),
    );
  }
}

class ReminderFormBinding extends Bindings {
  @override
  void dependencies() {
    final argument = Get.arguments;
    Get.lazyPut<ReminderFormController>(
      () => ReminderFormController(
        reminders: Get.find<ReminderRepository>(),
        reminderId: argument is int ? argument : null,
      ),
    );
  }
}
