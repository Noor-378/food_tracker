import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../reminder_form_controller.dart';

class ReminderSoundCard extends StatelessWidget {
  const ReminderSoundCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ReminderFormController>(
      id: ReminderFormController.soundId,
      builder: (controller) {
        final theme = Theme.of(context);
        final sound = controller.sound;
        final busy = controller.isSoundBusy;
        return SectionCard(
          key: const ValueKey('reminder_sound'),
          title: 'reminder_sound_title'.tr,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(sound == null ? Icons.notifications_active_outlined : Icons.music_note_outlined),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      sound == null
                          ? 'reminder_sound_default'.tr
                          : sound.name.isEmpty
                              ? 'reminder_sound_custom'.tr
                              : sound.name,
                      key: const ValueKey('reminder_sound_name'),
                      style: theme.textTheme.titleSmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('reminder_sound_preview'),
                    tooltip: 'reminder_sound_preview'.tr,
                    onPressed: busy || !controller.soundSupported ? null : controller.previewSound,
                    icon: const Icon(Icons.play_circle_outline),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                controller.soundSupported ? 'reminder_sound_hint'.tr : 'reminder_sound_unsupported'.tr,
                key: const ValueKey('reminder_sound_hint'),
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                alignment: WrapAlignment.end,
                children: [
                  if (sound != null)
                    TextButton(
                      key: const ValueKey('reminder_sound_reset'),
                      onPressed: busy ? null : controller.resetSound,
                      child: Text('reminder_sound_reset'.tr),
                    ),
                  FilledButton.tonalIcon(
                    key: const ValueKey('reminder_sound_choose'),
                    onPressed: busy || !controller.soundSupported ? null : controller.chooseSound,
                    icon: const Icon(Icons.library_music_outlined),
                    label: Text('reminder_sound_choose'.tr),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
