import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/constants/app_enums.dart';
import '../../../app/core/utils/app_formatters.dart';
import '../../../app/core/utils/day_key.dart';
import '../../../app/core/widgets/section_card.dart';
import '../../../app/core/widgets/state_views.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../data/models/reminder.dart';
import '../reminder_form_controller.dart';
import '../reminders_controller.dart';
import 'reminders_view.dart';
import 'widgets/reminder_sound_card.dart';

class ReminderFormView extends StatelessWidget {
  const ReminderFormView({super.key});

  Future<void> _pickTime(
    BuildContext context,
    ReminderFormController controller,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: controller.hour, minute: controller.minute),
    );
    if (picked != null) controller.setTime(picked.hour, picked.minute);
  }

  Future<void> _pickDate(
    BuildContext context,
    ReminderFormController controller,
  ) async {
    final first = controller.firstSelectableDate;
    final current = controller.onceDayKey == null
        ? first
        : DayKey.toDate(controller.onceDayKey!);
    final picked = await showDatePicker(
      context: context,
      firstDate: first,
      lastDate: DateTime(first.year + 2, first.month, first.day),
      initialDate: current.isBefore(first) ? first : current,
    );
    if (picked != null) controller.setOnceDate(picked);
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ReminderFormController>();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          controller.isEditing
              ? 'reminder_edit_title'.tr
              : 'reminder_new_title'.tr,
        ),
      ),
      body: GetBuilder<ReminderFormController>(
        id: ReminderFormController.formId,
        builder: (controller) {
          if (controller.isLoading) return const LoadingView();
          final loadError = controller.loadErrorKey;
          if (loadError != null) return ErrorStateView(message: loadError.tr);
          final theme = Theme.of(context);
          final error = controller.errorKey;
          return ListView(
            key: const ValueKey('reminder_form_list'),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            children: [
              SectionCard(
                title: 'reminder_type'.tr,
                child: Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final kind in ReminderKind.values)
                      ChoiceChip(
                        key: ValueKey('reminder_kind_${kind.name}'),
                        avatar: Icon(RemindersView.iconFor(kind), size: 18),
                        label: Text(kind.labelKey.tr),
                        selected: controller.kind == kind,
                        onSelected: (_) => controller.setKind(kind),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      key: const ValueKey('reminder_title_field'),
                      controller: controller.titleController,
                      maxLength: Reminder.maxTitleLength,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: 'reminder_title_label'.tr,
                      ),
                    ),
                    TextField(
                      key: const ValueKey('reminder_body_field'),
                      controller: controller.bodyController,
                      maxLength: Reminder.maxBodyLength,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: 'reminder_body_label'.tr,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              SectionCard(
                title: 'reminder_when'.tr,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ListTile(
                      key: const ValueKey('reminder_time'),
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.schedule),
                      title: Text('reminder_time_label'.tr),
                      trailing: Text(
                        RemindersController.timeText(
                          controller.hour,
                          controller.minute,
                        ),
                        key: const ValueKey('reminder_time_value'),
                        style: theme.textTheme.titleMedium,
                      ),
                      onTap: () => _pickTime(context, controller),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SegmentedButton<ReminderRepeat>(
                      segments: [
                        for (final repeat in ReminderRepeat.values)
                          ButtonSegment(
                            value: repeat,
                            label: Text(
                              repeat.labelKey.tr,
                              key: ValueKey('reminder_repeat_${repeat.name}'),
                            ),
                          ),
                      ],
                      selected: {controller.repeat},
                      showSelectedIcon: false,
                      onSelectionChanged: (selection) =>
                          controller.setRepeat(selection.first),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (controller.repeat == ReminderRepeat.weekdays)
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          for (final day in RemindersController.weekdayOrder)
                            FilterChip(
                              key: ValueKey('reminder_day_$day'),
                              label: Text(RemindersController.weekdayName(day)),
                              selected: controller.weekdays.contains(day),
                              onSelected: (_) => controller.toggleWeekday(day),
                            ),
                        ],
                      ),
                    if (controller.repeat == ReminderRepeat.once)
                      ListTile(
                        key: const ValueKey('reminder_date'),
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.event),
                        title: Text('reminder_date_label'.tr),
                        trailing: Text(
                          controller.onceDayKey == null
                              ? 'value_missing'.tr
                              : AppFormatters.dayKey(controller.onceDayKey!),
                          style: theme.textTheme.titleMedium,
                        ),
                        onTap: () => _pickDate(context, controller),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const ReminderSoundCard(), // TODO
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: Text(
                    error.tr,
                    key: const ValueKey('reminder_form_error'),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton.icon(
                key: const ValueKey('reminder_save'),
                onPressed: controller.isSaving ? null : controller.save,
                icon: const Icon(Icons.check),
                label: Text('action_save'.tr),
              ),
            ],
          );
        },
      ),
    );
  }
}
