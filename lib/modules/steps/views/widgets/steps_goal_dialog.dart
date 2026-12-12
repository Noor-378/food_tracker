import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/helpers/validators.dart';
import '../../../../data/models/steps.dart';

class StepsGoalDialog extends StatefulWidget {
  const StepsGoalDialog({super.key, required this.initial});

  final int initial;

  @override
  State<StepsGoalDialog> createState() => StepsGoalDialogState();
}

class StepsGoalDialogState extends State<StepsGoalDialog> {
  late final TextEditingController _controller = TextEditingController(text: '${widget.initial}');
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  static String? validate(String? value) {
    final number = Validators.parseNumber(value ?? '');
    if (number == null || number != number.roundToDouble() || !StepsSettings.isValidGoal(number.round())) {
      return 'validation_steps_goal';
    }
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(Validators.parseNumber(_controller.text)!.round());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('steps_goal'.tr),
      content: Form(
        key: _formKey,
        child: TextFormField(
          key: const ValueKey('steps_goal_field'),
          controller: _controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: 'steps_goal'.tr, suffixText: 'steps_unit'.tr),
          validator: (value) => validate(value)?.tr,
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text('action_cancel'.tr)),
        FilledButton(key: const ValueKey('steps_goal_submit'), onPressed: _submit, child: Text('action_save'.tr)),
      ],
    );
  }
}
