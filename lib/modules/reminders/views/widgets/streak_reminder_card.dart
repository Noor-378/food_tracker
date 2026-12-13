import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../data/models/streak_reminder.dart';
import '../../streak_reminder_controller.dart';

class StreakReminderCard extends StatelessWidget {
  const StreakReminderCard({super.key});

  Future<void> _pickTime(BuildContext context, StreakReminderController controller) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: controller.settings.hour, minute: controller.settings.minute),
    );
    if (picked != null) await controller.setTime(picked.hour, picked.minute);
  }

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<StreakReminderController>()) return const SizedBox.shrink();
    return GetBuilder<StreakReminderController>(
      id: StreakReminderController.cardId,
      builder: (controller) {
        if (controller.isLoading) return const SizedBox.shrink();
        final theme = Theme.of(context);
        final settings = controller.settings;
        return Padding(
          padding: const EdgeInsets.only(top: AppSpacing.lg),
          child: SectionCard(
            key: const ValueKey('streak_reminder_card'),
            title: 'streak_reminder_title'.tr,
            trailing: Switch(
              key: const ValueKey('streak_reminder_switch'),
              value: settings.enabled,
              onChanged: controller.setEnabled,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'streak_reminder_description'.tr,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    OutlinedButton.icon(
                      key: const ValueKey('streak_reminder_time'),
                      onPressed: settings.enabled ? () => _pickTime(context, controller) : null,
                      icon: const Icon(Icons.schedule),
                      label: Text(controller.timeText),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        controller.statusText,
                        key: const ValueKey('streak_reminder_next'),
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                StreakReminderTextForm(
                  title: settings.title,
                  body: settings.body,
                  enabled: settings.enabled,
                  onSave: controller.saveText,
                  onReset: controller.resetText,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class StreakReminderTextForm extends StatefulWidget {
  const StreakReminderTextForm({
    super.key,
    required this.title,
    required this.body,
    required this.enabled,
    required this.onSave,
    required this.onReset,
  });

  final String title;
  final String body;
  final bool enabled;
  final Future<bool> Function({required String title, required String body}) onSave;
  final Future<bool> Function() onReset;

  @override
  State<StreakReminderTextForm> createState() => _StreakReminderTextFormState();
}

class _StreakReminderTextFormState extends State<StreakReminderTextForm> {
  late final TextEditingController _title = TextEditingController(text: widget.title);
  late final TextEditingController _body = TextEditingController(text: widget.body);

  @override
  void didUpdateWidget(StreakReminderTextForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.title != widget.title && _title.text.trim() == oldWidget.title) _title.text = widget.title;
    if (oldWidget.body != widget.body && _body.text.trim() == oldWidget.body) _body.text = widget.body;
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    await widget.onSave(title: _title.text, body: _body.text);
  }

  Future<void> _reset() async {
    FocusScope.of(context).unfocus();
    _title.clear();
    _body.clear();
    await widget.onReset();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const ValueKey('streak_reminder_title_field'),
          controller: _title,
          enabled: widget.enabled,
          maxLength: StreakReminderSettings.maxTitleLength,
          decoration: InputDecoration(
            labelText: 'streak_reminder_title_label'.tr,
            hintText: 'streak_reminder_default_title'.tr,
            floatingLabelBehavior: FloatingLabelBehavior.always,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          key: const ValueKey('streak_reminder_body_field'),
          controller: _body,
          enabled: widget.enabled,
          maxLength: StreakReminderSettings.maxBodyLength,
          minLines: 1,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: 'streak_reminder_body_label'.tr,
            hintText: 'streak_reminder_default_body'.tr,
            helperText: 'streak_reminder_token_hint'.tr,
            helperMaxLines: 2,
            hintMaxLines: 3,
            floatingLabelBehavior: FloatingLabelBehavior.always,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          alignment: WrapAlignment.end,
          children: [
            TextButton(
              key: const ValueKey('streak_reminder_reset'),
              onPressed: widget.enabled ? _reset : null,
              child: Text('streak_reminder_reset'.tr),
            ),
            FilledButton(
              key: const ValueKey('streak_reminder_save'),
              onPressed: widget.enabled ? _save : null,
              child: Text('action_save'.tr),
            ),
          ],
        ),
      ],
    );
  }
}