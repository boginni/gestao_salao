import 'package:flutter_test/flutter_test.dart' hide TestFailure;
import 'package:gestao_salao/src/domain/dto/entities/catalog_item_entity.dart';
import 'package:gestao_salao/src/domain/dto/entities/catalog_item_kind_enum.dart';
import 'package:gestao_salao/src/domain/dto/entities/price_table_entity.dart';
import 'package:gestao_salao/src/domain/dto/params/price_table_params.dart';
import 'package:gestao_salao/src/domain/failures/invalid_price_table_params_failure.dart';
import 'package:gestao_salao/src/external/datasources/catalog_item_datasource.dart';
import 'package:gestao_salao/src/external/datasources/price_table_datasource.dart';
import 'package:gestao_salao/src/external/repositories/price_table_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

class MockPriceTableDatasource extends Mock implements PriceTableDatasource {}

class MockCatalogItemDatasource extends Mock implements CatalogItemDatasource {}

void main() {
  const defaultTable = PriceTableEntity(
    id: 'default-id',
    name: 'Tabela padrão',
    isDefault: true,
  );
  const clubTable = PriceTableEntity(
    id: 'club-id',
    name: 'Clube',
    isDefault: false,
  );
  const haircut = CatalogItemEntity(
    id: 'haircut-id',
    kind: CatalogItemKindEnum.service,
    name: 'Corte',
    description: '',
    priceCents: 8000,
  );
  late MockPriceTableDatasource datasource;
  late MockCatalogItemDatasource catalogItemDatasource;
  late PriceTableRepositoryImpl repository;

  setUp(() {
    datasource = MockPriceTableDatasource();
    catalogItemDatasource = MockCatalogItemDatasource();
    repository = PriceTableRepositoryImpl(datasource, catalogItemDatasource);
  });

  test('given two tables and an item '
      'when the price sheet is loaded '
      'then it has the price of the item in each table', () async {
    when(
      () => datasource.findByWorkspace('workspace-id'),
    ).thenAnswer((_) async => [defaultTable, clubTable]);
    when(
      () => catalogItemDatasource.findByWorkspace('workspace-id'),
    ).thenAnswer((_) async => [haircut]);
    when(
      () => datasource.findPrices('workspace-id', 'default-id'),
    ).thenAnswer((_) async => {'haircut-id': 8000});
    when(
      () => datasource.findPrices('workspace-id', 'club-id'),
    ).thenAnswer((_) async => {'haircut-id': 7000});

    final result = await repository.findPriceSheet('workspace-id');

    final priceSheet = result.success;
    expect(priceSheet.priceCentsOf('default-id', 'haircut-id'), 8000);
    expect(priceSheet.priceCentsOf('club-id', 'haircut-id'), 7000);
    expect(priceSheet.priceTableOrDefault(''), defaultTable);
  });

  test('given a name with spaces '
      'when a table is created '
      'then it is sent trimmed', () async {
    when(
      () => datasource.create(
        'workspace-id',
        const PriceTableParams(name: 'Clube'),
      ),
    ).thenAnswer((_) async => clubTable);

    final result = await repository.create(
      'workspace-id',
      const PriceTableParams(name: '  Clube '),
    );

    expect(result.success, clubTable);
  });

  test('given a price that is not a price '
      'when it is set '
      'then it fails before anything is sent', () async {
    final result = await repository.setPrice(
      'workspace-id',
      'club-id',
      'haircut-id',
      priceCents: null,
    );

    expect(result.failure, isA<InvalidPriceTableParamsFailure>());
    verifyZeroInteractions(datasource);
  });
}
