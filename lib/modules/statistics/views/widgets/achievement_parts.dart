import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/utils/day_key.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../data/models/achievements.dart';
import '../../../../data/models/statistics.dart';

abstract final class AchievementStyle {
  static const Color flame = Color(0xFFF4511E);
  static const Color ice = Color(0xFF29B6F6);
  static const Color gold = Color(0xFFFFB300);

  static IconData trackerIcon(TrackerKind kind) => switch (kind) {
        TrackerKind.food => Icons.restaurant_outlined,
        TrackerKind.calories => Icons.track_changes_outlined,
        TrackerKind.water => Icons.water_drop_outlined,
        TrackerKind.steps => Icons.directions_walk,
        TrackerKind.fasting => Icons.timer_outlined,
        TrackerKind.weight => Icons.monitor_weight_outlined,
        TrackerKind.journal => Icons.menu_book_outlined,
      };

  static Color trackerColor(BuildContext context, TrackerKind kind) {
    final colors = AppColors.of(context);
    return switch (kind) {
      TrackerKind.food => flame,
      TrackerKind.calories => colors.calories,
      TrackerKind.water => colors.water,
      TrackerKind.steps => colors.steps,
      TrackerKind.fasting => const Color(0xFF5C6BC0),
      TrackerKind.weight => const Color(0xFF26A69A),
      TrackerKind.journal => const Color(0xFFAB47BC),
    };
  }

  static TrackerKind trackerOf(BadgeCategory category) => switch (category) {
        BadgeCategory.foodStreak || BadgeCategory.entries => TrackerKind.food,
        BadgeCategory.calorieGoal => TrackerKind.calories,
        BadgeCategory.water => TrackerKind.water,
        BadgeCategory.steps => TrackerKind.steps,
        BadgeCategory.fasting => TrackerKind.fasting,
        BadgeCategory.weight => TrackerKind.weight,
        BadgeCategory.journal => TrackerKind.journal,
      };

  static IconData badgeIcon(BadgeCategory category) => switch (category) {
        BadgeCategory.foodStreak => Icons.local_fire_department,
        BadgeCategory.entries => Icons.restaurant,
        BadgeCategory.calorieGoal => Icons.track_changes,
        BadgeCategory.water => Icons.water_drop,
        BadgeCategory.steps => Icons.directions_walk,
        BadgeCategory.fasting => Icons.timer,
        BadgeCategory.weight => Icons.monitor_weight,
        BadgeCategory.journal => Icons.menu_book,
      };

  static Color badgeColor(BuildContext context, BadgeCategory category) =>
      trackerColor(context, trackerOf(category));

  static String days(int count) => 'stats_days_count'.trParams({'count': AppFormatters.number(count)});

  static String date(int dayKey) => DateFormat.yMMMd(AppFormatters.locale).format(DayKey.toDate(dayKey));

  static String badgeName(BadgeDefinition definition) =>
      'badge_name_${definition.category.name}'.trParams({'count': AppFormatters.number(definition.threshold)});

  static String badgeDescription(BadgeDefinition definition) =>
      definition.category.descriptionKey.trParams({'count': AppFormatters.number(definition.threshold)});
}

class StreakDots extends StatelessWidget {
  const StreakDots({super.key, required this.streak, this.color = AchievementStyle.flame, this.keyPrefix = 'streak_dot'});

  final StreakSummary streak;
  final Color color;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    final days = streak.lastDays(7);
    if (days.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      children: [
        for (final day in days)
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _dot(context, day, streak.stateOf(day), scheme),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  AppFormatters.weekdayShort(DayKey.toDate(day)),
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: day == streak.today ? scheme.primary : scheme.onSurfaceVariant,
                    fontWeight: day == streak.today ? FontWeight.w700 : null,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _dot(BuildContext context, int day, StreakDayState state, ColorScheme scheme) {
    final (Color fill, Color border, IconData? icon, Color iconColor) = switch (state) {
      StreakDayState.done => (color, color, Icons.check, Colors.white),
      StreakDayState.frozen => (AchievementStyle.ice.withValues(alpha: 0.18), AchievementStyle.ice, Icons.ac_unit, AchievementStyle.ice),
      StreakDayState.pending => (Colors.transparent, color, null, color),
      StreakDayState.missed => (scheme.surfaceContainerHighest, scheme.surfaceContainerHighest, null, scheme.onSurfaceVariant),
    };
    return Container(
      key: ValueKey('${keyPrefix}_${day}_${state.name}'),
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border: Border.all(color: border, width: state == StreakDayState.pending ? 2 : 1),
      ),
      child: icon == null ? null : Icon(icon, size: 16, color: iconColor),
    );
  }
}

class StreakFreezeNote extends StatelessWidget {
  const StreakFreezeNote({super.key, required this.streak, this.keyName = 'streak_freeze'});

  final StreakSummary streak;
  final String keyName;

