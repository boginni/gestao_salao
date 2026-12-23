import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_salao/src/ui/site_prototype/components/site_prototype_view.dart';

import '../../../../material_app_testing.dart';

void main() {
  for (final width in [360.0, 1400.0]) {
    testWidgets('given a width of $width '
        'when the site module opens '
        'then its texts, sections and preview show without overflow', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialAppTesting(
          builder: (context) {
            return const Scaffold(body: SitePrototypeView());
          },
        ),
      );

      expect(find.text('Not published'), findsOneWidget);
      expect(find.text('Opening hours'), findsOneWidget);
      expect(find.text('Location map'), findsOneWidget);
      expect(find.text('Your salon, your style'), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });
  }
}
