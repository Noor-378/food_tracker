import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/utils/day_key.dart';
import 'package:food_tracker/app/localization/app_language.dart';
import 'package:food_tracker/app/routes/app_routes.dart';
import 'package:food_tracker/data/models/health.dart';
import 'package:food_tracker/modules/health/fasting_controller.dart';
import 'package:food_tracker/modules/health/views/fasting_view.dart';
import 'package:food_tracker/modules/health/views/journal_view.dart';
import 'package:get/get.dart';

import '../helpers/test_app.dart';
import '../helpers/test_environment.dart';

void main() {
  setUp(resetGetX);
  tearDown(Get.reset);

  int dayKeyAgo(int days) => DayKey.addDays(DayKey.today(), -days);

  Future<TestEnvironment> open(
    WidgetTester tester,
    String route, {
    Future<void> Function(TestEnvironment environment)? seed,
    AppLanguage language = AppLanguage.english,
  }) async {
    final environment = await TestEnvironment.create(language: language);
    if (seed != null) await seed(environment);
    await environment.pumpApp(tester, language: language);
    await environment.pushRoute(tester, route);
    return environment;
  }

  Future<void> closeRoute(WidgetTester tester) async {
    Get.back<void>();
    await tester.pumpAndSettle();
  }

  String textOf(WidgetTester tester, String key) => tester.widget<Text>(find.byKey(ValueKey(key))).data!;

  Future<void> scrollTo(WidgetTester tester, String key) async {
    await tester.scrollUntilVisible(find.byKey(ValueKey(key)), 200, scrollable: find.byType(Scrollable).last);
    await tester.ensureVisible(find.byKey(ValueKey(key)));
    await tester.pumpAndSettle();
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(ValueKey(key)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey(key)));
    await tester.pumpAndSettle();
  }

  testWidgets('settings opens the journal and the fasting screen', (tester) async {
    final environment = await TestEnvironment.create();
    await environment.pumpApp(tester);
    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Settings')));
    await tester.pumpAndSettle();
    for (final (key, type) in [('settings_journal', JournalView), ('settings_fasting', FastingView)]) {
      await tester.scrollUntilVisible(find.byKey(ValueKey(key)), 200, scrollable: find.byType(Scrollable).last);
      await tester.ensureVisible(find.byKey(ValueKey(key)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey(key)));
      await tester.pumpAndSettle();
      expect(find.byType(type), findsOneWidget);
      await closeRoute(tester);
    }
  });

  group('JournalView', () {
    testWidgets('rates the day, enters sleep and notes, and saves', (tester) async {
      final environment = await open(tester, AppRoutes.journal);
      expect(textOf(tester, 'journal_date_label'), 'Today');
      await tapKey(tester, 'journal_mood_4');
      await tapKey(tester, 'journal_energy_2');
      await tapKey(tester, 'journal_energy_2');
      await tapKey(tester, 'journal_hunger_3');
      await tester.enterText(find.byKey(const ValueKey('journal_sleep_field')), '7.5');
      await tester.enterText(find.byKey(const ValueKey('journal_notes_field')), 'Light dinner');
      await tapKey(tester, 'journal_save');
      final saved = await environment.journal.forDay(DayKey.today());
      expect(saved!.mood, 4);
      expect(saved.energy, isNull);
      expect(saved.hunger, 3);
      expect(saved.sleepHours, 7.5);
      expect(saved.notes, 'Light dinner');
      expect(find.byKey(const ValueKey('journal_delete')), findsOneWidget);
    });

    testWidgets('invalid sleep hours show an error and nothing is saved', (tester) async {
      final environment = await open(tester, AppRoutes.journal);
      await tapKey(tester, 'journal_mood_2');
      await tester.enterText(find.byKey(const ValueKey('journal_sleep_field')), '30');
      await tester.pumpAndSettle();
      expect(find.text('Sleep must be between 0 and 24 hours'), findsOneWidget);
      await tapKey(tester, 'journal_save');
      expect(await environment.journal.forDay(DayKey.today()), isNull);
    });

    testWidgets('the next day button is disabled on today and days can be browsed', (tester) async {
      await open(
        tester,
        AppRoutes.journal,
        seed: (environment) => environment.journal.save(JournalEntry(dayKey: dayKeyAgo(1), mood: 1)),
      );
      final next = tester.widget<IconButton>(find.byKey(const ValueKey('journal_next_day')));
      expect(next.onPressed, isNull);
      await tapKey(tester, 'journal_prev_day');
      expect(textOf(tester, 'journal_date_label'), isNot('Today'));
      final chip = tester.widget<ChoiceChip>(find.byKey(const ValueKey('journal_mood_1')));
      expect(chip.selected, isTrue);
      await tapKey(tester, 'journal_next_day');
      expect(textOf(tester, 'journal_date_label'), 'Today');
    });

    testWidgets('trends show averages and history opens a past day', (tester) async {
      await open(
        tester,
        AppRoutes.journal,
        seed: (environment) async {
          await environment.journal.save(JournalEntry(dayKey: dayKeyAgo(1), mood: 3, sleepHours: 6));
          await environment.journal.save(JournalEntry(dayKey: dayKeyAgo(2), mood: 4, notes: 'Walk'));
        },
      );
      await tester.tap(find.byKey(const ValueKey('journal_tab_trends')));
      await tester.pumpAndSettle();
      expect(textOf(tester, 'journal_logged_days'), 'Logged on 2 of 30 days');
      expect(textOf(tester, 'journal_avg_mood'), '3.5 / 5');
      expect(textOf(tester, 'journal_avg_sleepHours'), '6 h');
      expect(textOf(tester, 'journal_avg_hunger'), 'value_missing'.tr);
      await tapKey(tester, 'journal_metric_sleepHours');
      await tapKey(tester, 'range_quarter');
      expect(find.byKey(const ValueKey('journal_chart')), findsOneWidget);
      await scrollTo(tester, 'journal_day_${dayKeyAgo(2)}');
      await tester.tap(find.byKey(ValueKey('journal_day_${dayKeyAgo(2)}')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('journal_notes_field')), findsOneWidget);
      expect(find.text('Walk'), findsOneWidget);
    });

    testWidgets('deleting from history asks first and offers undo', (tester) async {
      final environment = await open(
        tester,
        AppRoutes.journal,
        seed: (environment) => environment.journal.save(JournalEntry(dayKey: dayKeyAgo(3), energy: 5)),
      );
      await tester.tap(find.byKey(const ValueKey('journal_tab_trends')));
      await tester.pumpAndSettle();
      await scrollTo(tester, 'journal_day_delete_${dayKeyAgo(3)}');
      await tester.tap(find.byKey(ValueKey('journal_day_delete_${dayKeyAgo(3)}')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(await environment.journal.forDay(dayKeyAgo(3)), isNull);
      expect(find.byKey(const ValueKey('journal_empty')), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect((await environment.journal.forDay(dayKeyAgo(3)))!.energy, 5);
    });

    testWidgets('switching tabs keeps the unsaved draft', (tester) async {
      await open(tester, AppRoutes.journal);
      await tapKey(tester, 'journal_sleepQuality_4');
      await tester.enterText(find.byKey(const ValueKey('journal_notes_field')), 'Draft note');
      await tester.tap(find.byKey(const ValueKey('journal_tab_trends')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('journal_tab_entry')));
      await tester.pumpAndSettle();
      expect(find.text('Draft note'), findsOneWidget);
      expect(tester.widget<ChoiceChip>(find.byKey(const ValueKey('journal_sleepQuality_4'))).selected, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders right to left in Arabic', (tester) async {
      await open(tester, AppRoutes.journal, language: AppLanguage.arabic);
      expect(find.text('اليوميات الصحية'), findsOneWidget);
      expect(Directionality.of(tester.element(find.byType(JournalView))), TextDirection.rtl);
      await tester.tap(find.byKey(const ValueKey('journal_tab_trends')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('FastingView', () {
    testWidgets('starts a fast with a preset and ends it early', (tester) async {
      final environment = await open(tester, AppRoutes.fasting);
      await tapKey(tester, 'fasting_preset_18');
      await tapKey(tester, 'fasting_start');
      final active = await environment.fasting.active();
      expect(active!.targetMinutes, 18 * 60);
      expect(textOf(tester, 'fasting_elapsed'), startsWith('00:00:0'));
      expect(textOf(tester, 'fasting_remaining'), contains('remaining'));
      await tester.pump(const Duration(seconds: 2));
      await tapKey(tester, 'fasting_stop');
      expect(find.text('End this fast?'), findsOneWidget);
      await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('End fast')));
      await tester.pumpAndSettle();
      expect(await environment.fasting.active(), isNull);
      expect(find.byKey(const ValueKey('fasting_start')), findsOneWidget);
      await scrollTo(tester, 'fasting_session_${active.id}');
      expect(textOf(tester, 'fasting_summary_count'), '1');
      expect(textOf(tester, 'fasting_summary_reached'), '0');
    });

    testWidgets('a custom target is validated in the dialog', (tester) async {
      final environment = await open(tester, AppRoutes.fasting);
      await tapKey(tester, 'fasting_preset_custom');
      await tester.enterText(find.byKey(const ValueKey('fasting_custom_field')), '0.5');
      await tester.tap(find.byKey(const ValueKey('fasting_custom_submit')));
      await tester.pumpAndSettle();
      expect(find.text('Target must be between 1 and 168 hours'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('fasting_custom_field')), '22');
      await tester.tap(find.byKey(const ValueKey('fasting_custom_submit')));
      await tester.pumpAndSettle();
      expect(find.text('22 h'), findsOneWidget);
      await tapKey(tester, 'fasting_start');
      expect((await environment.fasting.active())!.targetMinutes, 22 * 60);
      await closeRoute(tester);
    });

    testWidgets('a fast that was already running is shown with its elapsed time', (tester) async {
      final environment = await open(
        tester,
        AppRoutes.fasting,
        seed: (environment) => environment.fasting.start(
          targetMinutes: 16 * 60,
          at: DateTime.now().subtract(const Duration(hours: 2, minutes: 1)),
        ),
      );
      expect(textOf(tester, 'fasting_elapsed'), startsWith('02:01:'));
      expect(textOf(tester, 'fasting_remaining'), startsWith('13 h 5'));
      await tester.pump(const Duration(seconds: 1));
      await tapKey(tester, 'fasting_discard');
      await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Discard fast')));
      await tester.pumpAndSettle();
      expect(await environment.fasting.active(), isNull);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 3000));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('fasting_start')), findsOneWidget);
      expect(Get.find<FastingController>().isTicking, isFalse);
    });

    testWidgets('the timer keeps counting every second', (tester) async {
      await open(
        tester,
        AppRoutes.fasting,
        seed: (environment) => environment.fasting.start(
          targetMinutes: 60,
          at: DateTime.now().subtract(const Duration(minutes: 30)),
        ),
      );
      final controller = Get.find<FastingController>();
      expect(controller.isTicking, isTrue);
      final before = controller.now;
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 1100)));
      await tester.pump(const Duration(seconds: 1));
      expect(controller.now.isAfter(before), isTrue);
      await closeRoute(tester);
      expect(controller.isTicking, isFalse);
    });

    testWidgets('history and summary list completed fasts with delete and undo', (tester) async {
      late int id;
      final environment = await open(
        tester,
        AppRoutes.fasting,
        seed: (environment) async {
          final start = DateTime.now().subtract(const Duration(days: 1, hours: 4));
          id = await environment.fasting.start(targetMinutes: 16 * 60, at: start);
          await environment.fasting.finish(id, at: start.add(const Duration(hours: 17)));
        },
      );
      expect(textOf(tester, 'fasting_summary_count'), '1');
      expect(textOf(tester, 'fasting_summary_reached'), '1');
      expect(textOf(tester, 'fasting_summary_average'), '17 h');
      await scrollTo(tester, 'fasting_session_delete_$id');
      expect(find.text('17 h / 16 h'), findsOneWidget);
      await tester.tap(find.byKey(ValueKey('fasting_session_delete_$id')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(await environment.fasting.history(), isEmpty);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect((await environment.fasting.history()).single.id, id);
    });

    testWidgets('dashboard shows a running fast and opens the timer', (tester) async {
      final environment = await TestEnvironment.create();
      await environment.fasting.start(targetMinutes: 16 * 60, at: DateTime.now().subtract(const Duration(hours: 1)));
      await environment.pumpApp(tester);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('dashboard_open_fasting')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(textOf(tester, 'dashboard_fasting_start'), startsWith('Fasting since'));
      expect(textOf(tester, 'dashboard_fasting_target'), endsWith('(16 h)'));
      await tester.ensureVisible(find.byKey(const ValueKey('dashboard_open_fasting')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('dashboard_open_fasting')));
      await tester.pumpAndSettle();
      expect(find.byType(FastingView), findsOneWidget);
      await closeRoute(tester);
    });

    testWidgets('dashboard hides the fasting card when no fast is running', (tester) async {
      final environment = await TestEnvironment.create();
      await environment.pumpApp(tester);
      expect(find.byKey(const ValueKey('dashboard_fasting'), skipOffstage: false), findsNothing);
    });

    testWidgets('renders right to left in Arabic while running', (tester) async {
      await open(
        tester,
        AppRoutes.fasting,
        language: AppLanguage.arabic,
        seed: (environment) => environment.fasting.start(
          targetMinutes: 60,
          at: DateTime.now().subtract(const Duration(hours: 2)),
        ),
      );
      expect(find.text('صيام جارٍ'), findsOneWidget);
      expect(find.text('تم بلوغ الهدف'), findsOneWidget);
      expect(Directionality.of(tester.element(find.byType(FastingView))), TextDirection.rtl);
      expect(tester.takeException(), isNull);
      await closeRoute(tester);
    });
  });
}
