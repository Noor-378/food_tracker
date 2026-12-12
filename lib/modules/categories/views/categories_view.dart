import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/constants/category_icons.dart';
import '../../../app/core/widgets/category_avatar.dart';
import '../../../app/core/widgets/state_views.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../data/models/food_category.dart';
import '../categories_controller.dart';

class CategoriesView extends StatelessWidget {
  const CategoriesView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CategoriesController>();
    return Scaffold(
      appBar: AppBar(title: Text('categories_title'.tr)),
      floatingActionButton: FloatingActionButton(
        key: const ValueKey('add_category'),
        tooltip: 'category_add'.tr,
        onPressed: () => _openEditor(context, controller),
        child: const Icon(Icons.add),
      ),
      body: GetBuilder<CategoriesController>(
        id: CategoriesController.listId,
        builder: (controller) {
          if (controller.isLoading) return const LoadingView();
          final error = controller.errorKey;
          if (error != null) return ErrorStateView(message: error.tr, onRetry: controller.load);
          if (controller.categories.isEmpty) {
            return EmptyStateView(icon: Icons.category_outlined, message: 'categories_empty'.tr);
          }
          final languageCode = Get.locale?.languageCode ?? 'en';
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: controller.categories.length,
            itemBuilder: (context, index) {
              final category = controller.categories[index];
              return ListTile(
                key: ValueKey('category_${category.id}'),
                leading: CategoryAvatar(category: category),
                title: Text(category.localizedName(languageCode)),
                subtitle: Text(languageCode == 'ar' ? category.nameEn : category.nameAr),
                onTap: () => _openEditor(context, controller, category),
                trailing: IconButton(
                  key: ValueKey('delete_category_${category.id}'),
                  tooltip: 'action_delete'.tr,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => controller.delete(category),
                ),
              );
            },
          );
        },
      ),
    );
  }

  static Future<void> _openEditor(
    BuildContext context,
    CategoriesController controller, [
    FoodCategory? category,
  ]) {
    controller.startEditing(category);
    return showDialog<void>(context: context, builder: (_) => const _CategoryEditorDialog());
  }
}

class _CategoryEditorDialog extends StatelessWidget {
  const _CategoryEditorDialog();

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
