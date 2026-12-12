import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/constants/category_icons.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../categories_controller.dart';

class CategoryEditorDialog extends StatelessWidget {
  const CategoryEditorDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CategoriesController>(
      id: CategoriesController.editorId,
      builder: (controller) {
        final scheme = Theme.of(context).colorScheme;
        return AlertDialog(
          title: Text((controller.editing == null ? 'category_add' : 'category_edit').tr),
          content: SingleChildScrollView(
            child: Form(
              autovalidateMode:
                  controller.showEditorErrors ? AutovalidateMode.always : AutovalidateMode.onUserInteraction,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    key: const ValueKey('category_name_en'),
                    controller: controller.nameEnController,
                    textDirection: TextDirection.ltr,
                    decoration: InputDecoration(labelText: 'category_name_en'.tr),
                    validator: (value) => controller.validateName(value)?.tr,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    key: const ValueKey('category_name_ar'),
                    controller: controller.nameArController,
                    textDirection: TextDirection.rtl,
                    decoration: InputDecoration(labelText: 'category_name_ar'.tr),
                    validator: (value) => controller.validateName(value)?.tr,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text('category_icon'.tr, style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final entry in CategoryIcons.byKey.entries)
                        IconButton.filledTonal(
                          isSelected: controller.editorIconKey == entry.key,
                          onPressed: () => controller.setEditorIcon(entry.key),
                          icon: Icon(entry.value),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text('category_color'.tr, style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final color in CategoriesController.palette)
                        InkResponse(
                          onTap: () => controller.setEditorColor(color),
                          child: CircleAvatar(
                            radius: 16,
                            backgroundColor: Color(color),
                            child: controller.editorColor == color
                                ? Icon(Icons.check, size: 18, color: scheme.surface)
                                : null,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: Text('action_cancel'.tr)),
            FilledButton(
              key: const ValueKey('category_save'),
              onPressed: () async {
                final navigator = Navigator.of(context);
                if (await controller.saveEditor()) navigator.pop();
              },
              child: Text('action_save'.tr),
            ),
          ],
        );
      },
    );
  }
}
