import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart' hide TestFailure;
import 'package:gestao_salao/src/domain/dto/entities/catalog_item_entity.dart';
import 'package:gestao_salao/src/domain/dto/entities/catalog_item_kind_enum.dart';
import 'package:gestao_salao/src/domain/dto/params/catalog_item_params.dart';
import 'package:gestao_salao/src/domain/failures/invalid_route_params_failure.dart';
import 'package:gestao_salao/src/domain/failures/workspace_access_denied_failure.dart';
import 'package:gestao_salao/src/domain/repositories/catalog_item_repository.dart';
import 'package:gestao_salao/src/ui/workspace_catalog_item_form/controllers/workspace_catalog_item_form_controller.dart';
import 'package:gestao_salao/src/ui/workspace_catalog_item_form/controllers/workspace_catalog_item_form_store.dart';
import 'package:gestao_salao/src/ui/workspace_catalog_item_form/entities/catalog_item_form_mode_enum.dart';
import 'package:mocktail/mocktail.dart';

class MockCatalogItemRepository extends Mock implements CatalogItemRepository {}

void main() {
  late MockCatalogItemRepository repository;
  late WorkspaceCatalogItemFormStore store;

  const shampoo = CatalogItemEntity(
    id: 'shampoo-id',
    kind: CatalogItemKindEnum.product,
    name: 'Shampoo',
    description: '300 ml',
    priceCents: 4550,
  );

  setUpAll(() {
    registerFallbackValue(
      const CatalogItemParams(
        kind: null,
        name: '',
        description: '',
        priceCents: null,
      ),
    );
  });

  setUp(() {
    repository = MockCatalogItemRepository();
    store = WorkspaceCatalogItemFormStore();
  });

  tearDown(() => store.dispose());

  WorkspaceCatalogItemFormController registrationOf(CatalogItemKindEnum? kind) {
    return WorkspaceCatalogItemFormController(
      repository,
      store: store,
      mode: CatalogItemFormModeEnum.creation,
      workspaceId: 'workspace-id',
      catalogItemId: null,
      kind: kind,
    );
  }

  Future<void> showForm(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Material(
          child: Form(key: store.formKey, child: const SizedBox()),
        ),
      ),
    );
  }

  test('given a registration address without a kind '
      'when init runs '
      'then the store fails with invalid route params', () async {
    await registrationOf(null).init();

    final state = store.state as WorkspaceCatalogItemFormStoreFailureState;
    expect(state.failure, isA<InvalidRouteParamsFailure>());
  });

  test('given an edition of an existing product '
      'when init runs '
      'then the form shows its kind and an editable price', () async {
    when(
      () => repository.findById('workspace-id', 'shampoo-id'),
    ).thenAnswer((_) async => const Result.success(shampoo));

    await WorkspaceCatalogItemFormController(
      repository,
      store: store,
      mode: CatalogItemFormModeEnum.edition,
      workspaceId: 'workspace-id',
      catalogItemId: 'shampoo-id',
      kind: null,
    ).init();

    expect(store.state, isA<WorkspaceCatalogItemFormStoreSuccessState>());
    expect(store.kind, CatalogItemKindEnum.product);
    expect(store.priceController.text, '45,50');
  });

  testWidgets('given a typed service '
      'when it is saved '
      'then its kind and price in cents are sent', (tester) async {
    var wasSaved = false;
    final controller = registrationOf(CatalogItemKindEnum.service);
    when(
      () => repository.create('workspace-id', any()),
    ).thenAnswer((_) async => const Result.success(shampoo));
    await controller.init();
    store
      ..nameController.text = 'Corte'
      ..priceController.text = '80,50';
    await showForm(tester);

    await controller.save(onSaved: () => wasSaved = true);

    final sentParams =
        verify(
              () => repository.create('workspace-id', captureAny()),
            ).captured.single
            as CatalogItemParams;
    expect(sentParams.kind, CatalogItemKindEnum.service);
    expect(sentParams.priceCents, 8050);
    expect(wasSaved, isTrue);
    expect(store.kind, CatalogItemKindEnum.service);
  });

  testWidgets('given a worker '
      'when a registration is saved '
      'then the form says why and keeps what was typed', (tester) async {
    var wasSaved = false;
    final controller = registrationOf(CatalogItemKindEnum.service);
    when(() => repository.create('workspace-id', any())).thenAnswer(
      (_) async => const Result.failure(WorkspaceAccessDeniedFailure()),
    );
    await controller.init();
    store
      ..nameController.text = 'Corte'
      ..priceController.text = '80';
    await showForm(tester);

    await controller.save(onSaved: () => wasSaved = true);

    expect(store.savingFailure, isA<WorkspaceAccessDeniedFailure>());
    expect(store.nameController.text, 'Corte');
    expect(wasSaved, isFalse);
  });
}
