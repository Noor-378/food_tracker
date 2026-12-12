import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/nutrition_format.dart';
import '../../../../app/core/widgets/food_image.dart';
import '../../../../data/models/food_template.dart';
import '../../templates_controller.dart';

class TemplateTile extends StatelessWidget {
  const TemplateTile({super.key, required this.template});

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

enum _TemplateAction { use, edit, delete }
