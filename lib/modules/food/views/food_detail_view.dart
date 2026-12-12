import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/utils/app_formatters.dart';
import '../../../app/core/utils/nutrition_format.dart';
import '../../../app/core/widgets/category_avatar.dart';
import '../../../app/core/widgets/food_image.dart';
import '../../../app/core/widgets/section_card.dart';
import '../../../app/core/widgets/state_views.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../data/models/food_entry.dart';
import '../../../data/models/nutrients.dart';
import '../food_detail_controller.dart';

class FoodDetailView extends StatelessWidget {
  const FoodDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FoodDetailController>();
    return Scaffold(
      appBar: AppBar(
        title: Text('food_detail_title'.tr),
        actions: [
          GetBuilder<FoodDetailController>(
            id: FoodDetailController.favoriteId,
            builder: (controller) => IconButton(
              key: const ValueKey('favorite_button'),
              tooltip: controller.isFavorite ? 'favorite_remove'.tr : 'favorite_add'.tr,
              onPressed: controller.entry == null ? null : controller.toggleFavorite,
              icon: Icon(controller.isFavorite ? Icons.star : Icons.star_border),
            ),
          ),
          IconButton(
            tooltip: 'action_edit'.tr,
            onPressed: controller.openEdit,
            icon: const Icon(Icons.edit_outlined),
          ),
          PopupMenuButton<String>(
            tooltip: 'action_more'.tr,
            onSelected: (value) {
              switch (value) {
                case 'duplicate':
                  controller.duplicate();
                case 'again':
                  controller.logAgainNow();
                case 'delete':
                  controller.delete();
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'duplicate', child: Text('action_duplicate'.tr)),
              PopupMenuItem(value: 'again', child: Text('action_log_again'.tr)),
              PopupMenuItem(value: 'delete', child: Text('action_delete'.tr)),
            ],
          ),
        ],
      ),
      body: GetBuilder<FoodDetailController>(
        id: FoodDetailController.bodyId,
        builder: (controller) {
          if (controller.isLoading) return const LoadingView();
          final entry = controller.entry;
          if (entry == null) {
            return ErrorStateView(message: (controller.errorKey ?? 'error_generic').tr, onRetry: controller.load);
          }
          return _DetailBody(entry: entry);
        },
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.entry});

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
              _NutrientTable(nutrients: entry.totals),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        SectionCard(
          title: NutritionFormat.referenceBasis(entry.reference),
          child: _NutrientTable(nutrients: entry.perReference),
        ),
        if (entry.notes != null) ...[
          const SizedBox(height: AppSpacing.lg),
          SectionCard(title: 'food_notes_label'.tr, child: Text(entry.notes!)),
        ],
      ],
    );
  }
}

class _NutrientTable extends StatelessWidget {
  const _NutrientTable({required this.nutrients});

  final Nutrients nutrients;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Column(
      children: [
        for (final key in NutrientKey.values)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                Expanded(child: Text(key.labelKey.tr)),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    NutritionFormat.value(key, nutrients[key]),
                    textAlign: TextAlign.end,
                    style: TextStyle(color: nutrients[key] == null ? colors.incomplete : null),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
