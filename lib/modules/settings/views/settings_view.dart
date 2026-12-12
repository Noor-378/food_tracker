import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/widgets/section_card.dart';
import '../../../app/theme/app_spacing.dart';
import '../../body/units_controller.dart';
import '../settings_controller.dart';
import 'widgets/language_selector.dart';
import 'widgets/main_color_selector.dart';
import 'widgets/theme_selector.dart';
import 'widgets/units_selector.dart';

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
            // padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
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
            // padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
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
                  key: const ValueKey('settings_steps'),
                  leading: const Icon(Icons.directions_walk),
                  title: Text('steps_title'.tr),
                  subtitle: Text('steps_subtitle'.tr),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: controller.openSteps,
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
            // padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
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
            child: const UnitsSelector(),
          ),
          const SizedBox(height: AppSpacing.lg),
          SectionCard(
            title: 'settings_appearance'.tr,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LanguageSelector(),
                SizedBox(height: AppSpacing.lg),
                ThemeSelector(),
                SizedBox(height: AppSpacing.lg),
                MainColorSelector(),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SectionCard(
            title: 'settings_data'.tr,
            // padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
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
