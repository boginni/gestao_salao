@Tags(['postgres'])
library;

import 'package:gestao_salao_server/src/domain/dto/entities/address_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/catalog_item_kind_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/tax_regime_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/verified_token_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/params/catalog_item_params.dart';
import 'package:gestao_salao_server/src/domain/dto/params/client_params.dart';
import 'package:gestao_salao_server/src/domain/dto/params/create_workspace_params.dart';
import 'package:gestao_salao_server/src/domain/dto/params/legal_entity_params.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_catalog_item_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_change_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_client_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_legal_entity_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_member_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_user_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_workspace_datasource.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

import '../postgres_test_database.dart';

/// Rules the schema enforces on its own, for tables no datasource uses yet.
void main() {
  final testDatabase = PostgresTestDatabase(schemaName: 'test_schema_rules');
  const changes = PostgresChangeDatasource();
  late Pool<void> database;
  late String userId;
  late String workspaceId;
  late String otherWorkspaceId;

  Future<String> createWorkspace(String name) async {
    final workspace =
        await PostgresWorkspaceDatasource(
          database,
          PostgresMemberDatasource(database, changes),
          changes,
        ).createWithOwner(
          CreateWorkspaceParams(name: name, address: ''),
          ownerUserId: userId,
        );

    return workspace.id;
  }

  Future<String> createItem(CatalogItemKindEnum kind) async {
    final catalogItem =
        await PostgresCatalogItemDatasource(
          database,
          changes,
        ).insert(
          workspaceId,
          CatalogItemParams(
            kind: kind,
            name: kind.name,
            description: '',
            priceCents: 1000,
          ),
          changedByUserId: userId,
        );

    return catalogItem.id;
  }

  Future<Result> moveStock(String itemId) {
    return database.execute(
      Sql.named('''
        insert into ctl_stock_movements (
          workspace_id, item_id, direction_id, quantity, created_by_user_id
        )
        values (@workspaceId::uuid, @itemId::uuid, 1, 10, @userId::uuid)
      '''),
      parameters: {
        'workspaceId': workspaceId,
        'itemId': itemId,
        'userId': userId,
      },
    );
  }

  Future<String> createLegalEntity(String inWorkspaceId) async {
    final legalEntity =
        await PostgresLegalEntityDatasource(
          database,
          changes,
        ).insert(
          inWorkspaceId,
          const LegalEntityParams(
            cnpj: '12ABC34501DE35',
            legalName: 'Bia Lima MEI',
            tradeName: '',
            municipalRegistration: '',
            municipalityCode: '',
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
        );

    return legalEntity.id;
  }

  Future<String> createClient() async {
    final client = await PostgresClientDatasource(database, changes).insert(
      workspaceId,
      const ClientParams(
        name: 'Ana',
        cpf: '12345678909',
        email: 'ana@x.com',
        phone: '',
      ),
      changedByUserId: userId,
    );

    return client.id;
  }

  setUp(() async {
    database = await testDatabase.open();
    userId = (await PostgresUserDatasource(database).saveSignIn(
      const VerifiedTokenEntity(firebaseUid: 'owner-uid', email: 'o@x.com'),
    )).id;
    workspaceId = await createWorkspace('Downtown');
    otherWorkspaceId = await createWorkspace('Beach');
  });

  tearDown(() async {
    await testDatabase.close();
  });

  group('stock movements', () {
    test('given a product '
        'when stock comes in '
        'then it is saved', () async {
      final productId = await createItem(CatalogItemKindEnum.product);

      await moveStock(productId);

      final rows = await database.execute(
        'select quantity from ctl_stock_movements',
      );
      expect(rows.single.first, 10);
    });

    test('given a service '
        'when stock moves '
        'then the database refuses it', () async {
      final serviceId = await createItem(CatalogItemKindEnum.service);

      await expectLater(
        moveStock(serviceId),
        throwsA(isA<ServerException>()),
      );
    });

    test('given a product with movements '
        'when it is turned into a service or deleted '
        'then the database refuses both', () async {
      final productId = await createItem(CatalogItemKindEnum.product);
      await moveStock(productId);

      await expectLater(
        database.execute(
          Sql.named(
            'update ctl_items set item_type_id = 1 where id = @id::uuid',
          ),
          parameters: {'id': productId},
        ),
        throwsA(isA<ServerException>()),
      );
      await expectLater(
        database.execute(
          Sql.named('delete from ctl_items where id = @id::uuid'),
          parameters: {'id': productId},
        ),
        throwsA(isA<ServerException>()),
      );
    });
  });

  group('financial records', () {
    Future<String> createInvoice(String inWorkspaceId) async {
      final legalEntityId = await createLegalEntity(inWorkspaceId);
      final rows = await database.execute(
        Sql.named('''
          insert into fn_invoices (workspace_id, legal_entity_id, series, number)
          values (@workspaceId::uuid, @legalEntityId::uuid, '1', 1)
          returning id
        '''),
        parameters: {
          'workspaceId': inWorkspaceId,
          'legalEntityId': legalEntityId,
        },
      );

      return rows.single.first.toString();
    }

    Future<Result> createRecord({
      String? invoiceId,
      int amountCents = 12000,
    }) {
      return database.execute(
        Sql.named('''
          insert into fn_records (
            workspace_id, invoice_id, direction_id, amount_cents,
            created_by_user_id
          )
          values (
            @workspaceId::uuid, @invoiceId::uuid, 1, @amountCents,
            @userId::uuid
          )
        '''),
        parameters: {
          'workspaceId': workspaceId,
          'invoiceId': invoiceId,
          'amountCents': amountCents,
          'userId': userId,
        },
      );
    }

    test('given an invoice of the workspace '
        'when a record points to it '
        'then it is saved', () async {
      final invoiceId = await createInvoice(workspaceId);

      await createRecord(invoiceId: invoiceId);

      final rows = await database.execute(
        'select invoice_id::text from fn_records',
      );
      expect(rows.single.first, invoiceId);
    });

    test('given an invoice that already has a record '
        'when a second record points to it '
        'then the database refuses it', () async {
      final invoiceId = await createInvoice(workspaceId);
      await createRecord(invoiceId: invoiceId);

      await expectLater(
        createRecord(invoiceId: invoiceId),
        throwsA(isA<ServerException>()),
      );
    });

    test('given an invoice of another workspace '
        'when a record points to it '
        'then the database refuses it', () async {
      final invoiceId = await createInvoice(otherWorkspaceId);

      await expectLater(
        createRecord(invoiceId: invoiceId),
        throwsA(isA<ServerException>()),
      );
    });

    test('given a negative amount '
        'when a record is saved '
        'then the database refuses it', () async {
      await expectLater(
        createRecord(amountCents: -1),
        throwsA(isA<ServerException>()),
      );
    });
  });

  group('item prices and locations', () {
    Future<String> createLocation(String inWorkspaceId) async {
      final rows = await database.execute(
        Sql.named('''
          insert into ws_locations (
            workspace_id, name, postal_code, street, street_number,
            district, city, state
          )
          values (
            @workspaceId::uuid, 'Centro', '01001000', 'Praça da Sé', '1',
            'Sé', 'São Paulo', 'SP'
          )
          returning id
        '''),
        parameters: {'workspaceId': inWorkspaceId},
      );

      return rows.single.first.toString();
    }

    test('given an item without a default price '
        'when its transaction commits '
        'then the database refuses it', () async {
      await expectLater(
        database.execute(
          Sql.named('''
            insert into ctl_items (workspace_id, item_type_id, name)
            values (@workspaceId::uuid, 1, 'Corte')
          '''),
          parameters: {'workspaceId': workspaceId},
        ),
        throwsA(isA<ServerException>()),
      );
    });

    test('given an item and a client '
        'when a location of the workspace offers and serves them '
        'then both are saved', () async {
      final locationId = await createLocation(workspaceId);
      final itemId = await createItem(CatalogItemKindEnum.service);
      final clientId = await createClient();

      await database.execute(
        Sql.named('''
          insert into ws_location_n_items (location_id, item_id, workspace_id)
          values (@locationId::uuid, @itemId::uuid, @workspaceId::uuid)
        '''),
        parameters: {
          'locationId': locationId,
          'itemId': itemId,
          'workspaceId': workspaceId,
        },
      );
      await database.execute(
        Sql.named('''
          insert into ws_location_n_clients (
            location_id, client_person_id, workspace_id
          )
          values (@locationId::uuid, @clientId::uuid, @workspaceId::uuid)
        '''),
        parameters: {
          'locationId': locationId,
          'clientId': clientId,
          'workspaceId': workspaceId,
        },
      );

      final rows = await database.execute(
        '''
          select
            (select count(*) from ws_location_n_items),
            (select count(*) from ws_location_n_clients)
        ''',
      );
      expect(rows.single, [1, 1]);
    });

    test('given a location of another workspace '
        'when it is said to offer an item '
        'then the database refuses it', () async {
      final otherLocationId = await createLocation(otherWorkspaceId);
      final itemId = await createItem(CatalogItemKindEnum.service);

      await expectLater(
        database.execute(
          Sql.named('''
            insert into ws_location_n_items (location_id, item_id, workspace_id)
            values (@locationId::uuid, @itemId::uuid, @workspaceId::uuid)
          '''),
          parameters: {
            'locationId': otherLocationId,
            'itemId': itemId,
            'workspaceId': workspaceId,
          },
        ),
        throwsA(isA<ServerException>()),
      );
    });
  });

  group('alerts and professionals', () {
    test('given an alert for nobody '
        'when it is saved '
        'then the database refuses it', () async {
      await expectLater(
        database.execute(
          Sql.named('''
            insert into sys_alerts (workspace_id, alert_type_id)
            values (@workspaceId::uuid, 1)
          '''),
          parameters: {'workspaceId': workspaceId},
        ),
        throwsA(isA<ServerException>()),
      );
    });

    test('given a professional '
        'when they bill through a PJ of another workspace '
        'then the database refuses it', () async {
      final personId = await createClient();
      final ownLegalEntityId = await createLegalEntity(workspaceId);
      final otherLegalEntityId = await createLegalEntity(otherWorkspaceId);

      Future<Result> saveProfessional(String legalEntityId) {
        return database.execute(
          Sql.named('''
            insert into br_professionals (
              person_id, workspace_id, legal_entity_person_id
            )
            values (@personId::uuid, @workspaceId::uuid, @legalEntityId::uuid)
            on conflict (person_id) do update
              set legal_entity_person_id = excluded.legal_entity_person_id
          '''),
          parameters: {
            'personId': personId,
            'workspaceId': workspaceId,
            'legalEntityId': legalEntityId,
          },
        );
      }

      await saveProfessional(ownLegalEntityId);

      await expectLater(
        saveProfessional(otherLegalEntityId),
        throwsA(isA<ServerException>()),
      );
    });
  });

  group('data removal', () {
    Future<String> requestRemoval(String personId) async {
      final rows = await database.execute(
        Sql.named('''
          insert into sys_data_removal_requests (
            workspace_id, person_id, status_id, requested_by_user_id, due_at
          )
          values (
            @workspaceId::uuid, @personId::uuid, 1, @userId::uuid,
            now() + interval '15 days'
          )
          returning id
        '''),
        parameters: {
          'workspaceId': workspaceId,
          'personId': personId,
          'userId': userId,
        },
      );

      return rows.single.first.toString();
    }

    Future<void> redact(
      String personId,
      String requestId, {
      String allowedRequestId = '',
      String? newAuthorUserId,
    }) {
      final changesAuthor = newAuthorUserId != null;
      final authorSet = changesAuthor
          ? ', changed_by_user_id = @newAuthorUserId::uuid'
          : '';

      return database.runTx((transaction) async {
        await transaction.execute(
          Sql.named(
            "select set_config('app.data_removal_request_id', @id, true)",
          ),
          parameters: {'id': allowedRequestId},
        );
        await transaction.execute(
          Sql.named('''
            update au_changes set
              data = data || '{"name": "Removed", "cpf": ""}',
              data_removal_request_id = @requestId::uuid
              $authorSet
            where record_id = @personId::uuid
          '''),
          parameters: {
            'requestId': requestId,
            'personId': personId,
            if (changesAuthor) 'newAuthorUserId': newAuthorUserId,
          },
        );
      });
    }

    test('given a removal request '
        'when its transaction opens the exception '
        'then the history is redacted and marked with it', () async {
      final personId = await createClient();
      final requestId = await requestRemoval(personId);

      await redact(personId, requestId, allowedRequestId: requestId);

      final rows = await database.execute(
        Sql.named('''
          select data ->> 'name', data_removal_request_id::text
          from au_changes where record_id = @personId::uuid
        '''),
        parameters: {'personId': personId},
      );
      expect(rows.single[0], 'Removed');
      expect(rows.single[1], requestId);
    });

    test('given a removal request '
        'when the history is redacted without opening the exception '
        'then the database refuses it', () async {
      final personId = await createClient();
      final requestId = await requestRemoval(personId);

      await expectLater(
        redact(personId, requestId),
        throwsA(isA<ServerException>()),
      );
    });

    test('given an opened exception '
        'when the redaction also changes who made the change '
        'then the database refuses it', () async {
      final personId = await createClient();
      final requestId = await requestRemoval(personId);
      final otherUserId = (await PostgresUserDatasource(database).saveSignIn(
        const VerifiedTokenEntity(firebaseUid: 'x-uid', email: 'x@x.com'),
      )).id;

      await expectLater(
        redact(
          personId,
          requestId,
          allowedRequestId: requestId,
          newAuthorUserId: otherUserId,
        ),
        throwsA(isA<ServerException>()),
      );
    });

    test('given history already redacted '
        'when it is redacted again '
        'then the database refuses it', () async {
      final personId = await createClient();
      final requestId = await requestRemoval(personId);
      await redact(personId, requestId, allowedRequestId: requestId);
      final secondRequestId = await requestRemoval(personId);

      await expectLater(
        redact(personId, secondRequestId, allowedRequestId: secondRequestId),
        throwsA(isA<ServerException>()),
      );
    });
  });
}
