import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_salao/src/ui/animations_prototype/controllers/animations_prototype_controller.dart';
import 'package:gestao_salao/src/ui/animations_prototype/controllers/animations_prototype_store.dart';
import 'package:gestao_salao/src/ui/animations_prototype/pages/animations_prototype_page.dart';

import '../../../../material_app_testing.dart';

void main() {
  Future<AnimationsPrototypeStore> openPage(WidgetTester tester) async {
    final store = AnimationsPrototypeStore();
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialAppTesting(
        builder: (context) => AnimationsPrototypePage(
          controller: AnimationsPrototypeController(store: store),
        ),
      ),
    );

    return store;
  }

  testWidgets('given animations are on '
      'when the page opens '
      'then the money counts up to its amount', (tester) async {
    await openPage(tester);

    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(r'R$ 1.840,00'), findsNothing);

    await tester.pump(const Duration(seconds: 2));
    expect(find.text(r'R$ 1.840,00'), findsOneWidget);
  });

  testWidgets('given animations are turned off '
      'when the effects play again '
      'then they show their final look at once', (tester) async {
    final store = await openPage(tester);

    store.isAnimationEnabled = false;
    store.playCount = store.playCount + 1;
    await tester.pump();

    expect(find.text(r'R$ 1.840,00'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
