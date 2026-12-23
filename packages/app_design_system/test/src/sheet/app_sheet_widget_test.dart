import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpSheet(
    WidgetTester tester, {
    required double width,
    VoidCallback? onTapRow,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: width,
            child: AppSheetWidget(
              columns: const [
                AppSheetColumnRecord(label: 'Client', minWidth: 300),
                AppSheetColumnRecord(
                  label: 'Note',
                  minWidth: 300,
                  hidingPriority: 1,
                ),
                AppSheetColumnRecord(
                  label: 'Amount',
                  minWidth: 150,
                  isNumeric: true,
                ),
              ],
              rows: [
                AppSheetRowRecord(
                  onTap: onTapRow,
                  cells: const [
                    Text('Ana Souza'),
                    Text('Paid in cash'),
                    Text(r'R$ 120,00'),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('given a row '
      'when it is tapped '
      'then its callback runs', (tester) async {
    var tapCount = 0;
    await pumpSheet(tester, width: 800, onTapRow: () => tapCount++);

    await tester.tap(find.text('Ana Souza'));

    expect(tapCount, 1);
    expect(find.text('Client'), findsOneWidget);
    expect(find.text('Paid in cash'), findsOneWidget);
  });

  testWidgets('given columns wider than the screen '
      'when the sheet is built '
      'then it hides the hidable column and never scrolls', (tester) async {
    await pumpSheet(tester, width: 400);

    expect(tester.takeException(), isNull);
    expect(find.byType(Scrollable), findsNothing);
    expect(find.text('Note'), findsNothing);
    expect(find.text(r'R$ 120,00'), findsOneWidget);
  });
}
