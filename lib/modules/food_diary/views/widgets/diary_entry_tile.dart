import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/widgets/food_entry_tile.dart';
import '../../../../data/models/food_entry.dart';
import '../../food_diary_controller.dart';

class DiaryEntryTile extends StatelessWidget {
  const DiaryEntryTile({super.key, required this.entry});

  final FoodEntry entry;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FoodDiaryController>();
    final id = entry.id!;
    return FoodEntryTile(
      key: ValueKey('entry_$id'),
      entry: entry,
      category: controller.categoryFor(entry),
      showDate: controller.isSearchMode,
      onTap: () => controller.openEntry(id),
      onAction: (action) {
        switch (action) {
          case FoodEntryAction.edit:
            controller.editEntry(id);
          case FoodEntryAction.duplicate:
            controller.duplicateEntry(id);
          case FoodEntryAction.delete:
            controller.deleteEntry(id);
        }
      },
    );
  }
}
