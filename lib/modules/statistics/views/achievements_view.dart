import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/utils/app_formatters.dart';
import '../../../app/core/widgets/section_card.dart';
import '../../../app/core/widgets/state_views.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../data/models/achievements.dart';
import '../achievements_controller.dart';
import 'widgets/achievement_parts.dart';

class AchievementsView extends StatelessWidget {
  const AchievementsView({super.key});

  static const int badgeColumns = 3;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('achievements_title'.tr)),
      body: GetBuilder<AchievementsController>(
        id: AchievementsController.bodyId,
        builder: (controller) {
          if (controller.isLoading) return const LoadingView();
          final error = controller.errorKey;
          if (error != null) return ErrorStateView(message: error.tr, onRetry: controller.load);
          final snapshot = controller.snapshot;
          if (snapshot == null) return const LoadingView();
          final theme = Theme.of(context);
          return RefreshIndicator(
            onRefresh: () => controller.load(showLoading: false),
            child: ListView(
              key: const ValueKey('achievements_list'),
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xl),
              children: [
                _Header(snapshot: snapshot),
                const SizedBox(height: AppSpacing.lg),
                Text('achievements_streaks'.tr, style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                for (final streak in snapshot.streaks) ...[
                  _TrackerStreakCard(streak: streak),
                  const SizedBox(height: AppSpacing.md),
                ],
                const SizedBox(height: AppSpacing.sm),
                Text('badges_title'.tr, style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                for (final category in snapshot.categories) ...[
                  SectionCard(
                    key: ValueKey('badge_category_${category.name}'),
                    title: category.labelKey.tr,
                    child: _BadgeGrid(
                      badges: snapshot.inCategory(category),
                      isNew: controller.isNew,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.snapshot});

  final AchievementsSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final food = snapshot.streakOf(TrackerKind.food);
    final total = snapshot.badges.length;
    return SectionCard(
      key: const ValueKey('achievements_header'),
      child: Row(
        children: [
          Expanded(
            child: Column(
              children: [
                const Icon(Icons.local_fire_department, color: AchievementStyle.flame, size: 32),
                Text(
                  AchievementStyle.days(food.current),
                  key: const ValueKey('achievements_food_streak'),
                  style: theme.textTheme.titleLarge,
                ),
                Text('stats_current_streak'.tr, style: theme.textTheme.bodySmall, textAlign: TextAlign.center),
              ],
            ),
          ),
          Expanded(
            child: Column(
              children: [
                const Icon(Icons.emoji_events, color: AchievementStyle.gold, size: 32),
                Text(
                  '${AppFormatters.number(snapshot.earnedCount)}/${AppFormatters.number(total)}',
                  key: const ValueKey('achievements_earned'),
                  style: theme.textTheme.titleLarge,
                ),
                Text('achievements_badges_earned'.tr, style: theme.textTheme.bodySmall, textAlign: TextAlign.center),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrackerStreakCard extends StatelessWidget {
  const _TrackerStreakCard({required this.streak});

  final TrackerStreak streak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final summary = streak.summary;
    final color = AchievementStyle.trackerColor(context, streak.kind);
    final name = streak.kind.name;
    return SectionCard(
      key: ValueKey('tracker_streak_$name'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: color.withValues(alpha: 0.15),
                child: Icon(AchievementStyle.trackerIcon(streak.kind), color: color, size: 20),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(streak.kind.labelKey.tr, style: theme.textTheme.titleSmall),
                    Text(
                      'streak_rule_$name'.tr,
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    AchievementStyle.days(summary.current),
                    key: ValueKey('tracker_streak_${name}_current'),
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: color),
                  ),
                  Text(
                    'streak_best'.trParams({'count': AppFormatters.number(summary.longest)}),
                    key: ValueKey('tracker_streak_${name}_longest'),
                    style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          StreakDots(streak: summary, color: color, keyPrefix: 'tracker_dot_$name'),
          const SizedBox(height: AppSpacing.sm),
          StreakFreezeNote(streak: summary, keyName: 'tracker_freeze_$name'),
        ],
      ),
    );
  }
}

class _BadgeGrid extends StatelessWidget {
  const _BadgeGrid({required this.badges, required this.isNew});

  final List<BadgeProgress> badges;
  final bool Function(BadgeProgress badge) isNew;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var index = 0; index < badges.length; index += AchievementsView.badgeColumns) {
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var column = 0; column < AchievementsView.badgeColumns; column++)
              Expanded(
                child: index + column < badges.length
                    ? BadgeTile(badge: badges[index + column], isNew: isNew(badges[index + column]))
                    : const SizedBox.shrink(),
              ),
          ],
        ),
      );
    }
    return Column(children: rows);
  }
}