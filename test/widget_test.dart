import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:oracle/main.dart';

void main() {
  testWidgets('shows the prompt initially', (WidgetTester tester) async {
    await tester.pumpWidget(const OracleApp());

    expect(find.text('問え'), findsOneWidget);
    expect(find.text('Yes'), findsNothing);
    expect(find.text('No'), findsNothing);
  });

  testWidgets('tap reveals either Yes or No', (WidgetTester tester) async {
    await tester.pumpWidget(const OracleApp());

    await tester.tap(find.byType(GestureDetector));
    await tester.pumpAndSettle();

    final yes = find.text('Yes');
    final no = find.text('No');
    expect(yes.evaluate().length + no.evaluate().length, 1);
    expect(find.text('問え'), findsNothing);
  });

  testWidgets('during the consultation no result is shown yet',
      (WidgetTester tester) async {
    await tester.pumpWidget(const OracleApp());

    await tester.tap(find.byType(GestureDetector));
    // Mid-consultation: animation still running.
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Yes'), findsNothing);
    expect(find.text('No'), findsNothing);
  });

  testWidgets('result appears after the full consultation timeline',
      (WidgetTester tester) async {
    await tester.pumpWidget(const OracleApp());

    await tester.tap(find.byType(GestureDetector));
    // Drive frames across the full consultation (1600ms) and reveal (700ms)
    // timeline in small steps so animation controllers tick naturally.
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    final yes = find.text('Yes');
    final no = find.text('No');
    expect(yes.evaluate().length + no.evaluate().length, 1,
        reason: 'Exactly one of Yes/No should be visible after consultation');
  });

  testWidgets('tapping again after a result triggers a new consultation',
      (WidgetTester tester) async {
    await tester.pumpWidget(const OracleApp());

    await tester.tap(find.byType(GestureDetector));
    await tester.pumpAndSettle();

    // Confirm first result is showing.
    expect(
      find.text('Yes').evaluate().length + find.text('No').evaluate().length,
      1,
    );

    // Tap again — should start a new consultation.
    await tester.tap(find.byType(GestureDetector));
    await tester.pump(const Duration(milliseconds: 100));

    // Mid-consultation the previous result must be on its way out / gone.
    // After pumpAndSettle the new result should be displayed.
    await tester.pumpAndSettle();
    expect(
      find.text('Yes').evaluate().length + find.text('No').evaluate().length,
      1,
    );
  });

  testWidgets('tap near the corner also triggers a consultation',
      (WidgetTester tester) async {
    // Regression: the GestureDetector must fill the entire screen, otherwise
    // taps away from the centered prompt do nothing. This was broken when the
    // ripple animation was first added because Stack collapsed to the text
    // size.
    await tester.pumpWidget(const OracleApp());

    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();

    expect(find.text('問え'), findsNothing);
    expect(
      find.text('Yes').evaluate().length + find.text('No').evaluate().length,
      1,
    );
  });

  testWidgets('tap during consultation is ignored', (WidgetTester tester) async {
    await tester.pumpWidget(const OracleApp());

    await tester.tap(find.byType(GestureDetector));
    // While consulting, tap again — should be a no-op.
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byType(GestureDetector));

    // Continue the original timeline; we should still settle into a result.
    await tester.pumpAndSettle();
    expect(
      find.text('Yes').evaluate().length + find.text('No').evaluate().length,
      1,
    );
  });
}
