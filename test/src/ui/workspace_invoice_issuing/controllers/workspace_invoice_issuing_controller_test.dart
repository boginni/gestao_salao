import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart' hide TestFailure;
import 'package:gestao_salao/src/domain/dto/entities/catalog_item_entity.dart';
import 'package:gestao_salao/src/domain/dto/entities/catalog_item_kind_enum.dart';
import 'package:gestao_salao/src/domain/dto/entities/client_entity.dart';
import 'package:gestao_salao/src/domain/dto/entities/invoice_entity.dart';
import 'package:gestao_salao/src/domain/dto/entities/invoice_status_enum.dart';
import 'package:gestao_salao/src/domain/dto/params/invoice_issuing_params.dart';
import 'package:gestao_salao/src/domain/failures/invalid_invoice_params_failure.dart';
import 'package:gestao_salao/src/domain/repositories/catalog_item_repository.dart';
import 'package:gestao_salao/src/domain/repositories/client_repository.dart';
import 'package:gestao_salao/src/domain/repositories/invoice_repository.dart';
import 'package:gestao_salao/src/domain/repositories/legal_entity_repository.dart';
import 'package:gestao_salao/src/ui/workspace_invoice_issuing/controllers/workspace_invoice_issuing_controller.dart';
import 'package:gestao_salao/src/ui/workspace_invoice_issuing/controllers/workspace_invoice_issuing_store.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../legal_entity_testing.dart';

class MockInvoiceRepository extends Mock implements InvoiceRepository {}

class MockLegalEntityRepository extends Mock implements LegalEntityRepository {}

class MockClientRepository extends Mock implements ClientRepository {}

class MockCatalogItemRepository extends Mock implements CatalogItemRepository {}

void main() {
  const client = ClientEntity(
    id: 'client-id',
    name: 'Ana Souza',
    cpf: '12345678909',
    email: '',
    phone: '',
  );
  const haircut = CatalogItemEntity(
    id: 'haircut-id',
    kind: CatalogItemKindEnum.service,
    name: 'Corte',
    description: '',
    priceCents: 8000,
  );
  final issuedInvoice = InvoiceEntity(
    id: 'invoice-id',
    series: '1',
    number: 1,
    status: InvoiceStatusEnum.issued,
    createdAt: DateTime.utc(2026, 12, 21),
    events: const [],
  );

  late MockInvoiceRepository invoices;
  late WorkspaceInvoiceIssuingStore store;
  late WorkspaceInvoiceIssuingController controller;

  setUpAll(() {
    registerFallbackValue(
      const InvoiceIssuingParams(
        legalEntityId: '',
        clientId: '',
        catalogItemId: '',
      ),
    );
  });

  setUp(() {
    invoices = MockInvoiceRepository();
    final legalEntities = MockLegalEntityRepository();
    final clients = MockClientRepository();
    final catalogItems = MockCatalogItemRepository();
    store = WorkspaceInvoiceIssuingStore();
    controller = WorkspaceInvoiceIssuingController(
      invoices,
      legalEntities,
      clients,
      catalogItems,
      store: store,
      workspaceId: 'workspace-id',
    );

    when(
      () => legalEntities.findByWorkspace('workspace-id'),
    ).thenAnswer((_) async => const Result.success([testLegalEntity]));
    when(
      () => clients.findByWorkspace('workspace-id'),
    ).thenAnswer((_) async => const Result.success([client]));
    when(
      () => catalogItems.findByWorkspace(
        'workspace-id',
        kind: CatalogItemKindEnum.service,
      ),
    ).thenAnswer((_) async => const Result.success([haircut]));
  });

  tearDown(() => store.dispose());

  Future<void> showForm(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Material(
          child: Form(key: store.formKey, child: const SizedBox()),
        ),
      ),
    );
  }

  test('given a single legal entity '
      'when init runs '
      'then it is already chosen and the rest is not', () async {
    await controller.init();

    expect(store.state, isA<WorkspaceInvoiceIssuingStoreSuccessState>());
    expect(store.legalEntityId, 'legal-entity-id');
    expect(store.clientId, isNull);
  });

  test('given a choice that is no longer offered '
      'when init runs again '
      'then it is cleared', () async {
    store.clientId = 'deleted-client-id';

    await controller.init();

    expect(store.clientId, isNull);
  });

  testWidgets('given every choice made '
      'when the invoice is issued '
      'then the ids are sent and its page opens', (tester) async {
    String? openedInvoiceId;
    when(
      () => invoices.issue('workspace-id', any()),
    ).thenAnswer((_) async => Result.success(issuedInvoice));
    await controller.init();
    store
      ..clientId = 'client-id'
      ..serviceId = 'haircut-id';
    await showForm(tester);

    await controller.issue(
      onIssued: (invoiceId) => openedInvoiceId = invoiceId,
    );

    final sentParams =
        verify(
              () => invoices.issue('workspace-id', captureAny()),
            ).captured.single
            as InvoiceIssuingParams;
    expect(sentParams.legalEntityId, 'legal-entity-id');
    expect(sentParams.catalogItemId, 'haircut-id');
    expect(openedInvoiceId, 'invoice-id');
    expect(store.clientId, isNull);
  });

  testWidgets('given the server refuses the choices '
      'when the invoice is issued '
      'then the form says so and keeps them', (tester) async {
    var wasOpened = false;
    when(() => invoices.issue('workspace-id', any())).thenAnswer(
      (_) async => const Result.failure(InvalidInvoiceParamsFailure()),
    );
    await controller.init();
    store
      ..clientId = 'client-id'
      ..serviceId = 'haircut-id';
    await showForm(tester);

    await controller.issue(onIssued: (invoiceId) => wasOpened = true);

    expect(store.issuingFailure, isA<InvalidInvoiceParamsFailure>());
    expect(store.serviceId, 'haircut-id');
    expect(wasOpened, isFalse);
  });
}
