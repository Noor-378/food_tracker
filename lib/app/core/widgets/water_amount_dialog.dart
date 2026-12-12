import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/repositories/water_repository.dart';
import '../helpers/validators.dart';

class WaterAmountDialog extends StatefulWidget {
  const WaterAmountDialog({super.key});

  @override
  State<WaterAmountDialog> createState() => WaterAmountDialogState();
}

class WaterAmountDialogState extends State<WaterAmountDialog> {
  final TextEditingController _controller = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(Validators.parseNumber(_controller.text)!.round());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('dashboard_water_custom'.tr),
      content: Form(
        key: _formKey,
        child: TextFormField(
          key: const ValueKey('water_custom_field'),
          controller: _controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: 'dashboard_water_amount'.tr, suffixText: 'unit_milliliter'.tr),
          validator: (value) =>
              Validators.requiredPositive(value, max: WaterRepository.maxSingleAmountMl.toDouble())?.tr,
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text('action_cancel'.tr)),
        FilledButton(key: const ValueKey('water_custom_submit'), onPressed: _submit, child: Text('action_add'.tr)),
      ],
    );
  }
}
