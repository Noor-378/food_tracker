import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/utils/nutrition_format.dart';
import '../../../app/core/widgets/food_entry_tile.dart';
import '../../../app/core/widgets/food_image.dart';
import '../../../app/core/widgets/state_views.dart';
import '../../../app/theme/app_spacing.dart';
import '../food_picker_controller.dart';

class FoodPickerView extends StatelessWidget {
  const FoodPickerView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FoodPickerController>();
    return Scaffold(
      appBar: AppBar(title: Text('picker_title'.tr)),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('picker_create_new'),
        onPressed: controller.createNew,
        icon: const Icon(Icons.add),
        label: Text('picker_new_food'.tr),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.sm),
            child: TextField(
              controller: controller.searchController,
              onChanged: controller.onQueryChanged,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'search_hint'.tr,
              ),
            ),
          ),
          GetBuilder<FoodPickerController>(
            id: FoodPickerController.tabId,
            builder: (controller) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: SizedBox(
                width: double.infinity,
                child: SegmentedButton<FoodPickerTab>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(value: FoodPickerTab.favorites, label: Text('picker_tab_favorites'.tr)),
                    ButtonSegment(value: FoodPickerTab.templates, label: Text('picker_tab_templates'.tr)),
                    ButtonSegment(value: FoodPickerTab.recent, label: Text('picker_tab_recent'.tr)),
                  ],
                  selected: {controller.tab},
                  onSelectionChanged: (selection) => controller.selectTab(selection.first),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          const Expanded(child: _PickerList()),
        ],
      ),
    );
  }
}

class _PickerList extends StatelessWidget {
  const _PickerList();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FoodPickerController>(
      id: FoodPickerController.listId,
      builder: (controller) {
        if (controller.isLoading) return const LoadingView();
        final error = controller.errorKey;
        if (error != null) return ErrorStateView(message: error.tr, onRetry: controller.load);
        if (controller.tab == FoodPickerTab.recent) {
          final items = controller.recentEntries;
          if (items.isEmpty) {
            return EmptyStateView(icon: Icons.history, message: 'picker_recent_empty'.tr);
          }
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final entry = items[index];
              return FoodEntryTile(
                key: ValueKey('recent_${entry.id}'),
                entry: entry,
                showDate: true,
                onTap: () => controller.choosePrevious(entry),
              );
            },
          );
        }
        final items = controller.templates;
        if (items.isEmpty) {
          return EmptyStateView(
            icon: controller.tab == FoodPickerTab.favorites ? Icons.star_border : Icons.bookmarks_outlined,
            message: (controller.tab == FoodPickerTab.favorites ? 'picker_favorites_empty' : 'templates_empty').tr,
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 88),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final template = items[index];
            return ListTile(
              key: ValueKey('template_${template.id}'),
              leading: FoodImage(relativePath: template.imagePath),
              title: Text(template.title, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(NutritionFormat.referenceBasis(template.reference)),
              trailing: template.isFavorite ? const Icon(Icons.star, size: 20) : null,
              onTap: () => controller.chooseTemplate(template),
            );
          },
        );
      },
    );
  }
}
