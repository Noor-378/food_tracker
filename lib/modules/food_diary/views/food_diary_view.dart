import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_spacing.dart';
import '../food_diary_controller.dart';
import 'widgets/diary_body.dart';
import 'widgets/filter_bar.dart';
import 'widgets/food_diary_date_bar.dart';

class FoodDiaryView extends StatelessWidget {
  const FoodDiaryView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FoodDiaryController>();
    return Scaffold(
      appBar: AppBar(title: Text('nav_diary'.tr)),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('diary_add_food'),
        heroTag: 'diary_add_food',
        onPressed: () => _showAddOptions(context, controller),
        icon: const Icon(Icons.add),
        label: Text('diary_add_food'.tr),
      ),
      body: Column(
        children: [
          const FoodDiaryDateBar(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: TextField(
              key: const ValueKey('diary_search_field'),
              controller: controller.searchController,
              onChanged: controller.onQueryChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'diary_search_hint'.tr,
                suffixIcon: IconButton(
                  tooltip: 'action_clear'.tr,
                  icon: const Icon(Icons.close),
                  onPressed: controller.clearSearch,
                ),
              ),
            ),
          ),
          const FilterBar(),
          const Expanded(child: DiaryBody()),
        ],
      ),
    );
  }

  static Future<void> _showAddOptions(BuildContext context, FoodDiaryController controller) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              key: const ValueKey('add_option_new'),
              leading: const Icon(Icons.edit_note),
              title: Text('diary_add_new'.tr),
              onTap: () {
                Navigator.of(sheetContext).pop();
                controller.openAddFood();
              },
            ),
            ListTile(
              key: const ValueKey('add_option_saved'),
              leading: const Icon(Icons.bookmarks_outlined),
              title: Text('diary_add_saved'.tr),
              subtitle: Text('diary_add_saved_hint'.tr),
              onTap: () {
                Navigator.of(sheetContext).pop();
                controller.openPicker();
              },
            ),
          ],
        ),
      ),
    );
  }
}
