import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/services/csv_export_service.dart';
import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../backup_controller.dart';
import 'backup_progress.dart';

class ExportSection extends StatelessWidget {
  const ExportSection({super.key});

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
              BackupProgress(visible: controller.isWorkingOn(const {BackupTask.saveCsv, BackupTask.shareCsv})),
              const SizedBox(height: AppSpacing.md),
              Text('export_note'.tr, style: theme.textTheme.bodySmall),
            ],
          ),
        );
      },
    );
  }
}
