import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/constants/app_enums.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../body/units_controller.dart';

class UnitsSelector extends StatelessWidget {
  const UnitsSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<UnitsController>(
      id: UnitsController.unitsId,
      builder: (controller) {
        final label = Theme.of(context).textTheme.labelLarge;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('settings_weight_unit'.tr, style: label),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<WeightUnit>(
                key: const ValueKey('weight_unit_selector'),
                showSelectedIcon: false,
                segments: [
                  for (final unit in WeightUnit.values)
                    ButtonSegment(value: unit, label: Text(unit.labelKey.tr)),
                ],
                selected: {controller.weightUnit},
                onSelectionChanged: (selection) =>
                    controller.changeWeightUnit(selection.first),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('settings_length_unit'.tr, style: label),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<LengthUnit>(
                key: const ValueKey('length_unit_selector'),
                showSelectedIcon: false,
                segments: [
                  for (final unit in LengthUnit.values)
                    ButtonSegment(value: unit, label: Text(unit.labelKey.tr)),
                ],
                selected: {controller.lengthUnit},
                onSelectionChanged: (selection) =>
                    controller.changeLengthUnit(selection.first),
              ),
            ),
          ],
        );
      },
    );
  }
}
