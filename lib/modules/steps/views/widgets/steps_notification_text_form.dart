import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../data/models/steps.dart';

class StepsNotificationTextForm extends StatefulWidget {
  const StepsNotificationTextForm({
    super.key,
    required this.title,
    required this.body,
    required this.enabled,
    required this.onSave,
  });

  final String title;
  final String body;
  final bool enabled;
  final Future<bool> Function({required String title, required String body}) onSave;

  @override
  State<StepsNotificationTextForm> createState() => StepsNotificationTextFormState();
}

class StepsNotificationTextFormState extends State<StepsNotificationTextForm> {
  late final TextEditingController _title = TextEditingController(text: widget.title);
  late final TextEditingController _body = TextEditingController(text: widget.body);

  @override
  void didUpdateWidget(StepsNotificationTextForm oldWidget) {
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
    _title.clear();
    _body.clear();
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const ValueKey('steps_notification_title'),
          controller: _title,
          enabled: widget.enabled,
          maxLength: StepsSettings.maxTextLength,
          decoration: InputDecoration(
            labelText: 'steps_notification_title'.tr,
            hintText: 'steps_notification_default_title'.tr,
            floatingLabelBehavior: FloatingLabelBehavior.always,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          key: const ValueKey('steps_notification_body'),
          controller: _body,
          enabled: widget.enabled,
          maxLength: StepsSettings.maxTextLength,
          decoration: InputDecoration(
            labelText: 'steps_notification_body'.tr,
            hintText: 'steps_notification_default_body'.tr,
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
              key: const ValueKey('steps_notification_reset'),
              onPressed: widget.enabled ? _reset : null,
              child: Text('steps_notification_reset'.tr),
            ),
            FilledButton(
              key: const ValueKey('steps_notification_save'),
              onPressed: widget.enabled ? _save : null,
              child: Text('action_save'.tr),
            ),
          ],
        ),
      ],
    );
  }
}
