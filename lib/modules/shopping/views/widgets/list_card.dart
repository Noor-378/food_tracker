import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/widgets/confirm_dialog.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../data/models/shopping.dart';
import '../../shopping_lists_controller.dart';
import '../shopping_dialogs.dart';
import '../shopping_lists_view.dart';

class ListCard extends StatelessWidget {
  const ListCard({super.key, required this.list, required this.controller});

  final ShoppingList list;
  final ShoppingListsController controller;

  Future<void> _rename(BuildContext context) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => ShoppingNameDialog(title: 'shopping_rename'.tr, initial: list.name, validate: controller.validateName),
    );
    if (name != null) await controller.renameList(list, name);
  }

  Future<void> _delete() async {
    if (await ConfirmDialog.confirmDelete(message: 'shopping_delete_message'.tr)) await controller.deleteList(list);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final start = list.startDayKey;
    final end = list.endDayKey;
    final progress = list.itemCount == 0 ? 0.0 : list.purchasedCount / list.itemCount;
    return Card(
      key: ValueKey('shopping_list_${list.id}'),
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => controller.openList(list.id!),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.lg, AppSpacing.sm, AppSpacing.xs, AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    list.isComplete ? Icons.check_circle_outline : Icons.shopping_cart_outlined,
                    color: list.isComplete ? theme.colorScheme.primary : null,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(list.name, style: theme.textTheme.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                        Text(
                          'shopping_progress'.trParams({
                            'done': AppFormatters.number(list.purchasedCount),
                            'total': AppFormatters.number(list.itemCount),
                          }),
                          key: ValueKey('shopping_list_progress_${list.id}'),
                          style: theme.textTheme.bodySmall,
                        ),
                        if (start != null && end != null)
                          Text(
                            '${AppFormatters.dayKey(start)} – ${AppFormatters.dayKey(end)}',
                            style: theme.textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ),
                  PopupMenuButton<ShoppingListAction>(
                    key: ValueKey('shopping_list_menu_${list.id}'),
                    tooltip: 'action_more'.tr,
                    onSelected: (action) {
                      switch (action) {
                        case ShoppingListAction.rename:
                          _rename(context);
                        case ShoppingListAction.delete:
                          _delete();
                      }
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(value: ShoppingListAction.rename, child: Text('shopping_rename'.tr)),
                      PopupMenuItem(value: ShoppingListAction.delete, child: Text('action_delete'.tr)),
                    ],
                  ),
                ],
              ),
              if (list.itemCount > 0) ...[
                const SizedBox(height: AppSpacing.sm),
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: AppSpacing.md),
                  child: LinearProgressIndicator(value: progress, minHeight: 6, borderRadius: BorderRadius.circular(3)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
