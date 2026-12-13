import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../app/core/constants/app_enums.dart';
import '../../../app/core/utils/app_formatters.dart';
import '../../../app/core/utils/nutrition_format.dart';
import '../../../app/core/widgets/category_avatar.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../data/models/nutrients.dart';
import '../food_form_controller.dart';
import 'widgets/image_picker_field.dart';
import 'widgets/ingredients_editor.dart';
import 'widgets/nutrition_preview.dart';
import 'widgets/reference_basis_field.dart';

const SizedBox _gap = SizedBox(height: AppSpacing.lg);

class AppNumberField extends StatelessWidget {
  const AppNumberField({
    super.key,
    required this.controller,
    required this.label,
    this.suffix,
    this.validator,
    this.hint,
    this.textInputAction,
    this.focusNode,
    this.onEditingComplete,
  });

  final TextEditingController controller;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final VoidCallback? onEditingComplete;
  final String label;
  final String? suffix;
  final String? hint;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: textInputAction,
      onEditingComplete: onEditingComplete,
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩۰-۹.,٫]'))],
      decoration: InputDecoration(labelText: label, suffixText: suffix, hintText: hint),
      validator: validator,
    );
  }
}

class BasicStep extends StatelessWidget {
  const BasicStep({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FoodFormController>(
      id: FoodFormController.stepId,
      builder: (controller) => _buildFields(context, controller),
    );
  }

  Widget _buildFields(BuildContext context, FoodFormController controller) {
    final languageCode = Get.locale?.languageCode ?? 'en';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ImagePickerField(),
        _gap,
        TextFormField(
          key: const ValueKey('food_title_field'),
          controller: controller.titleController,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: 'food_title_label'.tr),
          validator: (value) => controller.validateTitle(value)?.tr,
        ),
        _gap,
        TextFormField(
          controller: controller.descriptionController,
          maxLines: 2,
          decoration: InputDecoration(labelText: 'food_description_label'.tr),
          validator: (value) => controller.validateOptionalText(value)?.tr,
        ),
        _gap,
        DropdownButtonFormField<int?>(
          key: const ValueKey('food_category_field'),
          initialValue: controller.categoryId,
          isExpanded: true,
          decoration: InputDecoration(labelText: 'food_category_label'.tr),
          items: [
            DropdownMenuItem<int?>(child: Text('category_none'.tr)),
            for (final category in controller.categories)
              DropdownMenuItem<int?>(
                value: category.id,
                child: Row(
                  children: [
                    CategoryAvatar(category: category, radius: 12),
                    const SizedBox(width: AppSpacing.sm),
                    Flexible(child: Text(category.localizedName(languageCode), overflow: TextOverflow.ellipsis)),
                  ],
                ),
              ),
          ],
          onChanged: controller.setCategory,
        ),
        _gap,
        Text('food_meal_type_label'.tr, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: AppSpacing.sm),
        MealTypeChips(selected: controller.mealType, onSelected: controller.setMealType),
      ],
    );
  }
}

class MealTypeChips extends StatelessWidget {
  const MealTypeChips({super.key, required this.selected, required this.onSelected, this.allowNone = true});

  final MealType? selected;
  final ValueChanged<MealType?> onSelected;
  final bool allowNone;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        if (allowNone)
          ChoiceChip(
            label: Text('meal_type_none'.tr),
            selected: selected == null,
            onSelected: (_) => onSelected(null),
          ),
        for (final type in MealType.values)
          ChoiceChip(
            key: ValueKey('meal_chip_${type.name}'),
            label: Text(type.labelKey.tr),
            selected: selected == type,
            onSelected: (_) => onSelected(type),
          ),
      ],
    );
  }
}

