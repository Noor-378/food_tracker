import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/widgets/state_views.dart';
import '../../../app/theme/app_spacing.dart';
import '../templates_controller.dart';
import 'widgets/template_tile.dart';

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
                  itemBuilder: (context, index) => TemplateTile(template: controller.templates[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
