@Tags(['postgres'])
library;

import 'package:gestao_salao_server/src/domain/dto/entities/address_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/tax_regime_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/verified_token_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/params/client_params.dart';
import 'package:gestao_salao_server/src/domain/dto/params/create_workspace_params.dart';
import 'package:gestao_salao_server/src/domain/dto/params/legal_entity_params.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_change_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_client_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_legal_entity_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_user_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_workspace_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_member_datasource.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

import '../../../postgres_test_database.dart';

void main() {
  final testDatabase = PostgresTestDatabase(
    schemaName: 'test_legal_entity_datasource',
  );
  late Pool<void> database;
  late PostgresLegalEntityDatasource datasource;
  late String userId;
  late String workspaceId;

  const saoPaulo = AddressEntity(
    postalCode: '01001000',
    street: 'Praça da Sé',
    number: '1',
    complement: '',
    district: 'Sé',
    city: 'São Paulo',
    state: 'SP',
  );
  const rio = AddressEntity(
    postalCode: '20040002',
    street: 'Rua da Assembleia',
    number: '10',
    complement: 'sala 2',
    district: 'Centro',
    city: 'Rio de Janeiro',
    state: 'RJ',
  );

  LegalEntityParams paramsWith({
    String legalName = 'Salão Ana LTDA',
    TaxRegimeEnum taxRegime = TaxRegimeEnum.mei,
    AddressEntity address = saoPaulo,
  }) {
    return LegalEntityParams(
      cnpj: '12ABC34501DE35',
      legalName: legalName,
      tradeName: '',
      municipalRegistration: '',
      municipalityCode: '3550308',
      taxRegime: taxRegime,
      address: address,
    );
  }

  setUp(() async {
    database = await testDatabase.open();
    datasource = PostgresLegalEntityDatasource(
      database,
      const PostgresChangeDatasource(),
    );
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
  });

  tearDown(() async {
    await testDatabase.close();
  });

  test('given a new PJ '
      'when it is saved '
      'then it is listed with its address and tax regime', () async {
    await datasource.insert(
      workspaceId,
      paramsWith(),
      changedByUserId: userId,
    );

    final legalEntity = (await datasource.findByWorkspace(workspaceId)).single;

    expect(legalEntity.cnpj, '12ABC34501DE35');
    expect(legalEntity.taxRegime, TaxRegimeEnum.mei);
    expect(legalEntity.address.city, 'São Paulo');
  });

  test('given a PJ '
      'when its name, tax regime and address change '
      'then the list shows the new ones', () async {
    final legalEntity = await datasource.insert(
      workspaceId,
      paramsWith(),
      changedByUserId: userId,
    );

    await datasource.update(
      workspaceId,
      legalEntity.id,
      paramsWith(
        legalName: 'Salão Ana Beleza LTDA',
        taxRegime: TaxRegimeEnum.simplesNacional,
        address: rio,
      ),
      changedByUserId: userId,
    );

    final listed = (await datasource.findByWorkspace(workspaceId)).single;
    final addressRows = await database.execute('select id from br_addresses');
    expect(listed.legalName, 'Salão Ana Beleza LTDA');
    expect(listed.taxRegime, TaxRegimeEnum.simplesNacional);
    expect(listed.address.complement, 'sala 2');
    expect(addressRows, hasLength(1));
  });

  test('given a PJ '
      'when its CNPJ is checked '
      'then it is taken, except for the PJ itself', () async {
    final legalEntity = await datasource.insert(
      workspaceId,
      paramsWith(),
      changedByUserId: userId,
    );

    final isTaken = await datasource.isCnpjTaken(workspaceId, '12ABC34501DE35');
    final isTakenByAnother = await datasource.isCnpjTaken(
      workspaceId,
      '12ABC34501DE35',
      exceptLegalEntityId: legalEntity.id,
    );

    expect(isTaken, isTrue);
    expect(isTakenByAnother, isFalse);
  });

  test('given a client '
      'when its id is looked up as a PJ '
      'then no PJ is found', () async {
    final client =
        await PostgresClientDatasource(
          database,
          const PostgresChangeDatasource(),
        ).insert(
          workspaceId,
          const ClientParams(name: 'Ana', cpf: '', email: '', phone: ''),
          changedByUserId: userId,
        );

    expect(await datasource.exists(workspaceId, client.id), isFalse);
  });

  test('given a client '
      'when PJ details are saved under its person id '
      'then the database refuses it', () async {
    final client =
        await PostgresClientDatasource(
          database,
          const PostgresChangeDatasource(),
        ).insert(
          workspaceId,
          const ClientParams(name: 'Ana', cpf: '', email: '', phone: ''),
          changedByUserId: userId,
        );

    final insertingLegalDetails = database.execute(
      Sql.named('''
        insert into br_legal_entities (
          person_id, workspace_id, cnpj, legal_name, tax_regime_id
        )
        values (@personId::uuid, @workspaceId::uuid, '12ABC34501DE35', 'X', 1)
      '''),
      parameters: {'personId': client.id, 'workspaceId': workspaceId},
    );

    await expectLater(insertingLegalDetails, throwsA(isA<ServerException>()));
  });

  test('given a PJ created and edited '
      'when its history is read '
      'then both copies are there', () async {
    final legalEntity = await datasource.insert(
      workspaceId,
      paramsWith(),
      changedByUserId: userId,
    );
    await datasource.update(
      workspaceId,
      legalEntity.id,
      paramsWith(taxRegime: TaxRegimeEnum.lucroPresumido, address: rio),
      changedByUserId: userId,
    );

    final rows = await database.execute(
      Sql.named('''
        select data from au_changes
        where record_id = @legalEntityId::uuid
        order by changed_at
      '''),
      parameters: {'legalEntityId': legalEntity.id},
    );
    final copies = rows
        .map((row) => row.first! as Map<String, dynamic>)
        .toList();

    expect(copies.map((copy) => copy['taxRegime']), ['mei', 'lucroPresumido']);
    expect(copies.last['address']['city'], 'Rio de Janeiro');
  });
}
