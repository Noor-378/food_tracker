import 'statistics.dart';

enum TrackerKind {
  food,
  calories,
  water,
  steps,
  fasting,
  weight,
  journal;

  String get labelKey => 'streak_kind_$name';
}

class TrackerStreak {
  const TrackerStreak({required this.kind, required this.summary});

  final TrackerKind kind;
  final StreakSummary summary;
}

enum BadgeCategory {
  foodStreak([3, 7, 14, 30, 60, 100, 365]),
  entries([1, 50, 250, 1000]),
  calorieGoal([7, 30, 100]),
  water([7, 30, 100]),
  steps([7, 30, 100]),
  fasting([1, 10, 50]),
  weight([1, 10, 50]),
  journal([7, 30]);

  const BadgeCategory(this.thresholds);

  final List<int> thresholds;

  String get labelKey => 'badge_category_$name';

  String get descriptionKey => 'badge_describe_$name';
}

class BadgeDefinition {
  const BadgeDefinition(this.category, this.threshold);

  final BadgeCategory category;
  final int threshold;

  String get id => '${category.name}_$threshold';

  int get level => category.thresholds.indexOf(threshold) + 1;

  static List<BadgeDefinition> get all => [
        for (final category in BadgeCategory.values)
          for (final threshold in category.thresholds) BadgeDefinition(category, threshold),
      ];

  @override
  bool operator ==(Object other) =>
      other is BadgeDefinition && other.category == category && other.threshold == threshold;

  @override
  int get hashCode => Object.hash(category, threshold);
}

class BadgeProgress {
  const BadgeProgress({required this.definition, required this.value, this.earnedDayKey, this.isNew = false});

  final BadgeDefinition definition;
  final int value;
  final int? earnedDayKey;
  final bool isNew;

  bool get isEarned => earnedDayKey != null;

  double get fraction => isEarned ? 1 : (value / definition.threshold).clamp(0, 1).toDouble();

  static BadgeProgress fromEvents(BadgeDefinition definition, List<int> sortedEventDays, Set<String> seen) {
    final earned = sortedEventDays.length >= definition.threshold ? sortedEventDays[definition.threshold - 1] : null;
    return BadgeProgress(
      definition: definition,
      value: sortedEventDays.length,
      earnedDayKey: earned,
      isNew: earned != null && !seen.contains(definition.id),
    );
  }

  static BadgeProgress fromStreak(BadgeDefinition definition, StreakSummary streak, Set<String> seen) {
    final earned = streak.firstDayReaching(definition.threshold);
    return BadgeProgress(
      definition: definition,
      value: streak.longest,
      earnedDayKey: earned,
      isNew: earned != null && !seen.contains(definition.id),
    );
  }
}

class AchievementsSnapshot {
  const AchievementsSnapshot({required this.todayKey, required this.streaks, required this.badges});

  final int todayKey;
  final List<TrackerStreak> streaks;
  final List<BadgeProgress> badges;

  StreakSummary streakOf(TrackerKind kind) {
    for (final streak in streaks) {
      if (streak.kind == kind) return streak.summary;
    }
    return StreakSummary.none;
  }

  List<BadgeProgress> get earned => badges.where((badge) => badge.isEarned).toList()
    ..sort((a, b) {
      final byDay = b.earnedDayKey!.compareTo(a.earnedDayKey!);
      return byDay != 0 ? byDay : b.definition.threshold.compareTo(a.definition.threshold);
    });

  int get earnedCount => badges.where((badge) => badge.isEarned).length;

  int get newCount => badges.where((badge) => badge.isNew).length;

  BadgeProgress? get next {
    BadgeProgress? best;
    for (final category in BadgeCategory.values) {
      final locked = badges.where((badge) => badge.definition.category == category && !badge.isEarned);
      if (locked.isEmpty) continue;
      final candidate = locked.first;
      if (best == null || candidate.fraction > best.fraction) best = candidate;
    }
    return best;
  }

  List<BadgeCategory> get categories => [
        for (final category in BadgeCategory.values)
          if (badges.any((badge) => badge.definition.category == category)) category,
      ];

  List<BadgeProgress> inCategory(BadgeCategory category) =>
      badges.where((badge) => badge.definition.category == category).toList();
}
