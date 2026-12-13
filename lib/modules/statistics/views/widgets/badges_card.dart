import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../achievements_summary_controller.dart';
import 'achievement_parts.dart';

class BadgesCard extends StatelessWidget {
  const BadgesCard({super.key});

  static const int shownBadges = 3;

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<AchievementsSummaryController>()) return const SizedBox.shrink();
    return GetBuilder<AchievementsSummaryController>(
      id: AchievementsSummaryController.cardId,
      builder: (controller) {
        final snapshot = controller.snapshot;
        if (controller.isLoading || controller.errorKey != null || snapshot == null) return const SizedBox.shrink();
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final latest = snapshot.earned.take(shownBadges).toList();
        final next = snapshot.next;
        return Padding(
          padding: const EdgeInsets.only(top: AppSpacing.lg),
          child: SectionCard(
            key: const ValueKey('badges_card'),
            title: 'badges_title'.tr,
            trailing: TextButton(
              key: const ValueKey('badges_open'),
              onPressed: controller.openAchievements,
              child: Text('badges_view_all'.tr),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.emoji_events, color: AchievementStyle.gold),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'badges_earned_of'.trParams({
                          'count': AppFormatters.number(snapshot.earnedCount),
                          'total': AppFormatters.number(snapshot.badges.length),
                        }),
                        key: const ValueKey('badges_earned_count'),
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    if (snapshot.newCount > 0)
                      Container(
                        key: const ValueKey('badges_new_count'),
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
                        decoration: BoxDecoration(color: scheme.error, borderRadius: BorderRadius.circular(10)),
                        child: Text(
                          'badges_new_count'.trParams({'count': AppFormatters.number(snapshot.newCount)}),
                          style: theme.textTheme.labelSmall?.copyWith(color: scheme.onError),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                if (latest.isEmpty)
                  Text(
                    'badges_none_yet'.tr,
                    key: const ValueKey('badges_none'),
                    style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  )
                else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var index = 0; index < shownBadges; index++)
                        Expanded(
                          child: index < latest.length
                              ? BadgeTile(badge: latest[index], isNew: latest[index].isNew)
                              : const SizedBox.shrink(),
                        ),
                    ],
                  ),
                if (next != null) ...[
                  const Divider(height: AppSpacing.xl),
                  Text('badges_next'.tr, style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant)),
                  const SizedBox(height: AppSpacing.sm),
                  InkWell(
                    key: const ValueKey('badges_next'),
                    borderRadius: BorderRadius.circular(AppSpacing.radius),
                    onTap: () => showBadgeSheet(context, next),
                    child: Row(
                      children: [
                        BadgeMedal(badge: next, size: 44),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(AchievementStyle.badgeName(next.definition), style: theme.textTheme.titleSmall),
                              const SizedBox(height: AppSpacing.xs),
                              LinearProgressIndicator(
                                value: next.fraction,
                                minHeight: 6,
                                borderRadius: BorderRadius.circular(3),
                                color: AchievementStyle.badgeColor(context, next.definition.category),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                'badge_progress'.trParams({
                                  'value': AppFormatters.number(next.value),
                                  'target': AppFormatters.number(next.definition.threshold),
                                }),
                                key: const ValueKey('badges_next_progress'),
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}