import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/services/csv_export_service.dart';
import '../../../app/core/widgets/section_card.dart';
import '../../../app/theme/app_spacing.dart';
import '../backup_controller.dart';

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
          _BackupSection(),
          SizedBox(height: AppSpacing.lg),
          _ExportSection(),
        ],
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.visible});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    if (!visible) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LinearProgressIndicator(key: ValueKey('backup_progress')),
          const SizedBox(height: AppSpacing.xs),
          Text('backup_working'.tr, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _BackupSection extends StatelessWidget {
  const _BackupSection();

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
                  _Progress(visible: controller.isWorkingOn(const {BackupTask.saveBackup, BackupTask.shareBackup})),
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
                  _Progress(visible: controller.isWorkingOn(const {BackupTask.restore})),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ExportSection extends StatelessWidget {
  const _ExportSection();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<BackupController>(
      id: BackupController.exportId,
      builder: (controller) {
        final theme = Theme.of(context);
        final busy = controller.isBusy;
        return SectionCard(
          title: 'export_section'.tr,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('export_description'.tr, style: theme.textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.md),
              Text('export_dataset'.tr, style: theme.textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final dataset in ExportDataset.values)
                    ChoiceChip(
                      key: ValueKey('export_dataset_${dataset.name}'),
                      label: Text(dataset.labelKey.tr),
                      selected: controller.dataset == dataset,
                      onSelected: busy ? null : (_) => controller.setDataset(dataset),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text('export_range'.tr, style: theme.textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final range in ExportRange.values)
                    ChoiceChip(
                      key: ValueKey('export_range_${range.name}'),
                      label: Text(range.labelKey.tr),
                      selected: controller.range == range,
                      onSelected: busy ? null : (_) => controller.setRange(range),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  FilledButton.icon(
                    key: const ValueKey('export_save'),
                    onPressed: busy ? null : controller.saveCsv,
                    icon: const Icon(Icons.table_view_outlined),
                    label: Text('export_save'.tr),
                  ),
                  OutlinedButton.icon(
                    key: const ValueKey('export_share'),
                    onPressed: busy ? null : controller.shareCsv,
                    icon: const Icon(Icons.share_outlined),
                    label: Text('export_share'.tr),
                  ),
                ],
              ),
              _Progress(visible: controller.isWorkingOn(const {BackupTask.saveCsv, BackupTask.shareCsv})),
              const SizedBox(height: AppSpacing.md),
              Text('export_note'.tr, style: theme.textTheme.bodySmall),
            ],
          ),
        );
      },
    );
  }
}
