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
}
