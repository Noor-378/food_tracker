import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../app/core/utils/app_formatters.dart';
import '../../../app/core/utils/date_range.dart';
import '../../../app/core/utils/day_key.dart';
import '../../../app/theme/app_spacing.dart';
import '../shopping_list_controller.dart';
import '../shopping_lists_controller.dart';

typedef TextValidator = String? Function(String? value);

class ShoppingNameDialog extends StatefulWidget {
  const ShoppingNameDialog({super.key, required this.title, required this.initial, required this.validate});

  final String title;
  final String initial;
  final TextValidator validate;

  @override
  State<ShoppingNameDialog> createState() => _ShoppingNameDialogState();
}

class _ShoppingNameDialogState extends State<ShoppingNameDialog> {
  late final TextEditingController _controller = TextEditingController(text: widget.initial);
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: TextFormField(
          key: const ValueKey('shopping_name_field'),
          controller: _controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: 'shopping_list_name'.tr),
          validator: (value) => widget.validate(value)?.tr,
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text('action_cancel'.tr)),
        FilledButton(key: const ValueKey('shopping_name_submit'), onPressed: _submit, child: Text('action_save'.tr)),
      ],
    );
  }
}

class ShoppingGenerateDialog extends StatefulWidget {
  const ShoppingGenerateDialog({super.key, required this.controller, this.initialRange});

  final ShoppingListsController controller;
  final DayRange? initialRange;

  @override
  State<ShoppingGenerateDialog> createState() => _ShoppingGenerateDialogState();
}

class _ShoppingGenerateDialogState extends State<ShoppingGenerateDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late ShoppingRangePreset _preset;
  late DayRange _range;
  late final TextEditingController _name;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialRange;
    _preset = initial == null ? ShoppingRangePreset.thisWeek : ShoppingRangePreset.custom;
    _range = initial ?? widget.controller.rangeFor(ShoppingRangePreset.thisWeek);
    _name = TextEditingController(text: widget.controller.defaultName(_range));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _select(ShoppingRangePreset preset) async {
    if (preset != ShoppingRangePreset.custom) {
      setState(() {
        _preset = preset;
        _range = widget.controller.rangeFor(preset);
      });
      return;
    }
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDateRange: DateTimeRange(start: DayKey.toDate(_range.startDayKey), end: DayKey.toDate(_range.endDayKey)),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _preset = ShoppingRangePreset.custom;
      _range = DayRange(DayKey.fromDate(picked.start), DayKey.fromDate(picked.end));
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(ShoppingGenerateRequest(name: _name.text.trim(), range: _range));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text('shopping_from_plan'.tr),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const ValueKey('shopping_generate_name'),
                controller: _name,
                decoration: InputDecoration(labelText: 'shopping_list_name'.tr),
                validator: (value) => widget.controller.validateName(value)?.tr,
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final preset in ShoppingRangePreset.values)
                    ChoiceChip(
                      key: ValueKey('shopping_range_${preset.name}'),
                      label: Text('shopping_range_${preset.name}'.tr),
                      selected: _preset == preset,
                      showCheckmark: false,
                      onSelected: (_) => _select(preset),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '${AppFormatters.dayKey(_range.startDayKey)} – ${AppFormatters.dayKey(_range.endDayKey)}',
                key: const ValueKey('shopping_generate_range'),
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text('shopping_from_plan_hint'.tr, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text('action_cancel'.tr)),
        FilledButton(
          key: const ValueKey('shopping_generate_submit'),
          onPressed: _submit,
          child: Text('shopping_generate'.tr),
        ),
      ],
    );
  }
}

class ShoppingItemDialog extends StatefulWidget {
  const ShoppingItemDialog({super.key, required this.controller, this.initial});

  final ShoppingListController controller;
  final ShoppingItemInput? initial;

  @override
  State<ShoppingItemDialog> createState() => _ShoppingItemDialogState();
}

class _ShoppingItemDialogState extends State<ShoppingItemDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(text: widget.initial?.name ?? '');
  late final TextEditingController _quantity = TextEditingController(text: widget.initial?.quantity ?? '');
  late final TextEditingController _unit = TextEditingController(text: widget.initial?.unit ?? '');
  late final TextEditingController _category = TextEditingController(text: widget.initial?.category ?? '');

  @override
  void dispose() {
    _name.dispose();
    _quantity.dispose();
    _unit.dispose();
    _category.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      ShoppingItemInput(
        id: widget.initial?.id,
        name: _name.text,
        quantity: _quantity.text,
        unit: _unit.text,
        category: _category.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return AlertDialog(
      title: Text(widget.initial?.id == null ? 'shopping_add_item'.tr : 'shopping_edit_item'.tr),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const ValueKey('shopping_item_name'),
                controller: _name,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: 'shopping_item_name'.tr),
                validator: (value) => controller.validateName(value)?.tr,
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      key: const ValueKey('shopping_item_quantity'),
                      controller: _quantity,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩۰-۹.,٫]'))],
                      decoration: InputDecoration(labelText: 'shopping_item_quantity'.tr),
                      validator: (value) => controller.validateQuantity(value)?.tr,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: TextFormField(
                      key: const ValueKey('shopping_item_unit'),
                      controller: _unit,
                      decoration: InputDecoration(labelText: 'shopping_item_unit'.tr),
                      validator: (value) => controller.validateUnit(value)?.tr,
                    ),
                  ),
                ],
              ),
              TextFormField(
                key: const ValueKey('shopping_item_category'),
                controller: _category,
                decoration: InputDecoration(labelText: 'shopping_item_category'.tr),
                validator: (value) => controller.validateCategory(value)?.tr,
              ),
              if (controller.categories.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final label in controller.categories)
                      ActionChip(label: Text(label), onPressed: () => _category.text = label),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text('action_cancel'.tr)),
        FilledButton(key: const ValueKey('shopping_item_submit'), onPressed: _submit, child: Text('action_save'.tr)),
      ],
    );
  }
}
