import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/widgets/section_card.dart';
import '../../../app/localization/app_language.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/core/constants/app_enums.dart';
import '../../body/units_controller.dart';
import '../settings_controller.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SettingsController>();
    Get.find<UnitsController>();
    return Scaffold(
      appBar: AppBar(title: Text('nav_settings'.tr)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          SectionCard(
            title: 'settings_food'.tr,
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Column(
              children: [
                ListTile(
                  key: const ValueKey('settings_goals'),
                  leading: const Icon(Icons.flag_outlined),
                  title: Text('goals_title'.tr),
                  subtitle: Text('goals_subtitle'.tr),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: controller.openGoals,
                ),
                ListTile(
                  key: const ValueKey('settings_planner'),
                  leading: const Icon(Icons.calendar_view_week_outlined),
                  title: Text('planner_title'.tr),
                  subtitle: Text('planner_subtitle'.tr),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: controller.openPlanner,
                ),
                ListTile(
                  key: const ValueKey('settings_shopping'),
                  leading: const Icon(Icons.shopping_cart_outlined),
                  title: Text('shopping_title'.tr),
                  subtitle: Text('shopping_subtitle'.tr),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: controller.openShopping,
                ),
                ListTile(
                  key: const ValueKey('settings_categories'),
                  leading: const Icon(Icons.category_outlined),
                  title: Text('categories_title'.tr),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: controller.openCategories,
                ),
                ListTile(
                  key: const ValueKey('settings_templates'),
                  leading: const Icon(Icons.bookmarks_outlined),
                  title: Text('templates_title'.tr),
                  subtitle: Text('templates_subtitle'.tr),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: controller.openTemplates,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SectionCard(
            title: 'settings_body'.tr,
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Column(
              children: [
                ListTile(
                  key: const ValueKey('settings_water'),
                  leading: const Icon(Icons.water_drop_outlined),
                  title: Text('water_title'.tr),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: controller.openWater,
                ),
                ListTile(
                  key: const ValueKey('settings_weight'),
                  leading: const Icon(Icons.monitor_weight_outlined),
                  title: Text('weight_title'.tr),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: controller.openWeight,
                ),
                ListTile(
                  key: const ValueKey('settings_measurements'),
                  leading: const Icon(Icons.straighten),
                  title: Text('measurements_title'.tr),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: controller.openMeasurements,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SectionCard(
            title: 'settings_health'.tr,
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Column(
              children: [
                ListTile(
                  key: const ValueKey('settings_journal'),
                  leading: const Icon(Icons.event_note_outlined),
                  title: Text('journal_title'.tr),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: controller.openJournal,
                ),
                ListTile(
                  key: const ValueKey('settings_fasting'),
                  leading: const Icon(Icons.timer_outlined),
                  title: Text('fasting_title'.tr),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: controller.openFasting,
                ),
                ListTile(
                  key: const ValueKey('settings_reminders'),
                  leading: const Icon(Icons.notifications_outlined),
                  title: Text('reminders_title'.tr),
                  subtitle: Text('reminders_subtitle'.tr),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: controller.openReminders,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SectionCard(
            title: 'settings_units'.tr,
            child: const _UnitsSelector(),
          ),
          const SizedBox(height: AppSpacing.lg),
          SectionCard(
            title: 'settings_appearance'.tr,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _LanguageSelector(),
                SizedBox(height: AppSpacing.lg),
                _ThemeSelector(),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SectionCard(
            title: 'settings_data'.tr,
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: ListTile(
              key: const ValueKey('settings_backup'),
              leading: const Icon(Icons.backup_outlined),
              title: Text('backup_title'.tr),
              subtitle: Text('backup_subtitle'.tr),
              trailing: const Icon(Icons.chevron_right),
              onTap: controller.openBackup,
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageSelector extends StatelessWidget {
  const _LanguageSelector();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SettingsController>(
      id: SettingsController.languageId,
      builder: (controller) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('settings_language'.tr, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<AppLanguage>(
                key: const ValueKey('language_selector'),
                segments: [
                  for (final language in AppLanguage.values)
                    ButtonSegment(value: language, label: Text(language.labelKey.tr)),
                ],
                selected: {controller.language},
                showSelectedIcon: false,
                onSelectionChanged: (selection) => controller.changeLanguage(selection.first),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ThemeSelector extends StatelessWidget {
  const _ThemeSelector();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SettingsController>(
      id: SettingsController.themeId,
      builder: (controller) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('settings_theme'.tr, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<ThemeMode>(
                key: const ValueKey('theme_selector'),
                segments: [
                  ButtonSegment(
                    value: ThemeMode.system,
                    icon: const Icon(Icons.brightness_auto_outlined),
                    label: Text('theme_system'.tr),
                  ),
                  ButtonSegment(
                    value: ThemeMode.light,
                    icon: const Icon(Icons.light_mode_outlined),
                    label: Text('theme_light'.tr),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    icon: const Icon(Icons.dark_mode_outlined),
                    label: Text('theme_dark'.tr),
                  ),
                ],
                selected: {controller.themeMode},
                showSelectedIcon: false,
                onSelectionChanged: (selection) => controller.changeThemeMode(selection.first),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _UnitsSelector extends StatelessWidget {
  const _UnitsSelector();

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
                  for (final unit in WeightUnit.values) ButtonSegment(value: unit, label: Text(unit.labelKey.tr)),
                ],
                selected: {controller.weightUnit},
                onSelectionChanged: (selection) => controller.changeWeightUnit(selection.first),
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
                  for (final unit in LengthUnit.values) ButtonSegment(value: unit, label: Text(unit.labelKey.tr)),
                ],
                selected: {controller.lengthUnit},
                onSelectionChanged: (selection) => controller.changeLengthUnit(selection.first),
              ),
            ),
          ],
        );
      },
    );
  }
}
