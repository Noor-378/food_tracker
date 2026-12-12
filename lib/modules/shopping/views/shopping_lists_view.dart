import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/utils/date_range.dart';
import '../../../app/core/widgets/state_views.dart';
import '../../../app/theme/app_spacing.dart';
import '../shopping_lists_controller.dart';
import 'shopping_dialogs.dart';
import 'widgets/list_card.dart';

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
            itemBuilder: (context, index) => ListCard(list: lists[index], controller: controller),
          );
        },
      ),
    );
  }
}
