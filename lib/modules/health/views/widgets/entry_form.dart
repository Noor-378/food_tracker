import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/widgets/confirm_dialog.dart';
import '../../../../app/core/widgets/state_views.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../journal_controller.dart';
import 'rating_row.dart';

class EntryForm extends StatelessWidget {
  const EntryForm({super.key});

  Future<void> _delete(JournalController controller) async {
    if (await ConfirmDialog.confirmDelete()) await controller.deleteDay(controller.dayKey);
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<JournalController>(
      id: JournalController.entryId,
      builder: (controller) {
        if (controller.isLoading) {
          return const Padding(padding: EdgeInsets.all(AppSpacing.xl), child: LoadingView());
        }
        final error = controller.errorKey;
        if (error != null) return ErrorStateView(message: error.tr, onRetry: controller.loadEntry);
        final theme = Theme.of(context);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('journal_rating_hint'.tr, style: theme.textTheme.bodySmall),
            const SizedBox(height: AppSpacing.sm),
            for (final metric in JournalController.ratingMetrics) RatingRow(metric: metric, controller: controller),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              key: const ValueKey('journal_sleep_field'),
              controller: controller.sleepController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (value) => controller.validateSleep(value)?.tr,
              decoration: InputDecoration(
                labelText: 'journal_sleepHours'.tr,
                suffixText: 'unit_hours'.tr,
                prefixIcon: const Icon(Icons.bedtime_outlined),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              key: const ValueKey('journal_notes_field'),
              controller: controller.notesController,
              minLines: 2,
              maxLines: 5,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (value) => controller.validateNotes(value)?.tr,
              decoration: InputDecoration(labelText: 'food_notes_label'.tr, alignLabelWithHint: true),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              key: const ValueKey('journal_save'),
              onPressed: controller.isSaving ? null : controller.save,
              icon: const Icon(Icons.check),
              label: Text('action_save'.tr),
            ),
            if (controller.saved != null) ...[
              const SizedBox(height: AppSpacing.sm),
              TextButton.icon(
                key: const ValueKey('journal_delete'),
                onPressed: () => _delete(controller),
                icon: const Icon(Icons.delete_outline),
                label: Text('journal_delete_day'.tr),
              ),
            ],
          ],
        );
      },
    );
  }
}
