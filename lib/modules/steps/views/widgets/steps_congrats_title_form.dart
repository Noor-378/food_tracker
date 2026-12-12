import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../data/models/steps.dart';

class StepsCongratsTitleForm extends StatefulWidget {
  const StepsCongratsTitleForm({super.key, required this.title, required this.enabled, required this.onSave});

  final String title;
  final bool enabled;
  final Future<bool> Function(String title) onSave;

  @override
  State<StepsCongratsTitleForm> createState() => StepsCongratsTitleFormState();
}

class StepsCongratsTitleFormState extends State<StepsCongratsTitleForm> {
  late final TextEditingController _title = TextEditingController(text: widget.title);

  @override
  void didUpdateWidget(StepsCongratsTitleForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.title != widget.title && _title.text.trim() == oldWidget.title) _title.text = widget.title;
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    await widget.onSave(_title.text);
  }

  Future<void> _reset() async {
    _title.clear();
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const ValueKey('steps_congrats_title'),
          controller: _title,
          enabled: widget.enabled,
          maxLength: StepsSettings.maxTextLength,
          decoration: InputDecoration(
            labelText: 'steps_notification_title'.tr,
            hintText: 'steps_congrats_default_title'.tr,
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
              key: const ValueKey('steps_congrats_reset'),
              onPressed: widget.enabled ? _reset : null,
              child: Text('steps_notification_reset'.tr),
            ),
            FilledButton(
              key: const ValueKey('steps_congrats_save'),
              onPressed: widget.enabled ? _save : null,
              child: Text('action_save'.tr),
            ),
          ],
        ),
      ],
    );
  }
}
