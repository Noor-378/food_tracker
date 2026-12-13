import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/data/models/achievements.dart';
import 'package:food_tracker/data/models/body_tracking.dart';
import 'package:food_tracker/data/models/health.dart';
import 'package:food_tracker/data/models/nutrition_goal.dart';
import 'package:food_tracker/data/models/statistics.dart';
import 'package:food_tracker/data/models/steps.dart';
import 'package:food_tracker/data/repositories/achievement_repository.dart';

import '../helpers/test_environment.dart';

void main() {
  group('Badge models', () {
    const seen = <String>{};

    test('an event badge is earned on the day the threshold is reached', () {
      const definition = BadgeDefinition(BadgeCategory.fasting, 10);
      final progress = BadgeProgress.fromEvents(definition, [for (var day = 1; day <= 12; day++) 20261200 + day], seen);
      expect(progress.isEarned, isTrue);
      expect(progress.earnedDayKey, 20261210);
      expect(progress.value, 12);
      expect(progress.fraction, 1);
      expect(progress.isNew, isTrue);
      expect(definition.id, 'fasting_10');
      expect(definition.level, 2);
    });

    test('a locked badge reports its progress', () {
      final progress = BadgeProgress.fromEvents(const BadgeDefinition(BadgeCategory.water, 30), [20261201, 20261202], seen);
      expect(progress.isEarned, isFalse);
      expect(progress.isNew, isFalse);
      expect(progress.fraction, closeTo(2 / 30, 0.0001));
    });

    test('a seen badge is no longer new', () {
      final progress = BadgeProgress.fromEvents(const BadgeDefinition(BadgeCategory.weight, 1), [20261201], {'weight_1'});
      expect(progress.isEarned, isTrue);
      expect(progress.isNew, isFalse);
    });

    test('a streak badge uses the first day the run reached its length', () {
      final streak = StreakCalculator.compute([20261201, 20261202, 20261203, 20261205, 20261206], today: 20261206);
      final three = BadgeProgress.fromStreak(const BadgeDefinition(BadgeCategory.foodStreak, 3), streak, seen);
      expect(three.earnedDayKey, 20261203);
      final seven = BadgeProgress.fromStreak(const BadgeDefinition(BadgeCategory.foodStreak, 7), streak, seen);
      expect(seven.isEarned, isFalse);
      expect(seven.value, 5);
    });

    test('the snapshot orders earned badges and picks the closest next badge', () {
      final snapshot = AchievementsSnapshot(
        todayKey: 20261211,
        streaks: const [],
        badges: [
          BadgeProgress.fromEvents(const BadgeDefinition(BadgeCategory.weight, 1), [20261201], seen),
          BadgeProgress.fromEvents(const BadgeDefinition(BadgeCategory.weight, 10), [20261201], seen),
          BadgeProgress.fromEvents(const BadgeDefinition(BadgeCategory.fasting, 1), [20261205], seen),
          BadgeProgress.fromEvents(const BadgeDefinition(BadgeCategory.fasting, 10), [20261205, 20261206, 20261207], seen),
        ],
      );
      expect(snapshot.earned.map((badge) => badge.definition.id), ['fasting_1', 'weight_1']);
      expect(snapshot.earnedCount, 2);
      expect(snapshot.newCount, 2);
      expect(snapshot.next?.definition.id, 'fasting_10');
      expect(snapshot.categories, [BadgeCategory.fasting, BadgeCategory.weight]);
      expect(snapshot.streakOf(TrackerKind.water).current, 0);
    });

    test('every category has increasing thresholds', () {
      for (final category in BadgeCategory.values) {
        final sorted = [...category.thresholds]..sort();
        expect(category.thresholds, sorted);
      }
      expect(BadgeDefinition.all, hasLength(BadgeCategory.values.fold<int>(0, (sum, c) => sum + c.thresholds.length)));
    });
  });

  group('AchievementRepository', () {
    late TestEnvironment environment;

    setUp(() async {
      environment = await TestEnvironment.create();
      environment.healthClock = () => testNow;
      await environment.goals.saveFrom(const NutritionGoal(effectiveFromDayKey: 20261101, calories: 2000));
      await environment.entries.add(sampleEntry(at: DateTime(2026, 12, 7, 12), calories: 2000));
      await environment.entries.add(sampleEntry(at: DateTime(2026, 12, 8, 12), calories: 1950));
      await environment.entries.add(sampleEntry(at: DateTime(2026, 12, 10, 12), calories: 2100));
      await environment.entries.add(sampleEntry(at: DateTime(2026, 12, 11, 12), calories: null));
      await environment.water.add(2000, at: DateTime(2026, 12, 10, 9));
      await environment.water.add(500, at: DateTime(2026, 12, 11, 9));
      final fast = await environment.fasting.start(targetMinutes: 960, at: DateTime(2026, 12, 9, 20));
      await environment.fasting.finish(fast, at: DateTime(2026, 12, 10, 12));
      await environment.weight.add(WeightLog.at(weightKg: 80, loggedAt: DateTime(2026, 12, 11, 7)));
      await environment.journal.save(const JournalEntry(dayKey: 20261211, mood: 4));
    });

    BadgeProgress badge(AchievementsSnapshot snapshot, String id) =>
        snapshot.badges.firstWhere((badge) => badge.definition.id == id);

    test('streaks use the weekly freeze for every tracker', () async {
      final snapshot = await environment.achievements.load(todayKey: testToday);
      final food = snapshot.streakOf(TrackerKind.food);
      expect(food.current, 4);
      expect(food.frozenDays, {20261209});
      expect(food.doneToday, isTrue);
      final calories = snapshot.streakOf(TrackerKind.calories);
      expect(calories.current, 3);
      expect(calories.trackedDays.contains(20261211), isFalse);
      expect(calories.atRisk, isTrue);
      expect(snapshot.streakOf(TrackerKind.water).current, 1);
      expect(snapshot.streakOf(TrackerKind.fasting).current, 1);
      expect(snapshot.streakOf(TrackerKind.weight).current, 1);
      expect(snapshot.streakOf(TrackerKind.journal).current, 1);
    });

    test('badges are earned from history with stable dates', () async {
      final snapshot = await environment.achievements.load(todayKey: testToday);
      expect(badge(snapshot, 'foodStreak_3').earnedDayKey, 20261210);
      expect(badge(snapshot, 'foodStreak_7').value, 4);
      expect(badge(snapshot, 'entries_1').earnedDayKey, 20261207);
      expect(badge(snapshot, 'entries_50').value, 4);
      expect(badge(snapshot, 'calorieGoal_7').value, 3);
      expect(badge(snapshot, 'water_7').value, 1);
      expect(badge(snapshot, 'fasting_1').earnedDayKey, 20261210);
      expect(badge(snapshot, 'weight_1').earnedDayKey, 20261211);
      expect(badge(snapshot, 'journal_7').value, 1);
      expect(snapshot.earned.map((badge) => badge.definition.id), ['weight_1', 'foodStreak_3', 'fasting_1', 'entries_1']);
    });

    test('steps streaks and badges only appear when steps are enabled', () async {
      final hidden = await environment.achievements.load(todayKey: testToday);
      expect(hidden.streaks.map((streak) => streak.kind), isNot(contains(TrackerKind.steps)));
      expect(hidden.badges.where((badge) => badge.definition.category == BadgeCategory.steps), isEmpty);
      await environment.steps.saveSettings(const StepsSettings(enabled: true, goal: 5000));
      await environment.steps.addManual(const StepEntry(dayKey: 20261211, steps: 6000));
      final shown = await environment.achievements.load(todayKey: testToday);
      expect(shown.streakOf(TrackerKind.steps).current, 1);
      expect(badge(shown, 'steps_7').value, 1);
    });

    test('seen badges stop being new', () async {
      final first = await environment.achievements.load(todayKey: testToday);
      expect(first.newCount, 4);
      await environment.achievements.markSeen(['entries_1', 'fasting_1']);
      final second = await environment.achievements.load(todayKey: testToday);
      expect(second.newCount, 2);
      expect(badge(second, 'entries_1').isNew, isFalse);
      expect(await environment.achievements.seenIds(), {'entries_1', 'fasting_1'});
      expect(await environment.appSettings.getValue(AchievementRepository.seenKey), 'entries_1,fasting_1');
    });

    test('an empty database has no streaks and no badges', () async {
      final empty = await TestEnvironment.create();
      final snapshot = await empty.achievements.load(todayKey: testToday);
      expect(snapshot.earnedCount, 0);
      expect(snapshot.streakOf(TrackerKind.food).current, 0);
      expect(snapshot.next, isNotNull);
    });
  });
}
