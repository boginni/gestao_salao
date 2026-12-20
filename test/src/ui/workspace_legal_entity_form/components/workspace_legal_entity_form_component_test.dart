import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_salao/src/ui/workspace_legal_entity_form/components/workspace_legal_entity_form_component.dart';
import 'package:gestao_salao/src/ui/workspace_legal_entity_form/components/workspace_legal_entity_form_random_fill_button.dart';
import 'package:gestao_salao/src/ui/workspace_legal_entity_form/controllers/workspace_legal_entity_form_store.dart';

import '../../../../material_app_testing.dart';

void main() {
  for (final width in [360.0, 1280.0]) {
    testWidgets('given a ${width.toInt()} wide screen '
        'when the form is saved empty '
        'then every required field says what is missing', (tester) async {
      tester.view.physicalSize = Size(width, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final store = WorkspaceLegalEntityFormStore();
      addTearDown(store.dispose);

      await tester.pumpWidget(
        MaterialAppTesting(
          builder: (context) {
            return Scaffold(
              body: WorkspaceLegalEntityFormComponent(
                store: store,
                onSave: () => store.formKey.currentState?.validate(),
              ),
            );
          },
        ),
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Enter a valid CNPJ'), findsOneWidget);
      expect(find.text('Choose a tax regime'), findsOneWidget);
      expect(find.text('Enter the 8 digits of the CEP'), findsOneWidget);
      expect(find.text('Enter the 2 letters of the state'), findsOneWidget);
      expect(find.text('This field is required'), findsNWidgets(5));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('given the debug fill button '
      'when it is pressed '
      'then the whole form passes validation', (tester) async {
    tester.view.physicalSize = const Size(1280, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = WorkspaceLegalEntityFormStore();
    addTearDown(store.dispose);

    await tester.pumpWidget(
      MaterialAppTesting(
        builder: (context) {
          return Scaffold(
            appBar: AppBar(
              actions: [WorkspaceLegalEntityFormRandomFillButton(store: store)],
            ),
            body: ListenableBuilder(
              listenable: store,
              builder: (context, child) {
                return WorkspaceLegalEntityFormComponent(
                  store: store,
                  onSave: () {},
                );
              },
            ),
          );
        },
      ),
    );
    await tester.tap(find.byTooltip('Fill with random values'));
    await tester.pumpAndSettle();

    expect(store.formKey.currentState?.validate(), isTrue);
    expect(store.taxRegime, isNotNull);
  });
}
