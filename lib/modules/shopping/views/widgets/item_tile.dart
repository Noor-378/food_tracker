import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../data/models/shopping.dart';
import '../../shopping_list_controller.dart';
import '../shopping_list_view.dart';

class ItemTile extends StatelessWidget {
  const ItemTile({super.key, required this.item, required this.controller});

  final ShoppingItem item;
  final ShoppingListController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final amount = ShoppingListController.amountText(item);
    final style = item.purchased
        ? theme.textTheme.bodyLarge?.copyWith(
            decoration: TextDecoration.lineThrough,
            color: theme.colorScheme.onSurfaceVariant,
          )
        : theme.textTheme.bodyLarge;
    return ListTile(
      key: ValueKey('shopping_item_${item.id}'),
      leading: Checkbox(
        key: ValueKey('shopping_check_${item.id}'),
        value: item.purchased,
        onChanged: (_) => controller.togglePurchased(item),
      ),
      title: Text(item.name, style: style),
      subtitle: amount.isEmpty ? null : Text(amount, key: ValueKey('shopping_amount_${item.id}')),
      onTap: () => controller.togglePurchased(item),
      onLongPress: () => ShoppingListView.editItem(context, controller, item: item),
      trailing: PopupMenuButton<ShoppingItemAction>(
        key: ValueKey('shopping_item_menu_${item.id}'),
        tooltip: 'action_more'.tr,
        onSelected: (action) {
          switch (action) {
            case ShoppingItemAction.edit:
              ShoppingListView.editItem(context, controller, item: item);
            case ShoppingItemAction.delete:
              controller.deleteItem(item);
          }
        },
        itemBuilder: (_) => [
          PopupMenuItem(value: ShoppingItemAction.edit, child: Text('action_edit'.tr)),
          PopupMenuItem(value: ShoppingItemAction.delete, child: Text('action_delete'.tr)),
        ],
      ),
    );
  }
}
