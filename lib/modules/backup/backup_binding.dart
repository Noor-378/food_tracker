import 'package:get/get.dart';

import '../../app/core/services/backup_service.dart';
import '../../app/core/services/csv_export_service.dart';
import '../../app/core/services/file_transfer_gateway.dart';
import 'backup_controller.dart';

class BackupBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BackupController>(
      () => BackupController(
        backups: Get.find<BackupService>(),
        exports: Get.find<CsvExportService>(),
        transfers: Get.find<FileTransferGateway>(),
      ),
    );
  }
}
