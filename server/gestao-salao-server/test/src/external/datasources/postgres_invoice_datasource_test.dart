@Tags(['postgres'])
library;

import 'package:gestao_salao_server/src/domain/dto/entities/address_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/invoice_event_kind_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/invoice_status_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/tax_regime_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/verified_token_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/params/create_workspace_params.dart';
import 'package:gestao_salao_server/src/domain/dto/params/legal_entity_params.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_change_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_invoice_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_legal_entity_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_user_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_workspace_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_member_datasource.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

import '../../../postgres_test_database.dart';

void main() {
  final testDatabase = PostgresTestDatabase(
    schemaName: 'test_invoice_datasource',
  );
  late Pool<void> database;
  late PostgresInvoiceDatasource datasource;
  late String userId;
  late String workspaceId;
  late String legalEntityId;

  const invoiceData = {
    'taker': {'name': 'Ana'},
    'items': [
      {'name': 'Corte'},
    ],
    'totalCents': 12000,
  };

  Future<String> issueRequested({int number = 1}) {
    return datasource.insertWithFirstEvent(
      workspaceId: workspaceId,
      legalEntityId: legalEntityId,
      series: '1',
      number: number,
      createdByUserId: userId,
      kind: InvoiceEventKindEnum.issueRequested,
      invoiceData: invoiceData,
      requestBody: '{"dps":{}}',
    );
  }

  setUp(() async {
    database = await testDatabase.open();
    datasource = PostgresInvoiceDatasource(database);
    userId = (await PostgresUserDatasource(database).saveSignIn(
      const VerifiedTokenEntity(firebaseUid: 'owner-uid', email: 'o@x.com'),
    )).id;
    workspaceId =
        (await PostgresWorkspaceDatasource(
              database,
              PostgresMemberDatasource(
                database,
                const PostgresChangeDatasource(),
              ),
              const PostgresChangeDatasource(),
            ).createWithOwner(
              const CreateWorkspaceParams(name: 'Downtown', address: ''),
              ownerUserId: userId,
            ))
            .id;
    legalEntityId =
        (await PostgresLegalEntityDatasource(
              database,
              const PostgresChangeDatasource(),
            ).insert(
              workspaceId,
              const LegalEntityParams(
                cnpj: '12ABC34501DE35',
                legalName: 'Salão Ana LTDA',
                tradeName: '',
                municipalRegistration: '',
                municipalityCode: '3550308',
                taxRegime: TaxRegimeEnum.mei,
                address: AddressEntity(
                  postalCode: '01001000',
                  street: 'Praça da Sé',
                  number: '1',
                  complement: '',
                  district: 'Sé',
                  city: 'São Paulo',
                  state: 'SP',
                ),
              ),
              changedByUserId: userId,
            ))
            .id;
  });

  tearDown(() async {
    await testDatabase.close();
  });

  test('given an invoice requested and then rejected '
      'when it is read '
      'then its events are in order and its status is rejected', () async {
    final invoiceId = await issueRequested();
    await datasource.appendEvent(
      workspaceId: workspaceId,
      invoiceId: invoiceId,
      createdByUserId: userId,
      kind: InvoiceEventKindEnum.rejected,
      invoiceData: invoiceData,
      requestBody: '{"dps":{}}',
      responseBody: '{"errors":[]}',
    );

    final invoice = await datasource.findById(workspaceId, invoiceId);
    final summary = (await datasource.findByWorkspace(workspaceId)).single;

    expect(invoice?.events.map((event) => event.kind), [
      InvoiceEventKindEnum.issueRequested,
      InvoiceEventKindEnum.rejected,
    ]);
    expect(invoice?.events.map((event) => event.sequence), [1, 2]);
    expect(invoice?.events.first.createdByEmail, 'o@x.com');
    expect(summary.status, InvoiceStatusEnum.rejected);
    expect(summary.takerName, 'Ana');
    expect(summary.totalCents, 12000);
  });

  test('given an invoice requested '
      'when it is issued '
      'then the issued event and a record of the money in are saved', () async {
    final invoiceId = await issueRequested();

    await datasource.appendIssuedEvent(
      workspaceId: workspaceId,
      invoiceId: invoiceId,
      createdByUserId: userId,
      invoiceData: invoiceData,
      responseBody: '{"nfse":{}}',
      amountCents: 12000,
      description: 'Corte',
    );

    final invoice = await datasource.findById(workspaceId, invoiceId);
    final records = await database.execute(
      '''
        select fn_records.invoice_id::text, fn_record_directions.code,
          fn_records.amount_cents, fn_records.description
        from fn_records
        join fn_record_directions
          on fn_record_directions.id = fn_records.direction_id
      ''',
    );
    expect(invoice?.events.last.kind, InvoiceEventKindEnum.issued);
    expect(records.single, [invoiceId, 'incoming', 12000, 'Corte']);
  });

  test('given invoices numbered 1 and 2 '
      'when the next number is asked '
      'then it is 3', () async {
    await issueRequested();
    await issueRequested(number: 2);

    expect(await datasource.findNextNumber(legalEntityId, '1'), 3);
  });

  test('given a number already used '
      'when another invoice takes it '
      'then the database refuses it', () async {
    await issueRequested();

    await expectLater(issueRequested(), throwsA(isA<ServerException>()));
  });

  test('given an invoice event '
      'when it is changed or deleted '
      'then the database refuses it', () async {
    await issueRequested();

    await expectLater(
      database.execute("update fn_invoice_events set data = '{}'"),
      throwsA(isA<ServerException>()),
    );
    await expectLater(
      database.execute('delete from fn_invoice_events'),
      throwsA(isA<ServerException>()),
    );
  });

  test('given a workspace with an invoice '
      'when it is checked '
      'then it has invoices', () async {
    expect(await datasource.existsInWorkspace(workspaceId), isFalse);

    await issueRequested();

    expect(await datasource.existsInWorkspace(workspaceId), isTrue);
  });
}
