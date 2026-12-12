import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/utils/body_format.dart';
import '../../../data/models/body_tracking.dart';
import '../weight_controller.dart';
import 'body_dialogs.dart';
import 'widgets/weight_body.dart';

enum WeightLogAction { edit, delete }

class WeightView extends StatelessWidget {
  const WeightView({super.key});

  static Future<void> openEntry(BuildContext context, WeightController controller, {WeightLog? log}) async {
    final input = await showDialog<WeightInput>(
      context: context,
      builder: (_) => WeightEntryDialog(
        unitLabel: controller.unit.labelKey.tr,
        validateWeight: controller.validateWeight,
        validateDate: controller.validateDate,
        now: controller.now,
        initial: log == null
            ? null
            : WeightInput(
                id: log.id,
                value: BodyFormat.editableNumber(controller.displayWeight(log.weightKg)),
                at: log.loggedAt,
                notes: log.notes,
              ),
      ),
    );
    if (input != null) await controller.saveLog(input);
  }

  static Future<void> openProfile(BuildContext context, WeightController controller) async {
    final result = await showDialog<ProfileResult>(
      context: context,
      builder: (_) => ProfileDialog(
        height: controller.editableHeight(),
        target: controller.editableTarget(),
        heightUnitLabel: controller.lengthUnit.labelKey.tr,
        weightUnitLabel: controller.unit.labelKey.tr,
        validateHeight: controller.validateHeight,
        validateTarget: controller.validateOptionalWeight,
      ),
    );
    if (result != null) await controller.saveProfile(height: result.height, target: result.target);
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<WeightController>();
    return Scaffold(
      appBar: AppBar(
        title: Text('weight_title'.tr),
        actions: [
          IconButton(
            key: const ValueKey('weight_profile'),
            tooltip: 'profile_title'.tr,
            icon: const Icon(Icons.person_outline),
            onPressed: () => openProfile(context, controller),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('weight_add'),
        heroTag: 'weight_add',
        onPressed: () => openEntry(context, controller),
        icon: const Icon(Icons.add),
        label: Text('weight_add'.tr),
      ),
      body: const WeightBody(),
    );
  }
}
