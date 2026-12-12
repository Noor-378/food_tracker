import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_spacing.dart';
import '../backup_controller.dart';
import 'widgets/backup_section.dart';
import 'widgets/export_section.dart';

class BackupView extends StatelessWidget {
  const BackupView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.find<BackupController>();
    return Scaffold(
      appBar: AppBar(title: Text('backup_title'.tr)),
      body: ListView(
        key: const ValueKey('backup_list'),
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: const [
          BackupSection(),
          SizedBox(height: AppSpacing.lg),
          ExportSection(),
        ],
      ),
    );
  }
}
