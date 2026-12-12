import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../app/core/constants/app_enums.dart';
import '../../../app/core/utils/app_formatters.dart';
import '../../../app/theme/app_spacing.dart';
import '../measurements_controller.dart';
import '../weight_controller.dart';

typedef TextValidator = String? Function(String? value);

final List<TextInputFormatter> _numberFormatters = [FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩۰-۹.,٫]'))];

class DateTimeTile extends StatelessWidget {
  const DateTimeTile({super.key, required this.value, required this.onChanged, required this.lastDate, this.errorText});

  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  final DateTime lastDate;
  final String? errorText;

  Future<void> _pick(BuildContext context) async {
    final date = await showDatePicker(
      context: context,
      initialDate: value.isAfter(lastDate) ? lastDate : value,
      firstDate: DateTime(2000),
      lastDate: lastDate,
    );
    if (date == null || !context.mounted) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(value));
    if (time == null) return;
    onChanged(DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      key: const ValueKey('entry_date_time'),
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.event_outlined),
      title: Text(AppFormatters.dateTime(value)),
      subtitle: errorText == null
          ? null
          : Text(errorText!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
      onTap: () => _pick(context),
    );
  }
}

class WeightEntryDialog extends StatefulWidget {
  const WeightEntryDialog({
    super.key,
    required this.unitLabel,
    required this.validateWeight,
    required this.validateDate,
    required this.now,
    this.initial,
  });

  final String unitLabel;
  final TextValidator validateWeight;
  final String? Function(DateTime value) validateDate;
  final DateTime now;
  final WeightInput? initial;

  @override
  State<WeightEntryDialog> createState() => _WeightEntryDialogState();
}

class _WeightEntryDialogState extends State<WeightEntryDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _value = TextEditingController(text: widget.initial?.value ?? '');
  late final TextEditingController _notes = TextEditingController(text: widget.initial?.notes ?? '');
  late DateTime _at = widget.initial?.at ?? widget.now;
  String? _dateError;

  @override
  void dispose() {
    _value.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _submit() {
    final dateError = widget.validateDate(_at)?.tr;
    setState(() => _dateError = dateError);
    if (!_formKey.currentState!.validate() || dateError != null) return;
    Navigator.of(context).pop(
      WeightInput(id: widget.initial?.id, value: _value.text, at: _at, notes: _notes.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text((widget.initial?.id == null ? 'weight_add' : 'weight_edit').tr),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const ValueKey('weight_value_field'),
                controller: _value,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: _numberFormatters,
                decoration: InputDecoration(labelText: 'weight_value'.tr, suffixText: widget.unitLabel),
                validator: (value) => widget.validateWeight(value)?.tr,
              ),
              const SizedBox(height: AppSpacing.sm),
              DateTimeTile(
                value: _at,
                lastDate: widget.now,
                errorText: _dateError,
                onChanged: (value) => setState(() => _at = value),
              ),
              TextFormField(
                key: const ValueKey('weight_notes_field'),
                controller: _notes,
                maxLength: 200,
                decoration: InputDecoration(labelText: 'food_notes_label'.tr),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text('action_cancel'.tr)),
        FilledButton(key: const ValueKey('weight_submit'), onPressed: _submit, child: Text('action_save'.tr)),
      ],
    );
  }
}

class ProfileResult {
  const ProfileResult(this.height, this.target);

  final String height;
  final String target;
}

class ProfileDialog extends StatefulWidget {
  const ProfileDialog({
    super.key,
    required this.height,
    required this.target,
    required this.heightUnitLabel,
    required this.weightUnitLabel,
    required this.validateHeight,
    required this.validateTarget,
  });

  final String height;
  final String target;
  final String heightUnitLabel;
  final String weightUnitLabel;
  final TextValidator validateHeight;
  final TextValidator validateTarget;

  @override
  State<ProfileDialog> createState() => _ProfileDialogState();
}

