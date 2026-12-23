import 'dart:convert';

import 'package:gestao_salao_server/src/domain/dto/entities/address_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/catalog_item_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/catalog_item_kind_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/client_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/invoice_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/invoice_event_kind_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/invoice_gateway_answer_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/invoice_status_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/legal_entity_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/tax_regime_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/params/invoice_issuing_params.dart';
import 'package:gestao_salao_server/src/domain/failures/invalid_invoice_params_failure.dart';
import 'package:gestao_salao_server/src/domain/failures/workspace_access_denied_failure.dart';
import 'package:gestao_salao_server/src/external/datasources/invoice_gateway_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_catalog_item_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_client_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_invoice_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_legal_entity_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_member_datasource.dart';
import 'package:gestao_salao_server/src/external/repositories/invoice_repository_impl.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class MockPostgresInvoiceDatasource extends Mock
    implements PostgresInvoiceDatasource {}

class MockInvoiceGatewayDatasource extends Mock
    implements InvoiceGatewayDatasource {}

class MockPostgresMemberDatasource extends Mock
    implements PostgresMemberDatasource {}

class MockPostgresLegalEntityDatasource extends Mock
    implements PostgresLegalEntityDatasource {}

class MockPostgresClientDatasource extends Mock
    implements PostgresClientDatasource {}

class MockPostgresCatalogItemDatasource extends Mock
    implements PostgresCatalogItemDatasource {}

