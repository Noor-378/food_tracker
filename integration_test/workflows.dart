import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/utils/day_key.dart';

class WorkflowDriver {
  WorkflowDriver(this.tester);

  final WidgetTester tester;

  Finder key(String value) => find.byKey(ValueKey(value));

  Future<void> settle() => tester.pumpAndSettle();

  Future<void> reveal(Finder finder) async {
    if (finder.evaluate().isEmpty) {
      final vertical = find.byWidgetPredicate(
        (widget) => widget is Scrollable && axisDirectionToAxis(widget.axisDirection) == Axis.vertical,
      );
      await tester.scrollUntilVisible(finder, 200, scrollable: vertical.last);
    }
    await tester.ensureVisible(finder);
    await settle();
  }

  Future<void> tap(String value) => tapFinder(key(value));

  Future<void> tapFinder(Finder finder) async {
    await reveal(finder);
    await tester.tap(finder);
    await settle();
  }

  Future<void> enter(String value, String text) async {
    await reveal(key(value));
    await tester.enterText(key(value), text);
    await settle();
  }

  String textOf(String value) => tester.widget<Text>(key(value)).data ?? '';

  Future<void> openTab(int index) async {
    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.byType(NavigationDestination)).at(index));
    await settle();
  }

  Future<void> openSetting(String tile) async {
    await openTab(3);
    await tap(tile);
  }

  Future<void> backToHome() async {
    final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
    navigator.popUntil((route) => route.isFirst);
    await settle();
  }
}

typedef Workflow = Future<void> Function(WorkflowDriver driver);

final Map<String, Workflow> workflows = {
  'a food logged from the dashboard counts toward today': (driver) async {
    await driver.tap('dashboard_add_food');
    await driver.tap('dashboard_add_new');
    await driver.enter('food_title_field', 'Shakshuka');
    await driver.tap('meal_chip_breakfast');
    await driver.tap('food_form_next');
    await driver.enter('nutrient_calories', '420');
    await driver.tap('food_form_save');
    expect(driver.textOf('dashboard_calories_consumed'), '420');
    await driver.openTab(1);
    expect(find.text('Shakshuka'), findsWidgets);
  },
  'a food with no nutrition stays unrecorded instead of zero': (driver) async {
    await driver.tap('dashboard_add_food');
    await driver.tap('dashboard_add_new');
    await driver.enter('food_title_field', 'Mystery soup');
    await driver.tap('food_form_save');
    expect(driver.textOf('dashboard_calories_consumed'), '—');
  },
  'a calorie goal shows on the dashboard': (driver) async {
    await driver.tap('dashboard_goals');
    await driver.enter('goal_calories', '2000');
    await driver.tap('goals_save');
    await driver.backToHome();
    expect(find.textContaining('2,000'), findsWidgets);
  },
  'water is logged from its tracker': (driver) async {
    await driver.openSetting('settings_water');
    await driver.tap('water_screen_add_250');
    expect(driver.textOf('water_today_total'), startsWith('250'));
  },
  'a weight is logged and becomes the latest': (driver) async {
    await driver.openSetting('settings_weight');
    await driver.tap('weight_add');
    await driver.enter('weight_value_field', '81.2');
    await driver.tap('weight_submit');
    expect(driver.textOf('weight_latest'), '81.2 kg');
  },
  'the day is rated in the journal': (driver) async {
    await driver.openSetting('settings_journal');
    await driver.tap('journal_mood_4');
    await driver.tap('journal_save');
    expect(driver.key('journal_delete'), findsOneWidget);
  },
  'a fast is started and ended': (driver) async {
    await driver.openSetting('settings_fasting');
    await driver.tap('fasting_preset_16');
    await driver.tap('fasting_start');
    expect(driver.key('fasting_stop'), findsOneWidget);
    await driver.tap('fasting_stop');
    await driver.tapFinder(find.descendant(of: find.byType(AlertDialog), matching: find.byType(FilledButton)));
    expect(driver.key('fasting_start'), findsOneWidget);
  },
  'a shopping list is made and an item is added': (driver) async {
    await driver.openSetting('settings_shopping');
    await driver.tap('shopping_new');
    await driver.tap('shopping_new_empty');
    await driver.enter('shopping_name_field', 'Groceries');
    await driver.tap('shopping_name_submit');
    await driver.tap('shopping_add_item');
    await driver.enter('shopping_item_name', 'Tomatoes');
    await driver.enter('shopping_item_quantity', '1.5');
    await driver.tap('shopping_item_submit');
    expect(find.text('Tomatoes'), findsOneWidget);
    expect(driver.textOf('shopping_progress'), '0 of 1 bought');
  },
  'a water reminder is created': (driver) async {
    await driver.openSetting('settings_reminders');
    await driver.tap('reminders_add');
    await driver.tap('reminder_save');
    expect(find.text('Time to drink water'), findsOneWidget);
  },
  'the language switches to Arabic and back': (driver) async {
    await driver.openTab(3);
    await driver.tapFinder(find.descendant(of: driver.key('language_selector'), matching: find.text('العربية')));
    expect(Directionality.of(driver.tester.element(find.byType(NavigationBar))), TextDirection.rtl);
    expect(find.text('الإعدادات'), findsWidgets);
    await driver.tapFinder(find.descendant(of: driver.key('language_selector'), matching: find.text('English')));
    expect(Directionality.of(driver.tester.element(find.byType(NavigationBar))), TextDirection.ltr);
    expect(find.text('Settings'), findsWidgets);
  },
  'statistics open the calendar for today': (driver) async {
    await driver.openTab(2);
    expect(driver.key('stats_list'), findsOneWidget);
    await driver.tap('stats_open_calendar');
    await driver.tap('cal_today');
    await driver.tap('cal_day_${DayKey.today()}');
    await driver.reveal(driver.key('cal_selected'));
    expect(driver.key('cal_selected'), findsOneWidget);
  },
  'backup and export are reachable from settings': (driver) async {
    await driver.openSetting('settings_backup');
    expect(driver.key('backup_save'), findsOneWidget);
    expect(driver.key('backup_restore'), findsOneWidget);
    await driver.reveal(driver.key('export_save'));
    expect(driver.key('export_save'), findsOneWidget);
  },
};
