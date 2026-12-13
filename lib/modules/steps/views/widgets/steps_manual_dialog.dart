import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/helpers/validators.dart';
import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/utils/day_key.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../data/models/steps.dart';

class StepsManualDialog extends StatefulWidget {
  const StepsManualDialog({super.key, required this.today});

  final int today;

  @override
  State<StepsManualDialog> createState() => StepsManualDialogState();
}

class StepsManualDialogState extends State<StepsManualDialog> {
  final TextEditingController _steps = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late int _dayKey = widget.today;

  @override
  void dispose() {
    _steps.dispose();
    super.dispose();
  }

  static String? validate(String? value) {
    final number = Validators.parseNumber(value ?? '');
    if (number == null || number != number.roundToDouble() || !StepEntry.isValidSteps(number.round())) {
      return 'validation_steps_manual';
    }
    return null;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DayKey.toDate(_dayKey),
      firstDate: DateTime(2000),
      lastDate: DayKey.toDate(widget.today),
    );
    if (picked != null) setState(() => _dayKey = DayKey.fromDate(picked));
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(StepEntry(dayKey: _dayKey, steps: Validators.parseNumber(_steps.text)!.round()));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('steps_manual_add'.tr),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              key: const ValueKey('steps_manual_date'),
              onTap: _pickDate,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'steps_manual_date'.tr,
                  suffixIcon: const Icon(Icons.calendar_today_outlined),
                ),
                child: Text(AppFormatters.date(DayKey.toDate(_dayKey)), key: const ValueKey('steps_manual_date_value')),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              key: const ValueKey('steps_manual_count'),
              controller: _steps,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'steps_manual_count'.tr, suffixText: 'steps_unit'.tr),
              validator: (value) => validate(value)?.tr,
              onFieldSubmitted: (_) => _submit(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text('action_cancel'.tr)),
        FilledButton(key: const ValueKey('steps_manual_submit'), onPressed: _submit, child: Text('action_add'.tr)),
      ],
    );
  }
}
