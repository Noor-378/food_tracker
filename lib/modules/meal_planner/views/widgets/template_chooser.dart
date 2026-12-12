import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/nutrition_format.dart';
import '../../../../app/core/widgets/food_image.dart';
import '../../../../app/core/widgets/state_views.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../plan_item_controller.dart';

class TemplateChooser extends StatelessWidget {
  const TemplateChooser({super.key});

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
