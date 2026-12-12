import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/widgets/confirm_dialog.dart';
import 'package:food_tracker/app/core/widgets/section_card.dart';
import 'package:food_tracker/app/core/widgets/state_views.dart';
import 'package:food_tracker/app/localization/app_language.dart';
import 'package:get/get.dart';

import '../helpers/test_app.dart';

void main() {
  setUp(resetGetX);
  tearDown(Get.reset);

  testWidgets('EmptyStateView shows the default title, message and action', (tester) async {
    var tapped = false;
    await pumpTestApp(
      tester,
      home: Scaffold(
        body: EmptyStateView(
          message: 'No food yet',
          action: TextButton(onPressed: () => tapped = true, child: const Text('Add food')),
        ),
      ),
    );
    expect(find.text('Nothing here yet'), findsOneWidget);
    expect(find.text('No food yet'), findsOneWidget);
    await tester.tap(find.text('Add food'));
    expect(tapped, isTrue);
  });

  testWidgets('ErrorStateView calls retry', (tester) async {
    var retries = 0;
    await pumpTestApp(
      tester,
      home: Scaffold(body: ErrorStateView(message: 'Failed', onRetry: () => retries++)),
    );
    expect(find.text('Something went wrong'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(retries, 1);
  });

  testWidgets('ErrorStateView hides retry when no callback is given', (tester) async {
    await pumpTestApp(tester, home: const Scaffold(body: ErrorStateView(message: 'Failed')));
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('LoadingView shows a progress indicator', (tester) async {
    await setPhoneSurface(tester);
    await tester.pumpWidget(buildTestApp(home: const Scaffold(body: LoadingView())));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('SectionCard renders title, trailing and child', (tester) async {
    await pumpTestApp(
      tester,
      home: const Scaffold(
        body: SectionCard(title: 'Water', trailing: Icon(Icons.add), child: Text('1500 ml')),
      ),
    );
    expect(find.text('Water'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
    expect(find.text('1500 ml'), findsOneWidget);
  });

  group('ConfirmDialog', () {
    Future<Future<bool>> openDeleteDialog(WidgetTester tester, {AppLanguage language = AppLanguage.english}) async {
      await pumpTestApp(tester, home: const Scaffold(body: SizedBox()), language: language);
      final result = ConfirmDialog.confirmDelete();
      await tester.pumpAndSettle();
      return result;
    }

    testWidgets('returns true when confirmed', (tester) async {
      final result = await openDeleteDialog(tester);
      expect(find.text('Delete item?'), findsOneWidget);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(await result, isTrue);
    });

    testWidgets('returns false when cancelled', (tester) async {
      final result = await openDeleteDialog(tester);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(await result, isFalse);
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('returns false when dismissed by tapping outside', (tester) async {
      final result = await openDeleteDialog(tester);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(await result, isFalse);
    });

    testWidgets('is localized in Arabic', (tester) async {
      final result = await openDeleteDialog(tester, language: AppLanguage.arabic);
      expect(find.text('حذف العنصر؟'), findsOneWidget);
      expect(find.text('إلغاء'), findsOneWidget);
      await tester.tap(find.text('إلغاء'));
      await tester.pumpAndSettle();
      expect(await result, isFalse);
    });
  });
}
