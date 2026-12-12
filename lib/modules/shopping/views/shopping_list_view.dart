import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../app/core/utils/body_format.dart';
import '../../../app/core/widgets/app_feedback.dart';
import '../../../app/core/widgets/confirm_dialog.dart';
import '../../../data/models/shopping.dart';
import '../shopping_list_controller.dart';
import 'shopping_dialogs.dart';
import 'widgets/items_list.dart';
import 'widgets/progress_header.dart';

enum ShoppingListMenu { rename, copy, uncheckAll, clearPurchased }

enum ShoppingItemAction { edit, delete }

class ShoppingListView extends StatelessWidget {
  const ShoppingListView({super.key});

  static Future<void> editItem(BuildContext context, ShoppingListController controller, {ShoppingItem? item}) async {
    final quantity = item?.quantity;
    final input = await showDialog<ShoppingItemInput>(
      context: context,
      builder: (_) => ShoppingItemDialog(
        controller: controller,
        initial: item == null
            ? null
            : ShoppingItemInput(
                id: item.id,
                name: item.name,
                quantity: quantity == null ? '' : BodyFormat.editableNumber(quantity),
                unit: item.unit ?? '',
                category: item.categoryLabel ?? '',
              ),
      ),
    );
    if (input != null) await controller.saveItem(input);
  }

  static Future<void> _onMenu(BuildContext context, ShoppingListController controller, ShoppingListMenu action) async {
    switch (action) {
      case ShoppingListMenu.rename:
        final name = await showDialog<String>(
          context: context,
          builder: (_) => ShoppingNameDialog(
            title: 'shopping_rename'.tr,
            initial: controller.list?.name ?? '',
            validate: controller.validateListName,
          ),
        );
        if (name != null) await controller.rename(name);
      case ShoppingListMenu.copy:
        await Clipboard.setData(ClipboardData(text: controller.shareText()));
        AppFeedback.success('shopping_copied'.tr);
      case ShoppingListMenu.uncheckAll:
        await controller.uncheckAll();
      case ShoppingListMenu.clearPurchased:
        final confirmed = await ConfirmDialog.show(
          title: 'shopping_clear_title'.tr,
          message: 'shopping_clear_message'.tr,
          confirmLabel: 'shopping_clear'.tr,
          destructive: true,
        );
        if (confirmed) await controller.clearPurchased();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ShoppingListController>();
    return Scaffold(
      appBar: AppBar(
        title: GetBuilder<ShoppingListController>(
          id: ShoppingListController.headerId,
          builder: (controller) => Text(controller.list?.name ?? 'shopping_title'.tr, overflow: TextOverflow.ellipsis),
        ),
        actions: [
          PopupMenuButton<ShoppingListMenu>(
            key: const ValueKey('shopping_list_actions'),
            tooltip: 'action_more'.tr,
            onSelected: (action) => _onMenu(context, controller, action),
            itemBuilder: (_) => [
              PopupMenuItem(value: ShoppingListMenu.rename, child: Text('shopping_rename'.tr)),
              PopupMenuItem(value: ShoppingListMenu.copy, child: Text('shopping_copy'.tr)),
              PopupMenuItem(value: ShoppingListMenu.uncheckAll, child: Text('shopping_uncheck_all'.tr)),
              PopupMenuItem(value: ShoppingListMenu.clearPurchased, child: Text('shopping_clear'.tr)),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('shopping_add_item'),
        heroTag: 'shopping_add_item',
        onPressed: () => editItem(context, controller),
        icon: const Icon(Icons.add),
        label: Text('shopping_add_item'.tr),
      ),
      body: const Column(
        children: [
          ProgressHeader(),
          Expanded(child: ItemsList()),
        ],
      ),
    );
  }
}
