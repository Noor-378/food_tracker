import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/widgets/app_feedback.dart';
import 'package:get/get.dart';

import '../helpers/test_app.dart';

void main() {
  setUp(resetGetX);
  tearDown(Get.reset);

  testWidgets('success shows a neutral snackbar', (tester) async {
    await pumpTestApp(tester, home: const Scaffold(body: SizedBox()));
    AppFeedback.success('Saved successfully');
    await tester.pump();
    final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
    expect(find.text('Saved successfully'), findsOneWidget);
    expect(snackBar.backgroundColor, isNull);
  });

  testWidgets('error uses the error container color', (tester) async {
    await pumpTestApp(tester, home: const Scaffold(body: SizedBox()));
    AppFeedback.error('Could not save');
    await tester.pump();
    final context = tester.element(find.byType(Scaffold));
    final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
    expect(find.text('Could not save'), findsOneWidget);
    expect(snackBar.backgroundColor, Theme.of(context).colorScheme.errorContainer);
  });

  testWidgets('a new message replaces the current one', (tester) async {
    await pumpTestApp(tester, home: const Scaffold(body: SizedBox()));
    AppFeedback.success('First');
    await tester.pump();
    AppFeedback.success('Second');
    await tester.pumpAndSettle();
    expect(find.text('First'), findsNothing);
    expect(find.text('Second'), findsOneWidget);
  });

  testWidgets('withAction runs the action when tapped', (tester) async {
    await pumpTestApp(tester, home: const Scaffold(body: SizedBox()));
    var undone = false;
    AppFeedback.withAction(message: 'Deleted', actionLabel: 'Undo', onAction: () => undone = true);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Undo'));
    await tester.pump();
    expect(undone, isTrue);
  });

  test('does nothing when no app is mounted', () {
    expect(() => AppFeedback.success('ignored'), returnsNormally);
    expect(() => AppFeedback.error('ignored'), returnsNormally);
    expect(
      () => AppFeedback.withAction(message: 'm', actionLabel: 'a', onAction: () {}),
      returnsNormally,
    );
  });
}
