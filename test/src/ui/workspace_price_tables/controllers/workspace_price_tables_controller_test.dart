import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart' hide TestFailure;
import 'package:gestao_salao/src/domain/dto/entities/price_sheet_entity.dart';
import 'package:gestao_salao/src/domain/dto/entities/price_table_entity.dart';
import 'package:gestao_salao/src/domain/dto/params/price_table_params.dart';
import 'package:gestao_salao/src/domain/repositories/price_table_repository.dart';
import 'package:gestao_salao/src/ui/workspace_price_tables/controllers/workspace_price_tables_controller.dart';
import 'package:gestao_salao/src/ui/workspace_price_tables/controllers/workspace_price_tables_store.dart';
import 'package:mocktail/mocktail.dart';

class MockPriceTableRepository extends Mock implements PriceTableRepository {}

void main() {
  const clubTable = PriceTableEntity(
    id: 'club-id',
    name: 'Clube',
    isDefault: false,
  );
  const priceSheet = PriceSheetEntity(
    priceTables: [
      PriceTableEntity(id: 'default-id', name: 'Padrão', isDefault: true),
      clubTable,
    ],
    catalogItems: [],
    priceCentsByTableIdAndItemId: {},
  );
  late MockPriceTableRepository repository;
  late WorkspacePriceTablesStore store;
  late WorkspacePriceTablesController controller;

  setUp(() {
    repository = MockPriceTableRepository();
    store = WorkspacePriceTablesStore();
    controller = WorkspacePriceTablesController(
      repository,
      store: store,
      workspaceId: 'workspace-id',
    );
    when(
      () => repository.findPriceSheet('workspace-id'),
    ).thenAnswer((_) async => const Result.success(priceSheet));
  });

  tearDown(() => store.dispose());

  test('given a name typed in the new table dialog '
      'when the table is created '
      'then it is the one selected', () async {
    when(
      () => repository.create(
        'workspace-id',
        const PriceTableParams(name: 'Clube'),
      ),
    ).thenAnswer((_) async => const Result.success(clubTable));
    controller.prepareNewPriceTable();
    store.priceTableNameController.text = 'Clube';

    await controller.createPriceTable();

    expect(store.selectedPriceTableId, 'club-id');
    expect(store.state, isA<WorkspacePriceTablesStoreSuccessState>());
  });

  test('given an item with a price of 8000 cents '
      'when its price dialog is prepared '
      'then it shows 80,00', () {
    controller.preparePrice(8000);

    expect(store.priceController.text, '80,00');
  });
}
