import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../app/core/constants/app_enums.dart';
import '../../../app/core/services/image_storage_service.dart';
import '../../../app/core/utils/app_formatters.dart';
import '../../../app/core/utils/nutrition_format.dart';
import '../../../app/core/widgets/category_avatar.dart';
import '../../../app/core/widgets/food_image.dart';
import '../../../app/core/widgets/section_card.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../data/models/nutrients.dart';
import '../food_form_controller.dart';

const SizedBox _gap = SizedBox(height: AppSpacing.lg);

class AppNumberField extends StatelessWidget {
  const AppNumberField({
    super.key,
    required this.controller,
    required this.label,
    this.suffix,
    this.validator,
    this.hint,
  });

  final TextEditingController controller;
  final String label;
  final String? suffix;
  final String? hint;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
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
        const _ImagePickerField(),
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

class _ImagePickerField extends StatelessWidget {
  const _ImagePickerField();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FoodFormController>(
      id: FoodFormController.imageId,
      builder: (controller) {
        final path = controller.imagePath;
        return Row(
          children: [
            FoodImage(relativePath: path, width: 72, height: 72, borderRadius: AppSpacing.radius),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => controller.pickImage(ImagePickSource.camera),
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: Text('image_camera'.tr),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => controller.pickImage(ImagePickSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: Text('image_gallery'.tr),
                  ),
                  if (path != null)
                    TextButton.icon(
                      onPressed: controller.removeImage,
                      icon: const Icon(Icons.delete_outline),
                      label: Text('image_remove'.tr),
                    ),
                ],
              ),
            ),
          ],
        );
      },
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
        Text('nutrition_optional_hint'.tr, style: Theme.of(context).textTheme.bodySmall),
        _gap,
        const _ReferenceBasisField(),
        _gap,
        for (final key in NutrientKey.values) ...[
          AppNumberField(
            key: ValueKey('nutrient_${key.name}'),
            controller: controller.nutrientControllers[key]!,
            label: key.labelKey.tr,
            suffix: key.unitKey.tr,
            validator: (value) => controller.validateNutrient(key, value)?.tr,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }
}

class _ReferenceBasisField extends StatelessWidget {
  const _ReferenceBasisField();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FoodFormController>(
      id: FoodFormController.portionId,
      builder: (controller) {
        final unit = controller.referenceUnit;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<NutritionUnit?>(
              key: const ValueKey('reference_unit_field'),
              initialValue: unit,
              isExpanded: true,
              decoration: InputDecoration(labelText: 'reference_basis_label'.tr),
              items: [
                DropdownMenuItem<NutritionUnit?>(child: Text('reference_whole_portion'.tr)),
                for (final option in NutritionUnit.values)
                  DropdownMenuItem<NutritionUnit?>(
                    value: option,
                    child: Text('reference_per_unit_${option.name}'.tr),
                  ),
              ],
              onChanged: controller.setReferenceUnit,
            ),
            if (unit != null) ...[
              const SizedBox(height: AppSpacing.md),
              AppNumberField(
                key: const ValueKey('reference_amount_field'),
                controller: controller.referenceAmountController,
                label: 'reference_amount_label'.tr,
                suffix: unit.labelKey.tr,
                hint: AppFormatters.number(unit == NutritionUnit.serving ? 1 : 100),
                validator: (value) => controller.validatePositive(value)?.tr,
              ),
            ],
          ],
        );
      },
    );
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
        const _NutritionPreview(),
      ],
    );
  }
}

class _NutritionPreview extends StatelessWidget {
  const _NutritionPreview();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FoodFormController>(
      id: FoodFormController.previewId,
      builder: (controller) {
        final colors = AppColors.of(context);
        if (!controller.previewUnitValid) {
          return SectionCard(
            title: 'preview_title'.tr,
            child: Text('validation_unit_incompatible'.tr, style: TextStyle(color: colors.warning)),
          );
        }
        final totals = controller.previewTotals;
        return SectionCard(
          key: const ValueKey('nutrition_preview'),
          title: 'preview_title'.tr,
          child: totals.isEmpty
              ? Text('preview_no_data'.tr, style: TextStyle(color: colors.incomplete))
              : Column(
                  children: [
                    for (final key in [NutrientKey.calories, ...NutrientKey.macros])
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            Expanded(child: Text(key.labelKey.tr)),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                NutritionFormat.value(key, totals[key]),
                                textAlign: TextAlign.end,
                                style: TextStyle(color: totals[key] == null ? colors.incomplete : null),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        );
      },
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
          const _IngredientsEditor(),
        ],
      ],
    );
  }
}

class _IngredientsEditor extends StatelessWidget {
  const _IngredientsEditor();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FoodFormController>(
      id: FoodFormController.ingredientsId,
      builder: (controller) {
        return SectionCard(
          title: 'ingredients_title'.tr,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (controller.ingredients.isEmpty)
                Text('ingredients_empty'.tr, style: Theme.of(context).textTheme.bodySmall),
              for (var index = 0; index < controller.ingredients.length; index++)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(controller.ingredients[index].name),
                  subtitle: controller.ingredients[index].quantity == null
                      ? null
                      : Text(
                          '${AppFormatters.number(controller.ingredients[index].quantity)} '
                          '${controller.ingredients[index].unit ?? ''}',
                        ),
                  trailing: IconButton(
                    tooltip: 'action_delete'.tr,
                    icon: const Icon(Icons.close),
                    onPressed: () => controller.removeIngredient(index),
                  ),
                ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                key: const ValueKey('ingredient_name_field'),
                controller: controller.ingredientNameController,
                decoration: InputDecoration(labelText: 'ingredient_name_label'.tr),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: AppNumberField(
                      controller: controller.ingredientQuantityController,
                      label: 'ingredient_quantity_label'.tr,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: TextField(
                      controller: controller.ingredientUnitController,
                      decoration: InputDecoration(labelText: 'ingredient_unit_label'.tr),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  key: const ValueKey('add_ingredient_button'),
                  onPressed: () {
                    final error = controller.addIngredient();
                    if (error != null) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(error.tr)));
                    }
                  },
                  icon: const Icon(Icons.add),
                  label: Text('ingredient_add'.tr),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
