@Tags(['postgres'])
library;

import 'package:gestao_salao_server/src/domain/dto/entities/address_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/financial_record_direction_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/invoice_event_kind_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/tax_regime_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/verified_token_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/params/create_workspace_params.dart';
import 'package:gestao_salao_server/src/domain/dto/params/financial_record_params.dart';
import 'package:gestao_salao_server/src/domain/dto/params/legal_entity_params.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_change_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_financial_record_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_invoice_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_legal_entity_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_member_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_user_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_workspace_datasource.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

import '../../../postgres_test_database.dart';

void main() {
  final testDatabase = PostgresTestDatabase(
    schemaName: 'test_financial_record_datasource',
  );
  const changes = PostgresChangeDatasource();
  late Pool<void> database;
  late PostgresFinancialRecordDatasource datasource;
  late String userId;
  late String workspaceId;

  setUp(() async {
    database = await testDatabase.open();
    datasource = PostgresFinancialRecordDatasource(database);
    userId = (await PostgresUserDatasource(database).saveSignIn(
      const VerifiedTokenEntity(firebaseUid: 'owner-uid', email: 'o@x.com'),
    )).id;
    workspaceId =
        (await PostgresWorkspaceDatasource(
              database,
              PostgresMemberDatasource(database, changes),
              changes,
            ).createWithOwner(
              const CreateWorkspaceParams(name: 'Downtown', address: ''),
              ownerUserId: userId,
            ))
            .id;
  });

  tearDown(() async {
    await testDatabase.close();
  });

  test(
    'given rent paid by hand '
    'when it is recorded '
    'then it comes back going out, with who recorded it and no invoice',
    () async {
      final saved = await datasource.insert(
        workspaceId,
        const FinancialRecordParams(
          direction: FinancialRecordDirectionEnum.outgoing,
          amountCents: 250000,
          description: 'Aluguel',
        ),
        createdByUserId: userId,
      );

      expect(saved.direction, FinancialRecordDirectionEnum.outgoing);
      expect(saved.amountCents, 250000);
      expect(saved.createdByEmail, 'o@x.com');
      expect(saved.invoiceNumber, isEmpty);
    },
  );

  test('given an issued invoice '
      'when the records are listed '
      'then its record shows the invoice series and number', () async {
    final legalEntityId =
        (await PostgresLegalEntityDatasource(database, changes).insert(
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
        )).id;
    final invoices = PostgresInvoiceDatasource(database);
    final invoiceId = await invoices.insertWithFirstEvent(
      workspaceId: workspaceId,
      legalEntityId: legalEntityId,
      series: '1',
      number: 7,
      createdByUserId: userId,
      kind: InvoiceEventKindEnum.issueRequested,
      invoiceData: const {},
      requestBody: null,
    );
    await invoices.appendIssuedEvent(
      workspaceId: workspaceId,
      invoiceId: invoiceId,
      createdByUserId: userId,
      invoiceData: const {},
      responseBody: null,
      amountCents: 8000,
      description: 'Corte',
    );

    final records = await datasource.findByWorkspace(workspaceId);

    expect(records.single.invoiceId, invoiceId);
    expect(records.single.invoiceNumber, '1-7');
    expect(records.single.direction, FinancialRecordDirectionEnum.incoming);
  });
}