class _ProfileDialogState extends State<ProfileDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _height = TextEditingController(text: widget.height);
  late final TextEditingController _target = TextEditingController(text: widget.target);

  @override
  void dispose() {
    _height.dispose();
    _target.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('profile_title'.tr),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const ValueKey('profile_height_field'),
                controller: _height,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: _numberFormatters,
                decoration: InputDecoration(labelText: 'profile_height'.tr, suffixText: widget.heightUnitLabel),
                validator: (value) => widget.validateHeight(value)?.tr,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                key: const ValueKey('profile_target_field'),
                controller: _target,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: _numberFormatters,
                decoration: InputDecoration(labelText: 'profile_target_weight'.tr, suffixText: widget.weightUnitLabel),
                validator: (value) => widget.validateTarget(value)?.tr,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text('action_cancel'.tr)),
        FilledButton(
          key: const ValueKey('profile_submit'),
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.of(context).pop(ProfileResult(_height.text, _target.text));
            }
          },
          child: Text('action_save'.tr),
        ),
      ],
    );
  }
}

class MeasurementEntryDialog extends StatefulWidget {
  const MeasurementEntryDialog({
    super.key,
    required this.unitLabel,
    required this.validateValue,
    required this.validateCustomName,
    required this.validateDate,
    required this.now,
    this.customNames = const [],
    this.initial,
    this.lockType = false,
  });

  final String unitLabel;
  final TextValidator validateValue;
  final String? Function(MeasurementType type, String? value) validateCustomName;
  final String? Function(DateTime value) validateDate;
  final DateTime now;
  final List<String> customNames;
  final MeasurementInput? initial;
  final bool lockType;

  @override
  State<MeasurementEntryDialog> createState() => _MeasurementEntryDialogState();
}

class _MeasurementEntryDialogState extends State<MeasurementEntryDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late MeasurementType _type = widget.initial?.type ?? MeasurementType.waist;
  late final TextEditingController _name = TextEditingController(text: widget.initial?.customName ?? '');
  late final TextEditingController _value = TextEditingController(text: widget.initial?.value ?? '');
  late final TextEditingController _notes = TextEditingController(text: widget.initial?.notes ?? '');
  late DateTime _at = widget.initial?.at ?? widget.now;
  String? _dateError;

  @override
  void dispose() {
    _name.dispose();
    _value.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _submit() {
    final dateError = widget.validateDate(_at)?.tr;
    setState(() => _dateError = dateError);
    if (!_formKey.currentState!.validate() || dateError != null) return;
    Navigator.of(context).pop(
      MeasurementInput(
        id: widget.initial?.id,
        type: _type,
        customName: _type == MeasurementType.custom ? _name.text.trim() : null,
        value: _value.text,
        at: _at,
        notes: _notes.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text((widget.initial?.id == null ? 'measurement_add' : 'measurement_edit').tr),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<MeasurementType>(
                key: const ValueKey('measurement_type_field'),
                initialValue: _type,
                isExpanded: true,
                decoration: InputDecoration(labelText: 'measurement_type'.tr),
                items: [
                  for (final type in MeasurementType.values)
                    DropdownMenuItem(value: type, child: Text(type.labelKey.tr)),
                ],
                onChanged: widget.lockType ? null : (value) => setState(() => _type = value ?? _type),
              ),
              if (_type == MeasurementType.custom) ...[
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  key: const ValueKey('measurement_name_field'),
                  controller: _name,
                  enabled: !widget.lockType,
                  maxLength: 40,
                  decoration: InputDecoration(labelText: 'measurement_custom_name'.tr),
                  validator: (value) => widget.validateCustomName(_type, value)?.tr,
                ),
                if (!widget.lockType && widget.customNames.isNotEmpty)
                  Wrap(
                    spacing: AppSpacing.xs,
                    children: [
                      for (final name in widget.customNames)
                        ActionChip(label: Text(name), onPressed: () => setState(() => _name.text = name)),
                    ],
                  ),
              ],
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                key: const ValueKey('measurement_value_field'),
                controller: _value,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: _numberFormatters,
                decoration: InputDecoration(labelText: 'measurement_value'.tr, suffixText: widget.unitLabel),
                validator: (value) => widget.validateValue(value)?.tr,
              ),
              const SizedBox(height: AppSpacing.sm),
              DateTimeTile(
                value: _at,
                lastDate: widget.now,
                errorText: _dateError,
                onChanged: (value) => setState(() => _at = value),
              ),
              TextFormField(
                controller: _notes,
                maxLength: 200,
                decoration: InputDecoration(labelText: 'food_notes_label'.tr),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text('action_cancel'.tr)),
        FilledButton(key: const ValueKey('measurement_submit'), onPressed: _submit, child: Text('action_save'.tr)),
      ],
    );
  }
}
