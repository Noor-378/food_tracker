<p align="center">
  <img src="docs/showcase/banner.png" alt="Food Tracker" width="100%">
</p>

<h1 align="center">Food Tracker</h1>

<p align="center">
  An offline nutrition and habit tracker built with Flutter.<br>
  Log meals, water, steps, weight and fasting, then follow your progress with streaks, badges and weekly reports.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/Dart-3.12-0175C2?logo=dart&logoColor=white" alt="Dart">
  <img src="https://img.shields.io/badge/Offline-100%25-2E7D32" alt="Offline">
  <img src="https://img.shields.io/badge/Languages-English%20%7C%20العربية-2E7D32" alt="Languages">
</p>

---

## Screenshots

<table>
  <tr>
    <td><img src="docs/showcase/01_dashboard.png" alt="Dashboard in light and dark"></td>
    <td><img src="docs/showcase/02_diary.png" alt="Food diary"></td>
    <td><img src="docs/showcase/03_statistics.png" alt="Statistics"></td>
  </tr>
  <tr>
    <td><img src="docs/showcase/04_compare.png" alt="Compare periods"></td>
    <td><img src="docs/showcase/05_streaks.png" alt="Streaks and weekly report"></td>
    <td><img src="docs/showcase/06_achievements.png" alt="Habit streaks"></td>
  </tr>
  <tr>
    <td><img src="docs/showcase/07_badges.png" alt="Badges"></td>
    <td><img src="docs/showcase/08_reminders.png" alt="Streak reminder"></td>
    <td><img src="docs/showcase/09_widgets.png" alt="Home screen widgets"></td>
  </tr>
</table>

## Features

**Nutrition**
- Daily dashboard with calories, macronutrients, fiber and water against your goals
- Food diary with search, meal filters and daily totals
- Step-by-step food form with portions, reference amounts and optional nutrients
- Food templates, favorites, categories and a weekly meal planner
- Shopping lists, written by hand or built from the meal plan
- Unknown nutrients stay unknown: a missing value is never counted as zero

**Health and habits**
- Water, steps, weight, body measurements, fasting and a daily health journal
- Streaks for every habit, with one automatic freeze per week
- Badges for logging, goals, fasting, water and more
- Weekly report that compares each week with the previous one

**Insights**
- 7, 30 and 90-day statistics with charts
- Period comparison for calories, protein and steps
- Calendar view of logged, frozen and missed days

**Reminders and widgets**
- Custom reminders with their own sounds
- Streak reminder at 8 PM on days with nothing logged, with editable title, text and time
- Android home screen widgets for nutrition, water, steps, weight, fasting and streak

**Everywhere**
- Works fully offline; all data stays on the device
- English and Arabic with full right-to-left layout
- Light and dark themes with a choice of main colour
- Backup and restore, plus CSV export

## Tech stack

| Area | Choice |
| --- | --- |
| Framework | Flutter, Dart |
| State and navigation | GetX (`GetBuilder` with ids, bindings per route) |
| Database | Drift on SQLite |
| Charts | fl_chart |
| Notifications | flutter_local_notifications |
| Home widgets | home_widget with native Android `RemoteViews` |
| Architecture | MVC with repositories and services |

## Getting started

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Run the tests:

```bash
flutter test
```

### Demo data

To fill the app with six weeks of realistic sample data:

```bash
flutter test tool/demo_data_test.dart
```

This writes `build/demo/food_tracker_demo.ftbak`. Copy it to the phone and restore it from **Settings → Backup**.

### Regenerating the showcase images

The images in `docs/showcase` are generated from the screenshots in `docs` with Python and Pillow:

```bash
pip install pillow
python tool/showcase.py
```
