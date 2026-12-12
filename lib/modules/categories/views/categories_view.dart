import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/widgets/category_avatar.dart';
import '../../../app/core/widgets/state_views.dart';
import '../../../data/models/food_category.dart';
import '../categories_controller.dart';
import 'widgets/category_editor_dialog.dart';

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
    return showDialog<void>(context: context, builder: (_) => const CategoryEditorDialog());
  }
}
