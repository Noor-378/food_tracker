import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/utils/nutrition_format.dart';
import '../../../app/core/widgets/food_image.dart';
import '../../../app/core/widgets/state_views.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../data/models/food_template.dart';
import '../templates_controller.dart';

enum _TemplateAction { use, edit, delete }

class TemplatesView extends StatelessWidget {
  const TemplatesView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<TemplatesController>();
    return Scaffold(
      appBar: AppBar(title: Text('templates_title'.tr)),
      floatingActionButton: FloatingActionButton(
        key: const ValueKey('add_template'),
        tooltip: 'template_add'.tr,
        onPressed: controller.openCreate,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
            child: TextField(
              controller: controller.searchController,
              onChanged: controller.onQueryChanged,
              decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: 'search_hint'.tr),
            ),
          ),
          GetBuilder<TemplatesController>(
            id: TemplatesController.filterId,
            builder: (controller) => SwitchListTile(
              key: const ValueKey('favorites_only_switch'),
              value: controller.favoritesOnly,
              onChanged: controller.setFavoritesOnly,
              title: Text('templates_favorites_only'.tr),
            ),
          ),
          Expanded(
            child: GetBuilder<TemplatesController>(
              id: TemplatesController.listId,
              builder: (controller) {
                if (controller.isLoading) return const LoadingView();
                final error = controller.errorKey;
                if (error != null) return ErrorStateView(message: error.tr, onRetry: controller.load);
                if (controller.templates.isEmpty) {
                  return EmptyStateView(icon: Icons.bookmarks_outlined, message: 'templates_empty'.tr);
                }
                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 88),
                  itemCount: controller.templates.length,
                  itemBuilder: (context, index) => _TemplateTile(template: controller.templates[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TemplateTile extends StatelessWidget {
  const _TemplateTile({required this.template});

  final FoodTemplate template;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<TemplatesController>();
    return ListTile(
      key: ValueKey('template_${template.id}'),
      leading: FoodImage(relativePath: template.imagePath),
      title: Text(template.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${NutritionFormat.referenceBasis(template.reference)} · '
        '${NutritionFormat.calories(template.perReference.calories)}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      onTap: () => controller.useTemplate(template),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            key: ValueKey('template_favorite_${template.id}'),
            tooltip: template.isFavorite ? 'favorite_remove'.tr : 'favorite_add'.tr,
            onPressed: () => controller.toggleFavorite(template),
            icon: Icon(template.isFavorite ? Icons.star : Icons.star_border),
          ),
          PopupMenuButton<_TemplateAction>(
            tooltip: 'action_more'.tr,
            onSelected: (action) {
              switch (action) {
                case _TemplateAction.use:
                  controller.useTemplate(template);
                case _TemplateAction.edit:
                  controller.openEdit(template);
                case _TemplateAction.delete:
                  controller.delete(template);
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: _TemplateAction.use, child: Text('template_use'.tr)),
              PopupMenuItem(value: _TemplateAction.edit, child: Text('action_edit'.tr)),
              PopupMenuItem(value: _TemplateAction.delete, child: Text('action_delete'.tr)),
            ],
          ),
        ],
      ),
    );
  }
}
