import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../backup_controller.dart';
import 'backup_progress.dart';

class BackupSection extends StatelessWidget {
  const BackupSection({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<BackupController>(
      id: BackupController.actionsId,
      builder: (controller) {
        final theme = Theme.of(context);
        final busy = controller.isBusy;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionCard(
              title: 'backup_section'.tr,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('backup_description'.tr, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      FilledButton.icon(
                        key: const ValueKey('backup_save'),
                        onPressed: busy ? null : controller.saveBackup,
                        icon: const Icon(Icons.save_alt),
                        label: Text('backup_save'.tr),
                      ),
                      OutlinedButton.icon(
                        key: const ValueKey('backup_share'),
                        onPressed: busy ? null : controller.shareBackup,
                        icon: const Icon(Icons.share_outlined),
                        label: Text('backup_share'.tr),
                      ),
                    ],
                  ),
                  BackupProgress(visible: controller.isWorkingOn(const {BackupTask.saveBackup, BackupTask.shareBackup})),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SectionCard(
              title: 'backup_restore_section'.tr,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('backup_restore_description'.tr, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: AppSpacing.md),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: OutlinedButton.icon(
                      key: const ValueKey('backup_restore'),
                      style: OutlinedButton.styleFrom(foregroundColor: theme.colorScheme.error),
                      onPressed: busy ? null : controller.restore,
                      icon: const Icon(Icons.settings_backup_restore),
                      label: Text('backup_restore'.tr),
                    ),
                  ),
                  BackupProgress(visible: controller.isWorkingOn(const {BackupTask.restore})),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
