import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/utils/nutrition_format.dart';
import '../../../../app/core/widgets/category_avatar.dart';
import '../../../../app/core/widgets/food_image.dart';
import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../data/models/food_entry.dart';
import '../../food_detail_controller.dart';
import 'nutrient_table.dart';

class DetailBody extends StatelessWidget {
  const DetailBody({super.key, required this.entry});

  final FoodEntry entry;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FoodDetailController>();
    final theme = Theme.of(context);
    final category = controller.category;
    final languageCode = Get.locale?.languageCode ?? 'en';
    final quantity = entry.consumedQuantity;
    final unit = entry.consumedUnit;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        if (entry.imagePath != null) ...[
          FoodImage(relativePath: entry.imagePath, width: double.infinity, height: 200, borderRadius: AppSpacing.radius),
          const SizedBox(height: AppSpacing.lg),
        ],
        Text(entry.title, style: theme.textTheme.headlineSmall),
        if (entry.description != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(entry.description!, style: theme.textTheme.bodyMedium),
        ],
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            Chip(avatar: const Icon(Icons.schedule, size: 18), label: Text(AppFormatters.dateTime(entry.consumedAt))),
            Chip(label: Text(NutritionFormat.mealTypeLabel(entry.mealType))),
            if (category != null)
              Chip(
                avatar: CategoryAvatar(category: category, radius: 10),
                label: Text(category.localizedName(languageCode)),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        SectionCard(
          title: 'detail_consumed_title'.tr,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                switch ((quantity, unit ?? entry.reference.unit)) {
                  (null, _) => 'detail_one_reference_portion'.tr,
                  (final amount?, final resolvedUnit?) => NutritionFormat.quantity(amount, resolvedUnit),
                  (final amount?, null) => AppFormatters.number(amount, maxDecimals: 2),
                },
                style: theme.textTheme.titleSmall,
              ),
              if (entry.portionDescription != null) Text(entry.portionDescription!),
              const SizedBox(height: AppSpacing.md),
              NutrientTable(nutrients: entry.totals),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        SectionCard(
          title: NutritionFormat.referenceBasis(entry.reference),
          child: NutrientTable(nutrients: entry.perReference),
        ),
        if (entry.notes != null) ...[
          const SizedBox(height: AppSpacing.lg),
          SectionCard(title: 'food_notes_label'.tr, child: Text(entry.notes!)),
        ],
      ],
    );
  }
}