class NutritionStep extends StatelessWidget {
  const NutritionStep({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FoodFormController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ReferenceBasisField(),
        _gap,
        for (final key in NutrientKey.values) ...[
          AppNumberField(
            key: ValueKey('nutrient_${key.name}'),
            controller: controller.nutrientControllers[key]!,
            label: key.labelKey.tr,
            suffix: key.unitKey.tr,
            focusNode: controller.nutrientFocusNodes[key],
            textInputAction: controller.nextNutrient(key) == null ? TextInputAction.done : TextInputAction.next,
            onEditingComplete: () => _moveFocus(controller, key),
            validator: (value) => controller.validateNutrient(key, value)?.tr,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }

  void _moveFocus(FoodFormController controller, NutrientKey key) {
    final next = controller.nextNutrient(key);
    if (next == null) {
      controller.nutrientFocusNodes[key]!.unfocus();
    } else {
      controller.nutrientFocusNodes[next]!.requestFocus();
    }
  }
}

class PortionStep extends StatelessWidget {
  const PortionStep({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FoodFormController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GetBuilder<FoodFormController>(
          id: FoodFormController.portionId,
          builder: (controller) {
            final units = controller.availableConsumedUnits;
            final referenceUnit = controller.referenceUnit;
            final consumedUnit = controller.consumedUnit;
            final selectedUnit =
                consumedUnit != referenceUnit && units.contains(consumedUnit) ? consumedUnit : null;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  NutritionFormat.referenceBasis(controller.currentReference),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                _gap,
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: AppNumberField(
                        key: const ValueKey('quantity_field'),
                        controller: controller.quantityController,
                        label: 'portion_quantity_label'.tr,
                        validator: (value) => controller.validatePositive(value)?.tr,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<NutritionUnit?>(
                        key: ValueKey('consumed_unit_${referenceUnit?.name}_${units.length}'),
                        initialValue: selectedUnit,
                        isExpanded: true,
                        decoration: InputDecoration(labelText: 'portion_unit_label'.tr),
                        items: [
                          if (referenceUnit != null)
                            DropdownMenuItem<NutritionUnit?>(child: Text(referenceUnit.labelKey.tr))
                          else
                            DropdownMenuItem<NutritionUnit?>(child: Text('unit_none'.tr)),
                          for (final unit in units.where((unit) => unit != referenceUnit))
                            DropdownMenuItem<NutritionUnit?>(value: unit, child: Text(unit.labelKey.tr)),
                        ],
                        onChanged: controller.setConsumedUnit,
                        validator: (_) => controller.validateConsumedUnit()?.tr,
                      ),
                    ),
                  ],
                ),
                if (referenceUnit != null) ...[
                  _gap,
                  AppNumberField(
                    key: const ValueKey('serving_size_field'),
                    controller: controller.servingSizeController,
                    label: 'serving_size_label'.tr,
                    suffix: referenceUnit == NutritionUnit.milliliter ? 'unit_milliliter'.tr : 'unit_gram'.tr,
                    validator: (value) => controller.validatePositive(value)?.tr,
                  ),
                ],
              ],
            );
          },
        ),
        _gap,
        TextFormField(
          controller: controller.portionDescriptionController,
          decoration: InputDecoration(
            labelText: 'portion_description_label'.tr,
            hintText: 'portion_description_hint'.tr,
          ),
          validator: (value) => controller.validateOptionalText(value)?.tr,
        ),
        _gap,
        const NutritionPreview(),
      ],
    );
  }
}

class DetailsStep extends StatelessWidget {
  const DetailsStep({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FoodFormController>(
      id: FoodFormController.stepId,
      builder: (controller) => _buildFields(context, controller),
    );
  }

  Widget _buildFields(BuildContext context, FoodFormController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (controller.isEntry) ...[
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  key: const ValueKey('food_date_button'),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: controller.consumedAt,
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) controller.setDate(picked);
                  },
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text(AppFormatters.date(controller.consumedAt)),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(controller.consumedAt),
                    );
                    if (picked != null) controller.setTime(picked);
                  },
                  icon: const Icon(Icons.schedule),
                  label: Text(AppFormatters.time(controller.consumedAt)),
                ),
              ),
            ],
          ),
          _gap,
        ],
        TextFormField(
          controller: controller.notesController,
          maxLines: 3,
          decoration: InputDecoration(labelText: 'food_notes_label'.tr),
          validator: (value) => controller.validateOptionalText(value)?.tr,
        ),
        if (!controller.isEntry || !controller.isEdit) ...[
          _gap,
          SwitchListTile(
            key: const ValueKey('favorite_switch'),
            contentPadding: EdgeInsets.zero,
            value: controller.isFavorite,
            onChanged: controller.setFavorite,
            title: Text(controller.isEntry ? 'food_save_as_favorite'.tr : 'template_favorite'.tr),
            subtitle: controller.isEntry ? Text('food_save_as_favorite_hint'.tr) : null,
          ),
        ],
        if (!controller.isEntry) ...[
          _gap,
          const IngredientsEditor(),
        ],
      ],
    );
  }
}
