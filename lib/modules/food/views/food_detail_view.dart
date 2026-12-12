import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/widgets/state_views.dart';
import '../food_detail_controller.dart';
import 'widgets/detail_body.dart';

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
          return DetailBody(entry: entry);
        },
      ),
    );
  }
}
