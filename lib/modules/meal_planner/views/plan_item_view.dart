import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/constants/app_enums.dart';
import '../../../app/core/utils/nutrition_format.dart';
import '../../../app/core/widgets/food_image.dart';
import '../../../app/core/widgets/section_card.dart';
import '../../../app/core/widgets/state_views.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../data/models/nutrients.dart';
import '../../food/views/food_form_steps.dart';
import '../plan_item_controller.dart';

class PlanItemView extends StatelessWidget {
  const PlanItemView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PlanItemController>();
    return Scaffold(
      appBar: AppBar(title: Text((controller.args.isEdit ? 'planner_edit_item' : 'planner_add_item').tr)),
      body: GetBuilder<PlanItemController>(
        id: PlanItemController.bodyId,
        builder: (controller) {
          if (controller.isLoading) return const LoadingView();
          final error = controller.errorKey;
          if (error != null) return ErrorStateView(message: error.tr, onRetry: controller.load);
          return controller.hasDraft ? const _PortionEditor() : const _TemplateChooser();
        },
      ),
    );
  }
}

class _TemplateChooser extends StatelessWidget {
  const _TemplateChooser();

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PlanItemController>();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: TextField(
            key: const ValueKey('plan_item_search'),
            controller: controller.searchController,
            onChanged: controller.onQueryChanged,
            decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: 'planner_search_hint'.tr),
          ),
        ),
        Expanded(
          child: GetBuilder<PlanItemController>(
            id: PlanItemController.listId,
            builder: (controller) {
              if (controller.isLoadingTemplates && controller.templates.isEmpty) return const LoadingView();
              if (controller.templates.isEmpty) {
                return EmptyStateView(
                  icon: Icons.bookmarks_outlined,
                  message: (controller.searchController.text.trim().isEmpty
                          ? 'planner_no_templates'
                          : 'planner_no_results')
                      .tr,
                  action: FilledButton.tonal(
                    key: const ValueKey('plan_item_open_templates'),
                    onPressed: controller.openTemplates,
                    child: Text('templates_title'.tr),
                  ),
                );
              }
              return ListView.builder(
                itemCount: controller.templates.length,
                itemBuilder: (context, index) {
                  final template = controller.templates[index];
                  return ListTile(
                    key: ValueKey('plan_template_${template.id}'),
                    leading: FoodImage(relativePath: template.imagePath),
                    title: Text(template.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(
                      '${NutritionFormat.calories(template.perReference.calories)} · '
                      '${NutritionFormat.referenceBasis(template.reference)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: template.isFavorite ? const Icon(Icons.star, size: 18) : null,
                    onTap: () => controller.selectTemplate(template),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _PortionEditor extends StatelessWidget {
  const _PortionEditor();

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PlanItemController>();
    final draft = controller.draft!;
    final units = controller.availableUnits;
    return Form(
      autovalidateMode: controller.showErrors ? AutovalidateMode.always : AutovalidateMode.onUserInteraction,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          SectionCard(
            title: draft.title,
            trailing: controller.args.isEdit
                ? null
                : TextButton(
                    key: const ValueKey('plan_item_change'),
                    onPressed: controller.clearSelection,
                    child: Text('planner_change_food'.tr),
                  ),
            child: Text(NutritionFormat.referenceBasis(draft.reference)),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('food_meal_type_label'.tr, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: AppSpacing.sm),
          MealTypeChips(
            selected: controller.mealType,
            allowNone: false,
            onSelected: (value) {
              if (value != null) controller.setMealType(value);
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppNumberField(
                  key: const ValueKey('plan_item_quantity'),
                  controller: controller.quantityController,
                  label: 'planner_quantity_label'.tr,
                  hint: 'planner_quantity_hint'.tr,
                  validator: (value) => controller.validateQuantity(value)?.tr,
                ),
              ),
              if (units.isNotEmpty) ...[
                const SizedBox(width: AppSpacing.md),
                SizedBox(
                  width: 130,
                  child: DropdownButtonFormField<NutritionUnit>(
                    key: const ValueKey('plan_item_unit'),
                    initialValue: units.contains(controller.unit) ? controller.unit : units.first,
                    decoration: InputDecoration(labelText: 'portion_unit_label'.tr),
                    items: [
                      for (final unit in units) DropdownMenuItem(value: unit, child: Text(unit.labelKey.tr)),
                    ],
                    onChanged: controller.setUnit,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const _Preview(),
          const SizedBox(height: AppSpacing.xl),
          GetBuilder<PlanItemController>(
            id: PlanItemController.savingId,
            builder: (controller) => FilledButton(
              key: const ValueKey('plan_item_save'),
              onPressed: controller.isSaving ? null : controller.saveAndClose,
              child: Text('action_save'.tr),
            ),
          ),
        ],
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview();

  static const List<NutrientKey> _shown = [
    NutrientKey.calories,
    NutrientKey.protein,
    NutrientKey.carbs,
    NutrientKey.fat,
  ];

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PlanItemController>(
      id: PlanItemController.previewId,
      builder: (controller) {
        final item = controller.preview;
        if (item == null) return const SizedBox.shrink();
        final theme = Theme.of(context);
        return SectionCard(
          key: const ValueKey('plan_item_preview'),
          title: 'planner_preview'.tr,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final key in _shown)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Expanded(child: Text(key.labelKey.tr)),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          NutritionFormat.value(key, item.totals[key]),
                          key: ValueKey('plan_preview_${key.name}'),
                          textAlign: TextAlign.end,
                          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              if (item.plannedQuantity == null && item.reference.unit != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text('planner_whole_reference'.tr, style: theme.textTheme.bodySmall),
              ],
            ],
          ),
        );
      },
    );
  }
}
