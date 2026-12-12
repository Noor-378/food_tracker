import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/widgets/state_views.dart';
import '../plan_item_controller.dart';
import 'widgets/portion_editor.dart';
import 'widgets/template_chooser.dart';

class PlanItemView extends StatelessWidget {
  const PlanItemView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PlanItemController>();
    return Scaffold(
      appBar: AppBar(title: Text((controller.args.isEdit ? 'planner_edit_item' : 'planner_add_item').tr)),
      body: GetBuilder<PlanItemController>(
        id: PlanItemController.bodyId,
        builder: (controller) {
          if (controller.isLoading) return const LoadingView();
          final error = controller.errorKey;
          if (error != null) return ErrorStateView(message: error.tr, onRetry: controller.load);
          return controller.hasDraft ? const PortionEditor() : const TemplateChooser();
        },
      ),
    );
  }
}
