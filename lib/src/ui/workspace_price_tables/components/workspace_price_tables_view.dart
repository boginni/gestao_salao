import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/catalog_item_entity.dart';
import '../../../domain/dto/entities/price_sheet_entity.dart';
import '../../../domain/dto/entities/price_table_entity.dart';
import '../controllers/workspace_price_tables_controller.dart';
import '../controllers/workspace_price_tables_store.dart';
import 'item_price_dialog.dart';
import 'price_table_name_dialog.dart';
import 'workspace_price_tables_failure_component.dart';
import 'workspace_price_tables_success_component.dart';

/// The price tables module: one table at a time, each item's price in it.
class WorkspacePriceTablesView extends StatefulWidget {
  const WorkspacePriceTablesView({
    super.key,
    required this.controller,
  });

  final WorkspacePriceTablesController controller;

  @override
  State<WorkspacePriceTablesView> createState() =>
      _WorkspacePriceTablesViewState();
}

class _WorkspacePriceTablesViewState extends State<WorkspacePriceTablesView> {
  WorkspacePriceTablesController get controller => widget.controller;

  WorkspacePriceTablesStore get store => controller.store;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        controller.init();
      },
    );
  }

  Future<void> addPriceTable() async {
    controller.prepareNewPriceTable();
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return PriceTableNameDialog(
          title: context.l10n.new_price_table,
          nameController: store.priceTableNameController,
        );
      },
    );

    if (isConfirmed ?? false) {
      await controller.createPriceTable();
    }
  }

  Future<void> renamePriceTable(PriceTableEntity priceTable) async {
    controller.prepareRename(priceTable);
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return PriceTableNameDialog(
          title: context.l10n.rename_price_table,
          nameController: store.priceTableNameController,
        );
      },
    );

    if (isConfirmed ?? false) {
      await controller.renamePriceTable(priceTable);
    }
  }

  Future<void> editPrice(
    PriceSheetEntity priceSheet,
    PriceTableEntity priceTable,
    CatalogItemEntity catalogItem,
  ) async {
    controller.preparePrice(
      priceSheet.priceCentsOf(priceTable.id, catalogItem.id),
    );
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return ItemPriceDialog(
          itemName: catalogItem.name,
          priceTableName: priceTable.name,
          priceController: store.priceController,
        );
      },
    );

    if (isConfirmed ?? false) {
      await controller.setPrice(priceTable, catalogItem.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        return switch (store.state) {
          WorkspacePriceTablesStoreInitialState() => const SizedBox.shrink(),
          WorkspacePriceTablesStoreLoadingState() => const Center(
            child: CircularProgressIndicator(),
          ),
          WorkspacePriceTablesStoreSuccessState(:final priceSheet) =>
            WorkspacePriceTablesSuccessComponent(
              priceSheet: priceSheet,
              selectedPriceTable: priceSheet.priceTableOrDefault(
                store.selectedPriceTableId,
              ),
              isSaving: store.isSaving,
              onSelectPriceTable: controller.selectPriceTable,
              onAddPriceTable: addPriceTable,
              onRenamePriceTable: renamePriceTable,
              onEditPrice: (catalogItem) => editPrice(
                priceSheet,
                priceSheet.priceTableOrDefault(store.selectedPriceTableId),
                catalogItem,
              ),
            ),
          WorkspacePriceTablesStoreFailureState() =>
            WorkspacePriceTablesFailureComponent(
              onTryAgain: controller.loadPriceSheet,
            ),
        };
      },
    );
  }
}
