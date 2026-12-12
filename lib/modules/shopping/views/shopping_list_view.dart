import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../app/core/utils/app_formatters.dart';
import '../../../app/core/utils/body_format.dart';
import '../../../app/core/widgets/app_feedback.dart';
import '../../../app/core/widgets/confirm_dialog.dart';
import '../../../app/core/widgets/state_views.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../data/models/shopping.dart';
import '../shopping_list_controller.dart';
import 'shopping_dialogs.dart';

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
          _ProgressHeader(),
          Expanded(child: _ItemsList()),
        ],
      ),
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ShoppingListController>(
      id: ShoppingListController.headerId,
      builder: (controller) {
        if (controller.isLoading || controller.items.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'shopping_progress'.trParams({
                  'done': AppFormatters.number(controller.purchasedCount),
                  'total': AppFormatters.number(controller.items.length),
                }),
                key: const ValueKey('shopping_progress'),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              LinearProgressIndicator(
                value: controller.progress,
                minHeight: 6,
                borderRadius: BorderRadius.circular(3),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ItemsList extends StatelessWidget {
  const _ItemsList();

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
            if (item == null) return _SectionHeader(row: row);
            return _ItemTile(item: item, controller: controller);
          },
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.row});

  final ShoppingRow row;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = row.purchasedSection ? 'shopping_purchased'.tr : (row.label ?? 'shopping_other'.tr);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xs),
      child: Text(label, style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)),
    );
  }
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({required this.item, required this.controller});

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
