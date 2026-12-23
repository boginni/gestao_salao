import '../../../domain/dto/entities/price_table_entity.dart';
import '../../../domain/dto/params/price_table_params.dart';
import '../../../domain/logic/money_format.dart';
import '../../../domain/repositories/price_table_repository.dart';
import 'workspace_price_tables_store.dart';

class WorkspacePriceTablesController {
  const WorkspacePriceTablesController(
    this.repository, {
    required this.store,
    required this.workspaceId,
    this.moneyFormat = const MoneyFormat(),
  });

  final PriceTableRepository repository;

  final WorkspacePriceTablesStore store;

  final String workspaceId;

  final MoneyFormat moneyFormat;

  Future<void> init() => loadPriceSheet();

  /// What is already shown stays on screen while it loads again.
  Future<void> loadPriceSheet() async {
    final isNothingShown =
        store.state is! WorkspacePriceTablesStoreSuccessState;

    if (isNothingShown) {
      store.state = WorkspacePriceTablesStoreState.loading();
    }

    final result = await repository.findPriceSheet(workspaceId);

    if (result.isFailure) {
      store.state = WorkspacePriceTablesStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = WorkspacePriceTablesStoreState.success(result.success);
  }

  void selectPriceTable(PriceTableEntity priceTable) {
    store.selectedPriceTableId = priceTable.id;
  }

  void prepareNewPriceTable() {
    store.priceTableNameController.clear();
  }

  void prepareRename(PriceTableEntity priceTable) {
    store.priceTableNameController.text = priceTable.name;
  }

  void preparePrice(int? priceCents) {
    store.priceController.text = priceCents == null
        ? ''
        : moneyFormat.toEditable(priceCents);
  }

  /// Shows the new table once it is saved.
  Future<void> createPriceTable() async {
    if (store.isSaving) {
      return;
    }

    store.isSaving = true;
    final result = await repository.create(
      workspaceId,
      PriceTableParams(name: store.priceTableNameController.text),
    );

    store.isSaving = false;

    if (result.isFailure) {
      result.failure.throwError();
    }

    store.selectedPriceTableId = result.success.id;
    await loadPriceSheet();
  }

  Future<void> renamePriceTable(PriceTableEntity priceTable) async {
    if (store.isSaving) {
      return;
    }

    store.isSaving = true;
    final result = await repository.rename(
      workspaceId,
      priceTable.id,
      PriceTableParams(name: store.priceTableNameController.text),
    );

    store.isSaving = false;

    if (result.isFailure) {
      result.failure.throwError();
    }

    await loadPriceSheet();
  }

  Future<void> setPrice(
    PriceTableEntity priceTable,
    String catalogItemId,
  ) async {
    if (store.isSaving) {
      return;
    }

    store.isSaving = true;
    final result = await repository.setPrice(
      workspaceId,
      priceTable.id,
      catalogItemId,
      priceCents: moneyFormat.parseCents(store.priceController.text),
    );

    store.isSaving = false;

    if (result.isFailure) {
      result.failure.throwError();
    }

    await loadPriceSheet();
  }
}
