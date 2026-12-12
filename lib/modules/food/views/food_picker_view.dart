import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_spacing.dart';
import '../food_picker_controller.dart';
import 'widgets/picker_list.dart';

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
          const Expanded(child: PickerList()),
        ],
      ),
    );
  }
}
