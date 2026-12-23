import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_salao/src/domain/dto/entities/catalog_item_entity.dart';
import 'package:gestao_salao/src/domain/dto/entities/catalog_item_kind_enum.dart';
import 'package:gestao_salao/src/domain/dto/params/catalog_item_params.dart';
import 'package:gestao_salao/src/domain/failures/catalog_item_not_found_failure.dart';
import 'package:gestao_salao/src/domain/failures/invalid_catalog_item_params_failure.dart';
import 'package:gestao_salao/src/external/datasources/catalog_item_datasource.dart';
import 'package:gestao_salao/src/external/repositories/catalog_item_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

class MockCatalogItemDatasource extends Mock implements CatalogItemDatasource {}

void main() {
  late MockCatalogItemDatasource datasource;
  late CatalogItemRepositoryImpl repository;

  const haircut = CatalogItemEntity(
    id: 'haircut-id',
    kind: CatalogItemKindEnum.service,
    name: 'Corte',
    description: '',
    priceCents: 8000,
  );
  const shampoo = CatalogItemEntity(
    id: 'shampoo-id',
    kind: CatalogItemKindEnum.product,
    name: 'Shampoo',
    description: '',
    priceCents: 4500,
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
    datasource = MockCatalogItemDatasource();
    repository = CatalogItemRepositoryImpl(datasource);
    when(
      () => datasource.findByWorkspace('workspace-id'),
    ).thenAnswer((_) async => [haircut, shampoo]);
  });

  test('given services and products in the workspace '
      'when the products are listed '
      'then only the products come back', () async {
    final result = await repository.findByWorkspace(
      'workspace-id',
      kind: CatalogItemKindEnum.product,
    );

    expect(result.success, [shampoo]);
  });

  test('given an id not in the workspace '
      'when it is found by id '
      'then it fails as not found', () async {
    final result = await repository.findById('workspace-id', 'missing-id');

    expect(result.failure, isA<CatalogItemNotFoundFailure>());
  });

  test('given typed values with spaces '
      'when an item is created '
      'then the datasource gets them trimmed', () async {
    when(
      () => datasource.create('workspace-id', any()),
    ).thenAnswer((_) async => haircut);

    await repository.create(
      'workspace-id',
      const CatalogItemParams(
        kind: CatalogItemKindEnum.service,
        name: ' Corte ',
        description: ' Inclui lavagem ',
        priceCents: 8000,
      ),
    );

    final sentParams =
        verify(
              () => datasource.create('workspace-id', captureAny()),
            ).captured.single
            as CatalogItemParams;
    expect(sentParams.name, 'Corte');
    expect(sentParams.description, 'Inclui lavagem');
  });

  test('given no price '
      'when an item is created '
      'then it fails before sending anything', () async {
    final result = await repository.create(
      'workspace-id',
      const CatalogItemParams(
        kind: CatalogItemKindEnum.service,
        name: 'Corte',
        description: '',
        priceCents: null,
      ),
    );

    expect(result.failure, isA<InvalidCatalogItemParamsFailure>());
    verifyNever(() => datasource.create(any(), any()));
  });
}
