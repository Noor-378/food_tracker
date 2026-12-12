import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/localization/app_language.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../settings_controller.dart';

class LanguageSelector extends StatelessWidget {
  const LanguageSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SettingsController>(
      id: SettingsController.languageId,
      builder: (controller) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'settings_language'.tr,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<AppLanguage>(
                key: const ValueKey('language_selector'),
                segments: [
                  for (final language in AppLanguage.values)
                    ButtonSegment(
                      value: language,
                      label: Text(language.labelKey.tr),
                    ),
                ],
                selected: {controller.language},
                showSelectedIcon: false,
                onSelectionChanged: (selection) =>
                    controller.changeLanguage(selection.first),
              ),
            ),
          ],
        );
      },
    );
  }
}