  @override
  Widget build(BuildContext context) {
    if (streak.today == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final used = streak.freezeUsedThisWeek;
    final text = used != null
        ? 'streak_freeze_used'.trParams({'day': AppFormatters.weekdayShort(DayKey.toDate(used))})
        : streak.freezeAvailable
            ? 'streak_freeze_available'.tr
            : 'streak_freeze_none'.tr;
    return Row(
      children: [
        const Icon(Icons.ac_unit, size: 16, color: AchievementStyle.ice),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            text,
            key: ValueKey(keyName),
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

class StreakRiskNote extends StatelessWidget {
  const StreakRiskNote({super.key, required this.streak});

  final StreakSummary streak;

  @override
  Widget build(BuildContext context) {
    if (!streak.atRisk) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Container(
      key: const ValueKey('streak_at_risk'),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AchievementStyle.flame.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSpacing.radius),
      ),
      child: Row(
        children: [
          const Icon(Icons.local_fire_department, size: 18, color: AchievementStyle.flame),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text('streak_at_risk'.tr, style: theme.textTheme.bodySmall)),
        ],
      ),
    );
  }
}

class TrackerStreakChips extends StatelessWidget {
  const TrackerStreakChips({super.key, required this.streaks});

  final List<TrackerStreak> streaks;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final streak in streaks)
          Container(
            key: ValueKey('streak_chip_${streak.kind.name}'),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
            decoration: BoxDecoration(
              color: AchievementStyle.trackerColor(context, streak.kind).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppSpacing.radius),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  AchievementStyle.trackerIcon(streak.kind),
                  size: 16,
                  color: AchievementStyle.trackerColor(context, streak.kind),
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(streak.kind.labelKey.tr, style: theme.textTheme.labelMedium),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  AchievementStyle.days(streak.summary.current),
                  key: ValueKey('streak_chip_${streak.kind.name}_value'),
                  style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class BadgeMedal extends StatelessWidget {
  const BadgeMedal({super.key, required this.badge, this.size = 56});

  final BadgeProgress badge;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tint = AchievementStyle.badgeColor(context, badge.definition.category);
    final earned = badge.isEarned;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: badge.fraction,
              strokeWidth: 3,
              color: earned ? AchievementStyle.gold : tint,
              backgroundColor: scheme.surfaceContainerHighest,
            ),
          ),
          Container(
            width: size - 10,
            height: size - 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: earned ? tint : scheme.surfaceContainerHighest,
            ),
            child: Icon(
              AchievementStyle.badgeIcon(badge.definition.category),
              size: size * 0.42,
              color: earned ? Colors.white : scheme.onSurfaceVariant.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}

class BadgeTile extends StatelessWidget {
  const BadgeTile({super.key, required this.badge, this.isNew = false, this.onTap});

  final BadgeProgress badge;
  final bool isNew;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final subtitle = badge.isEarned
        ? AchievementStyle.date(badge.earnedDayKey!)
        : '${AppFormatters.number(badge.value)}/${AppFormatters.number(badge.definition.threshold)}';
    return InkWell(
      key: ValueKey('badge_${badge.definition.id}'),
      borderRadius: BorderRadius.circular(AppSpacing.radius),
      onTap: onTap ?? () => showBadgeSheet(context, badge),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xs),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                BadgeMedal(badge: badge),
                if (isNew)
                  PositionedDirectional(
                    top: -2,
                    end: -2,
                    child: Container(
                      key: ValueKey('badge_new_${badge.definition.id}'),
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(color: scheme.error, borderRadius: BorderRadius.circular(8)),
                      child: Text('badge_new'.tr, style: theme.textTheme.labelSmall?.copyWith(color: scheme.onError)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              AchievementStyle.badgeName(badge.definition),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: badge.isEarned ? FontWeight.w700 : null,
                color: badge.isEarned ? null : scheme.onSurfaceVariant,
              ),
            ),
            Text(
              subtitle,
              key: ValueKey('badge_${badge.definition.id}_status'),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showBadgeSheet(BuildContext context, BadgeProgress badge) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) {
      final theme = Theme.of(context);
      return SafeArea(
        child: Padding(
          key: const ValueKey('badge_sheet'),
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BadgeMedal(badge: badge, size: 88),
              const SizedBox(height: AppSpacing.md),
              Text(AchievementStyle.badgeName(badge.definition), style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.xs),
              Text(
                AchievementStyle.badgeDescription(badge.definition),
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.md),
              if (badge.isEarned)
                Text(
                  'badge_earned_on'.trParams({'date': AchievementStyle.date(badge.earnedDayKey!)}),
                  key: const ValueKey('badge_sheet_earned'),
                  style: theme.textTheme.bodySmall?.copyWith(color: AchievementStyle.gold, fontWeight: FontWeight.w700),
                )
              else ...[
                LinearProgressIndicator(
                  value: badge.fraction,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                  color: AchievementStyle.badgeColor(context, badge.definition.category),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'badge_progress'.trParams({
                    'value': AppFormatters.number(badge.value),
                    'target': AppFormatters.number(badge.definition.threshold),
                  }),
                  key: const ValueKey('badge_sheet_progress'),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}
