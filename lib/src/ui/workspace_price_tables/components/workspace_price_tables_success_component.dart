import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/catalog_item_entity.dart';
import '../../../domain/dto/entities/price_sheet_entity.dart';
import '../../../domain/dto/entities/price_table_entity.dart';
import '../../workspace_shell/components/workspace_module_scroll_component.dart';
import 'price_table_items_sheet_widget.dart';

class WorkspacePriceTablesSuccessComponent extends StatelessWidget {
  const WorkspacePriceTablesSuccessComponent({
    super.key,
    required this.priceSheet,
    required this.selectedPriceTable,
    required this.isSaving,
    required this.onSelectPriceTable,
    required this.onAddPriceTable,
    required this.onRenamePriceTable,
    required this.onEditPrice,
    this.sheetPageMaxWidth = 1200,
  });

  final PriceSheetEntity priceSheet;

  final PriceTableEntity selectedPriceTable;

  final bool isSaving;

  final ValueChanged<PriceTableEntity> onSelectPriceTable;

  final VoidCallback onAddPriceTable;

  final ValueChanged<PriceTableEntity> onRenamePriceTable;

  final ValueChanged<CatalogItemEntity> onEditPrice;

  /// A sheet needs more room than reading text does.
  final double sheetPageMaxWidth;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final hasNoItems = priceSheet.catalogItems.isEmpty;

    return WorkspaceModuleScrollComponent(
      maxWidth: sheetPageMaxWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l10n.price_tables, style: textTheme.titleLarge),
              ),
              OutlinedButton.icon(
                onPressed: isSaving ? null : onAddPriceTable,
                icon: const Icon(Icons.add),
                label: Text(l10n.new_price_table),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final priceTable in priceSheet.priceTables)
                ChoiceChip(
                  label: Text(priceTable.name),
                  selected: priceTable.id == selectedPriceTable.id,
                  onSelected: (isSelected) => onSelectPriceTable(priceTable),
                ),

              IconButton(
                tooltip: l10n.rename_price_table,
                onPressed: isSaving
                    ? null
                    : () => onRenamePriceTable(selectedPriceTable),
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          if (selectedPriceTable.isDefault)
            Text(
              l10n.the_default_table_is_used_when_no_other_is_chosen,
              style: textTheme.bodyMedium,
            ),
          if (hasNoItems)
            Text(l10n.no_service_or_product_registered_yet)
          else
            PriceTableItemsSheetWidget(
              priceSheet: priceSheet,
              priceTable: selectedPriceTable,
              onEditPrice: onEditPrice,
            ),
        ],
      ),
    );
  }
}
