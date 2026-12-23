import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_salao/src/ui/analytics_prototype/components/analytics_prototype_view.dart';
import 'package:gestao_salao/src/ui/analytics_prototype/records/analytics_sample_record.dart';

import '../../../../material_app_testing.dart';

void main() {
  for (final width in [360.0, 1400.0]) {
    testWidgets('given a width of $width '
        'when the analytics module opens '
        'then its totals come from the sample and nothing overflows', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialAppTesting(
          builder: (context) {
            return const Scaffold(
              body: AnalyticsPrototypeView(
                sample: AnalyticsSampleRecord(
                  viewsPerDay: [10, 20, 30],
                  visitorsBySource: {'Google': 60},
                  directVisitors: 40,
                  contactClicksByButton: {'WhatsApp': 7},
                  phoneCallClicks: 3,
                ),
              ),
            );
          },
        ),
      );

      expect(
        find.text("Sample data: analytics aren't collected yet"),
        findsOneWidget,
      );
      expect(find.text('60'), findsWidgets);
      expect(find.text('100'), findsOneWidget);
      expect(find.text('10.0%'), findsOneWidget);
      expect(find.text('Direct'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
