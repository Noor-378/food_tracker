import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/utils/app_formatters.dart';
import '../../../app/core/utils/date_range.dart';
import '../../../app/core/widgets/confirm_dialog.dart';
import '../../../app/core/widgets/state_views.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../data/models/shopping.dart';
import '../shopping_lists_controller.dart';
import 'shopping_dialogs.dart';

enum ShoppingListAction { rename, delete }

class ShoppingListsView extends StatelessWidget {
  const ShoppingListsView({super.key});

  static Future<void> generate(BuildContext context, ShoppingListsController controller, {DayRange? range}) async {
    final request = await showDialog<ShoppingGenerateRequest>(
      context: context,
      builder: (_) => ShoppingGenerateDialog(controller: controller, initialRange: range),
    );
    if (request != null) await controller.generate(request);
  }

  static Future<void> createEmpty(BuildContext context, ShoppingListsController controller) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => ShoppingNameDialog(
        title: 'shopping_new_list'.tr,
        initial: controller.defaultName(),
        validate: controller.validateName,
      ),
    );
    if (name != null) await controller.createList(name);
  }

  static Future<void> showNewOptions(BuildContext context, ShoppingListsController controller) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              key: const ValueKey('shopping_new_from_plan'),
              leading: const Icon(Icons.event_note_outlined),
              title: Text('shopping_from_plan'.tr),
              subtitle: Text('shopping_from_plan_hint'.tr),
              onTap: () {
                Navigator.of(sheetContext).pop();
                generate(context, controller);
              },
            ),
            ListTile(
              key: const ValueKey('shopping_new_empty'),
              leading: const Icon(Icons.playlist_add),
              title: Text('shopping_empty_list'.tr),
              onTap: () {
                Navigator.of(sheetContext).pop();
                createEmpty(context, controller);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ShoppingListsController>();
    return Scaffold(
      appBar: AppBar(title: Text('shopping_title'.tr)),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('shopping_new'),
        heroTag: 'shopping_new',
        onPressed: () => showNewOptions(context, controller),
        icon: const Icon(Icons.add),
        label: Text('shopping_new_list'.tr),
      ),
      body: GetBuilder<ShoppingListsController>(
        id: ShoppingListsController.listsId,
        initState: (_) {
          final range = controller.takePendingRange();
          if (range == null) return;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) generate(context, controller, range: range);
          });
        },
        builder: (controller) {
          if (controller.isLoading) return const LoadingView();
          final error = controller.errorKey;
          if (error != null) return ErrorStateView(message: error.tr, onRetry: controller.load);
          final lists = controller.lists;
          if (lists.isEmpty) {
            return EmptyStateView(
              key: const ValueKey('shopping_lists_empty'),
              icon: Icons.shopping_cart_outlined,
              message: 'shopping_lists_empty'.tr,
            );
          }
          return ListView.separated(
            key: const ValueKey('shopping_lists'),
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 96),
            itemCount: lists.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) => _ListCard(list: lists[index], controller: controller),
          );
        },
      ),
    );
  }
}

class _ListCard extends StatelessWidget {
  const _ListCard({required this.list, required this.controller});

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