void main() {
  const workspaceId = 'workspace-id';
  const legalEntity = LegalEntityEntity(
    id: 'legal-entity-id',
    cnpj: '11222333000181',
    legalName: 'Salão Bela Ltda',
    tradeName: 'Salão Bela',
    municipalRegistration: '12345',
    municipalityCode: '3550308',
    taxRegime: TaxRegimeEnum.simplesNacional,
    address: AddressEntity(
      postalCode: '01310100',
      street: 'Avenida Paulista',
      number: '1000',
      complement: '',
      district: 'Bela Vista',
      city: 'São Paulo',
      state: 'SP',
    ),
  );
  const client = ClientEntity(
    id: 'client-id',
    name: 'Ana Souza',
    cpf: '12345678909',
    email: 'ana@example.com',
    phone: '',
  );
  const haircut = CatalogItemEntity(
    id: 'haircut-id',
    kind: CatalogItemKindEnum.service,
    name: 'Corte feminino',
    description: 'Inclui lavagem',
    priceCents: 8000,
  );
  const shampoo = CatalogItemEntity(
    id: 'shampoo-id',
    kind: CatalogItemKindEnum.product,
    name: 'Shampoo',
    description: '',
    priceCents: 4500,
  );
  const haircutParams = InvoiceIssuingParams(
    legalEntityId: 'legal-entity-id',
    clientId: 'client-id',
    catalogItemId: 'haircut-id',
  );
  final savedInvoice = InvoiceEntity(
    id: 'invoice-id',
    series: '1',
    number: 7,
    status: InvoiceStatusEnum.issued,
    createdAt: DateTime.utc(2026, 12, 21),
    events: const [],
  );

  late MockPostgresInvoiceDatasource datasource;
  late MockInvoiceGatewayDatasource gatewayDatasource;
  late MockPostgresMemberDatasource memberDatasource;
  late InvoiceRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(InvoiceEventKindEnum.failed);
    registerFallbackValue(<String, dynamic>{});
  });

  setUp(() {
    datasource = MockPostgresInvoiceDatasource();
    gatewayDatasource = MockInvoiceGatewayDatasource();
    memberDatasource = MockPostgresMemberDatasource();
    final legalEntityDatasource = MockPostgresLegalEntityDatasource();
    final clientDatasource = MockPostgresClientDatasource();
    final catalogItemDatasource = MockPostgresCatalogItemDatasource();
    repository = InvoiceRepositoryImpl(
      datasource,
      gatewayDatasource,
      memberDatasource,
      legalEntityDatasource,
      clientDatasource,
      catalogItemDatasource,
    );

    when(
      () => memberDatasource.canManageMembers(workspaceId, userId: 'admin-id'),
    ).thenAnswer((_) async => true);
    when(
      () => memberDatasource.canManageMembers(workspaceId, userId: 'worker-id'),
    ).thenAnswer((_) async => false);
    when(
      () => legalEntityDatasource.findByWorkspace(workspaceId),
    ).thenAnswer((_) async => [legalEntity]);
    when(
      () => clientDatasource.findByWorkspace(workspaceId),
    ).thenAnswer((_) async => [client]);
    when(
      () => catalogItemDatasource.findByWorkspace(workspaceId),
    ).thenAnswer((_) async => [haircut, shampoo]);
    when(
      () => datasource.findNextNumber('legal-entity-id', '1'),
    ).thenAnswer((_) async => 7);
    when(
      () => datasource.insertWithFirstEvent(
        workspaceId: any(named: 'workspaceId'),
        legalEntityId: any(named: 'legalEntityId'),
        series: any(named: 'series'),
        number: any(named: 'number'),
        createdByUserId: any(named: 'createdByUserId'),
        kind: any(named: 'kind'),
        invoiceData: any(named: 'invoiceData'),
        requestBody: any(named: 'requestBody'),
      ),
    ).thenAnswer((_) async => 'invoice-id');
    when(
      () => datasource.appendEvent(
        workspaceId: any(named: 'workspaceId'),
        invoiceId: any(named: 'invoiceId'),
        createdByUserId: any(named: 'createdByUserId'),
        kind: any(named: 'kind'),
        invoiceData: any(named: 'invoiceData'),
        requestBody: any(named: 'requestBody'),
        responseBody: any(named: 'responseBody'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => datasource.appendIssuedEvent(
        workspaceId: any(named: 'workspaceId'),
        invoiceId: any(named: 'invoiceId'),
        createdByUserId: any(named: 'createdByUserId'),
        invoiceData: any(named: 'invoiceData'),
        responseBody: any(named: 'responseBody'),
        amountCents: any(named: 'amountCents'),
        description: any(named: 'description'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => datasource.findById(workspaceId, 'invoice-id'),
    ).thenAnswer((_) async => savedInvoice);
  });

  void answerFromGateway(int statusCode, Map<String, dynamic> body) {
    when(() => gatewayDatasource.issueNfse(any())).thenAnswer(
      (_) async => InvoiceGatewayAnswerEntity(
        statusCode: statusCode,
        requestBody: '{}',
        responseBody: jsonEncode(body),
      ),
    );
  }

  ({InvoiceEventKindEnum kind, Map<String, dynamic> invoiceData})
  appendedEvent() {
    final captured = verify(
      () => datasource.appendEvent(
        workspaceId: workspaceId,
        invoiceId: 'invoice-id',
        createdByUserId: 'admin-id',
        kind: captureAny(named: 'kind'),
        invoiceData: captureAny(named: 'invoiceData'),
        requestBody: null,
        responseBody: any(named: 'responseBody'),
      ),
    ).captured;

    return (
      kind: captured[0] as InvoiceEventKindEnum,
      invoiceData: captured[1] as Map<String, dynamic>,
    );
  }

  test('given an admin and a service '
      'when an invoice is issued '
      'then the first event copies the records and the DPS sent', () async {
    answerFromGateway(201, {
      'nfse': {'accessKey': 'key'},
    });

    await repository.issue(
      workspaceId,
      haircutParams,
      requestedByUserId: 'admin-id',
    );

    final captured = verify(
      () => datasource.insertWithFirstEvent(
        workspaceId: workspaceId,
        legalEntityId: 'legal-entity-id',
        series: '1',
        number: 7,
        createdByUserId: 'admin-id',
        kind: InvoiceEventKindEnum.issueRequested,
        invoiceData: captureAny(named: 'invoiceData'),
        requestBody: captureAny(named: 'requestBody'),
      ),
    ).captured;
    final invoiceData = captured[0] as Map<String, dynamic>;
    final dps = jsonDecode(captured[1] as String) as Map<String, dynamic>;
    expect(invoiceData['taker'], containsPair('cpf', '12345678909'));
    expect(invoiceData['totalCents'], 8000);
    expect(dps['number'], 7);
    expect(dps['provider'], {
      'cnpj': '11222333000181',
      'municipalRegistration': '12345',
      'simplesNacionalStatus': 'microOrSmallBusiness',
    });
    expect(
      dps['service'],
      containsPair('description', 'Corte feminino - Inclui lavagem'),
    );
  });

  test(
    'given the authority issues it '
    'when an invoice is issued '
    'then the issued event keeps the NFS-e and records the money in',
    () async {
      answerFromGateway(201, {
        'nfse': {'accessKey': 'key'},
      });

      await repository.issue(
        workspaceId,
        haircutParams,
        requestedByUserId: 'admin-id',
      );

      final captured = verify(
        () => datasource.appendIssuedEvent(
          workspaceId: workspaceId,
          invoiceId: 'invoice-id',
          createdByUserId: 'admin-id',
          invoiceData: captureAny(named: 'invoiceData'),
          responseBody: any(named: 'responseBody'),
          amountCents: 8000,
          description: captureAny(named: 'description'),
        ),
      ).captured;
      final invoiceData = captured[0] as Map<String, dynamic>;
      expect(invoiceData['nfse'], {'accessKey': 'key'});
      expect(captured[1], 'Corte feminino');
      verifyNever(
        () => datasource.appendEvent(
          workspaceId: any(named: 'workspaceId'),
          invoiceId: any(named: 'invoiceId'),
          createdByUserId: any(named: 'createdByUserId'),
          kind: any(named: 'kind'),
          invoiceData: any(named: 'invoiceData'),
          requestBody: any(named: 'requestBody'),
          responseBody: any(named: 'responseBody'),
        ),
      );
    },
  );

  test('given the authority rejects it '
      'when an invoice is issued '
      'then a rejected event keeps its errors', () async {
    answerFromGateway(422, {
      'errors': [
        {'code': 'FAKE-002'},
      ],
    });

    await repository.issue(
      workspaceId,
      haircutParams,
      requestedByUserId: 'admin-id',
    );

    final event = appendedEvent();
    expect(event.kind, InvoiceEventKindEnum.rejected);
    expect(event.invoiceData['errors'], [
      {'code': 'FAKE-002'},
    ]);
  });

  test(
    'given the gateway cannot be reached '
    'when an invoice is issued '
    'then a failed event says why and the invoice still comes back',
    () async {
      when(
        () => gatewayDatasource.issueNfse(any()),
      ).thenThrow(http.ClientException('Connection refused'));

      final result = await repository.issue(
        workspaceId,
        haircutParams,
        requestedByUserId: 'admin-id',
      );

      final event = appendedEvent();
      expect(result.success, savedInvoice);
      expect(event.kind, InvoiceEventKindEnum.failed);
      expect(
        (event.invoiceData['failure'] as Map<String, dynamic>)['reason'],
        contains('Connection refused'),
      );
    },
  );

  test('given a product '
      'when an invoice is issued '
      'then it fails before anything is saved', () async {
    final result = await repository.issue(
      workspaceId,
      const InvoiceIssuingParams(
        legalEntityId: 'legal-entity-id',
        clientId: 'client-id',
        catalogItemId: 'shampoo-id',
      ),
      requestedByUserId: 'admin-id',
    );

    expect(result.failure, isA<InvalidInvoiceParamsFailure>());
    verifyNever(() => gatewayDatasource.issueNfse(any()));
  });

  test('given a worker '
      'when they list invoices '
      'then they are denied', () async {
    final result = await repository.findByWorkspace(
      workspaceId,
      requestedByUserId: 'worker-id',
    );

    expect(result.failure, isA<WorkspaceAccessDeniedFailure>());
  });
}
