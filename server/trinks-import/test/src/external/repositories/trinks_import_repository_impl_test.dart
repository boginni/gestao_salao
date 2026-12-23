import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:gestao_salao_server/gestao_salao_server.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';
import 'package:trinks_import/src/domain/dto/entities/trinks_client_entity.dart';
import 'package:trinks_import/src/domain/dto/entities/trinks_product_entity.dart';
import 'package:trinks_import/src/domain/dto/entities/trinks_service_entity.dart';
import 'package:trinks_import/trinks_import.dart';

class MockTrinksDatasource extends Mock implements TrinksDatasource {}

class MockPostgresImportUserDatasource extends Mock
    implements PostgresImportUserDatasource {}

class MockClientRepository extends Mock implements ClientRepository {}

class MockCatalogItemRepository extends Mock implements CatalogItemRepository {}

class MockStockMovementRepository extends Mock
    implements StockMovementRepository {}

void main() {
  const workspaceId = 'workspace-id';
  const existingClient = ClientEntity(
    id: 'ana-id',
    name: 'Ana',
    cpf: '',
    email: '',
    phone: '',
  );
  const existingHaircut = CatalogItemEntity(
    id: 'haircut-id',
    kind: CatalogItemKindEnum.service,
    name: 'Corte',
    description: '',
    priceCents: 8000,
  );
  late MockTrinksDatasource trinks;
  late MockPostgresImportUserDatasource users;
  late MockClientRepository clients;
  late MockCatalogItemRepository catalogItems;
  late MockStockMovementRepository stockMovements;
  late TrinksImportRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(
      const ClientParams(name: '', cpf: '', email: '', phone: ''),
    );
    registerFallbackValue(
      const CatalogItemParams(
        kind: null,
        name: '',
        description: '',
        priceCents: null,
      ),
    );
    registerFallbackValue(
      const StockMovementParams(direction: null, quantity: null, reason: ''),
    );
  });

  setUp(() {
    trinks = MockTrinksDatasource();
    users = MockPostgresImportUserDatasource();
    clients = MockClientRepository();
    catalogItems = MockCatalogItemRepository();
    stockMovements = MockStockMovementRepository();
    repository = TrinksImportRepositoryImpl(
      trinks,
      users,
      clients,
      catalogItems,
      stockMovements,
    );

    when(
      () => users.findIdByEmail('owner@x.com'),
    ).thenAnswer((_) async => 'owner-id');
    when(
      () => clients.findByWorkspace(workspaceId, requestedByUserId: 'owner-id'),
    ).thenAnswer((_) async => const Result.success([existingClient]));
    when(
      () => catalogItems.findByWorkspace(
        workspaceId,
        requestedByUserId: 'owner-id',
      ),
    ).thenAnswer((_) async => const Result.success([existingHaircut]));
    when(() => trinks.findClients('42')).thenAnswer(
      (_) async => const [
        TrinksClientEntity(name: 'ana', cpf: '', email: '', phone: ''),
        TrinksClientEntity(
          name: 'Bia',
          cpf: '11111111111',
          email: 'bia@x.com',
          phone: '11987654321',
        ),
      ],
    );
    when(() => trinks.findServices('42')).thenAnswer(
      (_) async => const [
        TrinksServiceEntity(name: 'Corte', description: '', priceCents: 8000),
      ],
    );
    when(() => trinks.findProducts('42')).thenAnswer(
      (_) async => const [
        TrinksProductEntity(
          name: 'Shampoo',
          description: '',
          priceCents: 4990,
          quantityInStock: 12,
        ),
      ],
    );
    when(
      () => clients.create(
        workspaceId,
        any(),
        requestedByUserId: 'owner-id',
      ),
    ).thenAnswer(
      (_) async => const Result.success(
        ClientEntity(
          id: 'bia-id',
          name: 'Bia',
          cpf: '',
          email: 'bia@x.com',
          phone: '11987654321',
        ),
      ),
    );
    when(
      () => catalogItems.create(
        workspaceId,
        any(),
        requestedByUserId: 'owner-id',
      ),
    ).thenAnswer(
      (_) async => const Result.success(
        CatalogItemEntity(
          id: 'shampoo-id',
          kind: CatalogItemKindEnum.product,
          name: 'Shampoo',
          description: '',
          priceCents: 4990,
        ),
      ),
    );
    when(
      () => stockMovements.record(
        workspaceId,
        'shampoo-id',
        any(),
        requestedByUserId: 'owner-id',
      ),
    ).thenAnswer(
      (_) async => Result.success(
        StockMovementEntity(
          id: 'movement-id',
          catalogItemId: 'shampoo-id',
          direction: StockMovementDirectionEnum.incoming,
          quantity: 12,
          reason: 'Importado da Trinks',
          createdAt: DateTime.utc(2026, 12, 21),
          createdByEmail: 'owner@x.com',
        ),
      ),
    );
  });

  Future<List<TrinksImportOutcomeEntity>> importAsOwner() async {
    final outcomesResult = await repository.importEstablishment(
      '42',
      workspaceId: workspaceId,
      importedByUserEmail: 'owner@x.com',
    );

    return outcomesResult.success;
  }

  test('given a client and a service already in the workspace '
      'when the establishment is imported '
      'then they are skipped and only the new ones are saved', () async {
    final outcomes = await importAsOwner();

    expect(
      outcomes.map((outcome) => '${outcome.name}:${outcome.result.name}'),
      [
        'ana:skippedAsDuplicate',
        'Bia:imported',
        'Corte:skippedAsDuplicate',
        'Shampoo:imported',
      ],
    );
  });

  test('given a client with an invalid CPF '
      'when it is imported '
      'then it is saved without the CPF', () async {
    await importAsOwner();

    verify(
      () => clients.create(
        workspaceId,
        const ClientParams(
          name: 'Bia',
          cpf: '',
          email: 'bia@x.com',
          phone: '11987654321',
        ),
        requestedByUserId: 'owner-id',
      ),
    ).called(1);
  });

  test('given a product with 12 in stock '
      'when it is imported '
      'then its stock comes in as one movement', () async {
    await importAsOwner();

    verify(
      () => stockMovements.record(
        workspaceId,
        'shampoo-id',
        const StockMovementParams(
          direction: StockMovementDirectionEnum.incoming,
          quantity: 12,
          reason: 'Importado da Trinks',
        ),
        requestedByUserId: 'owner-id',
      ),
    ).called(1);
  });

  test('given an email nobody signed in with '
      'when the import runs '
      'then it fails before reading Trinks', () async {
    when(
      () => users.findIdByEmail('nobody@x.com'),
    ).thenAnswer((_) async => null);

    final outcomesResult = await repository.importEstablishment(
      '42',
      workspaceId: workspaceId,
      importedByUserEmail: 'nobody@x.com',
    );

    expect(outcomesResult.failure, isA<ImportUserNotFoundFailure>());
    verifyZeroInteractions(trinks);
  });
}
