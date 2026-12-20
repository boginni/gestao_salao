import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart' hide TestFailure;
import 'package:gestao_salao/src/domain/dto/entities/tax_regime_enum.dart';
import 'package:gestao_salao/src/domain/failures/invalid_route_params_failure.dart';
import 'package:gestao_salao/src/domain/failures/legal_entity_already_exists_failure.dart';
import 'package:gestao_salao/src/domain/failures/legal_entity_not_found_failure.dart';
import 'package:gestao_salao/src/domain/repositories/legal_entity_repository.dart';
import 'package:gestao_salao/src/ui/workspace_legal_entity_form/controllers/workspace_legal_entity_form_controller.dart';
import 'package:gestao_salao/src/ui/workspace_legal_entity_form/controllers/workspace_legal_entity_form_store.dart';
import 'package:gestao_salao/src/ui/workspace_legal_entity_form/entities/legal_entity_form_mode_enum.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../legal_entity_testing.dart';

class MockLegalEntityRepository extends Mock implements LegalEntityRepository {}

void main() {
  late MockLegalEntityRepository repository;
  late WorkspaceLegalEntityFormStore store;

  setUpAll(() {
    registerFallbackValue(testLegalEntityParams);
  });

  setUp(() {
    repository = MockLegalEntityRepository();
    store = WorkspaceLegalEntityFormStore();
  });

  tearDown(() => store.dispose());

  WorkspaceLegalEntityFormController controllerFor(
    LegalEntityFormModeEnum mode, {
    String? workspaceId = 'workspace-id',
    String? legalEntityId,
  }) {
    return WorkspaceLegalEntityFormController(
      repository,
      store: store,
      mode: mode,
      workspaceId: workspaceId,
      legalEntityId: legalEntityId,
    );
  }

  /// Fills the store as if typed, and makes the form pass validation.
  Future<void> showFilledForm(WidgetTester tester) async {
    store
      ..cnpjController.text = '11.222.333/0001-81'
      ..legalNameController.text = 'Salão Exemplo Ltda'
      ..taxRegime = TaxRegimeEnum.mei;

    await tester.pumpWidget(
      MaterialApp(
        home: Material(
          child: Form(key: store.formKey, child: const SizedBox()),
        ),
      ),
    );
  }

  test('given a page address without a workspace id '
      'when init runs '
      'then the store fails with invalid route params', () async {
    await controllerFor(
      LegalEntityFormModeEnum.creation,
      workspaceId: null,
    ).init();

    final state = store.state as WorkspaceLegalEntityFormStoreFailureState;
    expect(state.failure, isA<InvalidRouteParamsFailure>());
  });

  test('given a registration '
      'when init runs '
      'then the empty form is shown without loading anything', () async {
    await controllerFor(LegalEntityFormModeEnum.creation).init();

    expect(store.state, isA<WorkspaceLegalEntityFormStoreSuccessState>());
    verifyZeroInteractions(repository);
  });

  test('given an edition of an existing legal entity '
      'when init runs '
      'then the form is filled with its data', () async {
    when(
      () => repository.findById('workspace-id', 'legal-entity-id'),
    ).thenAnswer((_) async => const Result.success(testLegalEntity));

    await controllerFor(
      LegalEntityFormModeEnum.edition,
      legalEntityId: 'legal-entity-id',
    ).init();

    expect(store.state, isA<WorkspaceLegalEntityFormStoreSuccessState>());
    expect(store.cnpjController.text, '11222333000181');
    expect(store.cityController.text, 'São Paulo');
    expect(store.taxRegime, TaxRegimeEnum.simplesNacional);
  });

  test('given an edition of a legal entity not in the workspace '
      'when init runs '
      'then the store fails as not found without reporting it', () async {
    when(() => repository.findById('workspace-id', 'missing-id')).thenAnswer(
      (_) async => const Result.failure(LegalEntityNotFoundFailure()),
    );

    await controllerFor(
      LegalEntityFormModeEnum.edition,
      legalEntityId: 'missing-id',
    ).init();

    final state = store.state as WorkspaceLegalEntityFormStoreFailureState;
    expect(state.failure, isA<LegalEntityNotFoundFailure>());
  });

  testWidgets('given a filled registration '
      'when it is saved '
      'then it is sent, the form starts empty again and onSaved runs', (
    tester,
  ) async {
    var wasSaved = false;
    final controller = controllerFor(LegalEntityFormModeEnum.creation);
    when(
      () => repository.create('workspace-id', any()),
    ).thenAnswer((_) async => const Result.success(testLegalEntity));
    await showFilledForm(tester);

    await controller.save(onSaved: () => wasSaved = true);

    final sentParams =
        verify(
              () => repository.create('workspace-id', captureAny()),
            ).captured.single
            as dynamic;
    expect(sentParams.cnpj, '11.222.333/0001-81');
    expect(wasSaved, isTrue);
    expect(store.cnpjController.text, isEmpty);
    expect(store.taxRegime, isNull);
    expect(store.state, isA<WorkspaceLegalEntityFormStoreInitialState>());
  });

  testWidgets('given the CNPJ is already in the workspace '
      'when the registration is saved '
      'then the form shows why and keeps what was typed', (tester) async {
    var wasSaved = false;
    final controller = controllerFor(LegalEntityFormModeEnum.creation);
    when(() => repository.create('workspace-id', any())).thenAnswer(
      (_) async => const Result.failure(LegalEntityAlreadyExistsFailure()),
    );
    await showFilledForm(tester);

    await controller.save(onSaved: () => wasSaved = true);

    expect(store.savingFailure, isA<LegalEntityAlreadyExistsFailure>());
    expect(store.cnpjController.text, '11.222.333/0001-81');
    expect(wasSaved, isFalse);
  });
}
