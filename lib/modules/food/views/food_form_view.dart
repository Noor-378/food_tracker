import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/widgets/state_views.dart';
import '../food_form_controller.dart';
import 'widgets/food_form_bottom_bar.dart';
import 'widgets/step_content.dart';
import 'widgets/step_indicator.dart';

class FoodFormView extends StatelessWidget {
  const FoodFormView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FoodFormController>();
    final titleKey = controller.isEntry
        ? (controller.isEdit ? 'food_form_edit_title' : 'food_form_add_title')
        : (controller.isEdit ? 'template_form_edit_title' : 'template_form_add_title');
    return Scaffold(
      appBar: AppBar(title: Text(titleKey.tr)),
      body: GetBuilder<FoodFormController>(
        id: FoodFormController.bodyId,
        builder: (controller) {
          if (controller.isLoading) return const LoadingView();
          final loadError = controller.loadErrorKey;
          if (loadError != null) {
            return ErrorStateView(message: loadError.tr, onRetry: controller.load);
          }
          return const Column(
            children: [
              StepIndicator(),
              Divider(height: 1),
              Expanded(child: StepContent()),
              FoodFormBottomBar(),
            ],
          );
        },
      ),
    );
  }
}
