import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/widgets/state_views.dart';
import '../../shopping_list_controller.dart';
import 'item_tile.dart';
import 'section_header.dart';

class ItemsList extends StatelessWidget {
  const ItemsList({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ShoppingListController>(
      id: ShoppingListController.itemsId,
      builder: (controller) {
        if (controller.isLoading) return const LoadingView();
        final error = controller.errorKey;
        if (error != null) return ErrorStateView(message: error.tr, onRetry: controller.load);
        if (controller.notFound) {
          return EmptyStateView(key: const ValueKey('shopping_not_found'), message: 'shopping_not_found'.tr);
        }
        final rows = controller.rows;
        if (rows.isEmpty) {
          return EmptyStateView(
            key: const ValueKey('shopping_items_empty'),
            icon: Icons.shopping_basket_outlined,
            message: 'shopping_items_empty'.tr,
          );
        }
        return ListView.builder(
          key: const ValueKey('shopping_items'),
          padding: const EdgeInsets.only(bottom: 96),
          itemCount: rows.length,
          itemBuilder: (context, index) {
            final row = rows[index];
            final item = row.item;
            if (item == null) return SectionHeader(row: row);
            return ItemTile(item: item, controller: controller);
          },
        );
      },
    );
  }
}
