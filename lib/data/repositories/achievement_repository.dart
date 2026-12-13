import '../../app/core/utils/date_range.dart';
import '../../app/core/utils/day_key.dart';
import '../models/achievements.dart';
import '../models/statistics.dart';
import 'app_settings_repository.dart';
import 'goal_repository.dart';
import 'health_repositories.dart';
import 'statistics_repository.dart';
import 'steps_repository.dart';
import 'water_repository.dart';
import 'weight_repository.dart';

class AchievementRepository {
  AchievementRepository({
    required this._statistics,
    required this._goals,
    required this._water,
    required this._steps,
    required this._weight,
    required this._fasting,
    required this._journal,
    required this._settings,
  });

  static const String seenKey = 'badges_seen';
  static const int firstDayKey = 20000101;

  final StatisticsRepository _statistics;
  final GoalRepository _goals;
  final WaterRepository _water;
  final StepsRepository _steps;
  final WeightRepository _weight;
  final FastingRepository _fasting;
  final JournalRepository _journal;
  final AppSettingsRepository _settings;

  Future<Set<String>> seenIds() async {
    final stored = await _settings.getValue(seenKey);
    if (stored == null || stored.isEmpty) return {};
    return stored.split(',').where((id) => id.isNotEmpty).toSet();
  }

  Future<void> markSeen(Iterable<String> ids) async {
    final seen = await seenIds();
    final merged = {...seen, ...ids};
    if (merged.length == seen.length) return;
    await _settings.setValue(seenKey, (merged.toList()..sort()).join(','));
  }

  Future<AchievementsSnapshot> load({required int todayKey}) async {
    final start = todayKey < firstDayKey ? todayKey : firstDayKey;
    final (days, goals, waterDays, waterGoal, stepDays, stepSettings) = await (
      _statistics.dailyNutrition(start, todayKey),
      _goals.history(),
      _water.dailyTotals(start, todayKey),
      _settings.waterGoalMl(),
      _steps.dailyTotals(start, todayKey),
      _steps.settings(),
    ).wait;
    final (weights, fasts, journal, seen) = await (
      _weight.dailyLatest(start, todayKey),
      _fasting.completedBetween(DayKey.startOfDayLocal(start), DayKey.endOfDayLocalExclusive(todayKey)),
      _journal.range(start, todayKey),
      seenIds(),
    ).wait;

    final tracked = [for (final day in days) if (day.isTracked) day.dayKey]..sort();
    final statuses = PeriodStats.calculate(range: DayRange(start, todayKey), days: days, goals: goals).statuses;
    final onTarget = [
      for (final entry in statuses.entries)
        if (entry.value == DayGoalStatus.achieved) entry.key,
    ]..sort();
    final waterMet = [for (final day in waterDays) if (day.value >= waterGoal) day.dayKey]..sort();
    final stepsMet = [for (final day in stepDays) if (day.value >= stepSettings.goal) day.dayKey]..sort();
    final fastDays = [
      for (final session in fasts)
        if (session.end != null) DayKey.fromDate(session.end!),
    ]..sort();
    final weightDays = [for (final point in weights) point.dayKey]..sort();
    final journalDays = [for (final entry in journal) entry.dayKey]..sort();
    final entryDays = [
      for (final day in days)
        for (var index = 0; index < day.entryCount; index++) day.dayKey,
    ]..sort();

    StreakSummary streak(List<int> dayKeys) => StreakCalculator.compute(dayKeys, today: todayKey);
    final food = streak(tracked);
    final showSteps = stepSettings.enabled;

    final streaks = [
      TrackerStreak(kind: TrackerKind.food, summary: food),
      TrackerStreak(kind: TrackerKind.calories, summary: streak(onTarget)),
      TrackerStreak(kind: TrackerKind.water, summary: streak(waterMet)),
      if (showSteps) TrackerStreak(kind: TrackerKind.steps, summary: streak(stepsMet)),
      TrackerStreak(kind: TrackerKind.fasting, summary: streak(fastDays)),
      TrackerStreak(kind: TrackerKind.weight, summary: streak(weightDays)),
      TrackerStreak(kind: TrackerKind.journal, summary: streak(journalDays)),
    ];

    final events = <BadgeCategory, List<int>>{
      BadgeCategory.entries: entryDays,
      BadgeCategory.calorieGoal: onTarget,
      BadgeCategory.water: waterMet,
      BadgeCategory.steps: stepsMet,
      BadgeCategory.fasting: fastDays,
      BadgeCategory.weight: weightDays,
      BadgeCategory.journal: journalDays,
    };
    final badges = [
      for (final definition in BadgeDefinition.all)
        if (definition.category != BadgeCategory.steps || showSteps)
          definition.category == BadgeCategory.foodStreak
              ? BadgeProgress.fromStreak(definition, food, seen)
              : BadgeProgress.fromEvents(definition, events[definition.category]!, seen),
    ];
    return AchievementsSnapshot(todayKey: todayKey, streaks: streaks, badges: badges);
  }
}
