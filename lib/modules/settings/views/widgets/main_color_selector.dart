import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_theme.dart';
import '../../settings_controller.dart';
import 'main_color_picker_dialog.dart';
import 'main_color_swatch.dart';

class MainColorSelector extends StatelessWidget {
  const MainColorSelector({super.key});

  Future<void> _pickCustom(BuildContext context, SettingsController controller) async {
    final picked = await showDialog<Color>(
      context: context,
      builder: (_) => MainColorPickerDialog(initial: controller.mainColor),
    );
    if (picked != null) await controller.changeMainColor(picked);
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SettingsController>(
      id: SettingsController.mainColorId,
      builder: (controller) {
        final current = controller.mainColor.toARGB32();
        final isCustom = controller.isCustomMainColor;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'settings_main_color'.tr,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final option in AppTheme.presets)
                  MainColorSwatch(
                    key: ValueKey('main_color_${option.nameKey}'),
                    label: option.nameKey.tr,
                    color: option.color,
                    selected: option.color.toARGB32() == current,
                    onTap: () => controller.changeMainColor(option.color),
                  ),
                MainColorSwatch(
                  key: const ValueKey('main_color_custom'),
                  label: 'main_color_custom'.tr,
                  color: isCustom ? controller.mainColor : null,
                  selected: isCustom,
                  icon: Icons.colorize,
                  onTap: () => _pickCustom(context, controller),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
