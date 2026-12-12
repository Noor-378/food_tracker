import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/food_category.dart';
import '../../../data/models/food_entry.dart';
import '../../theme/app_colors.dart';
import '../utils/app_formatters.dart';
import '../utils/nutrition_format.dart';
import 'food_image.dart';

enum FoodEntryAction { edit, duplicate, delete }

class FoodEntryTile extends StatelessWidget {
  const FoodEntryTile({
    super.key,
    required this.entry,
    this.category,
    this.showDate = false,
    this.onTap,
    this.onAction,
  });

  final FoodEntry entry;
  final FoodCategory? category;
  final bool showDate;
  final VoidCallback? onTap;
  final ValueChanged<FoodEntryAction>? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final languageCode = Get.locale?.languageCode ?? 'en';
    final time = showDate ? AppFormatters.dateTime(entry.consumedAt) : AppFormatters.time(entry.consumedAt);
    final subtitleParts = [
      time,
      if (category != null) category!.localizedName(languageCode),
    ];
    final calories = entry.totals.calories;
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsetsDirectional.only(start: 16, end: 4),
      leading: FoodImage(relativePath: entry.imagePath),
      title: Text(entry.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(subtitleParts.join(' · '), maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 88),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                NutritionFormat.calories(calories),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: calories == null ? colors.incomplete : colors.calories,
                ),
              ),
            ),
          ),
          if (onAction != null)
            PopupMenuButton<FoodEntryAction>(
              tooltip: 'action_more'.tr,
              onSelected: onAction,
              itemBuilder: (_) => [
                PopupMenuItem(value: FoodEntryAction.edit, child: Text('action_edit'.tr)),
                PopupMenuItem(value: FoodEntryAction.duplicate, child: Text('action_duplicate'.tr)),
                PopupMenuItem(value: FoodEntryAction.delete, child: Text('action_delete'.tr)),
              ],
            ),
        ],
      ),
    );
  }
}
