import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/catalog_item_entity.dart';
import '../../../domain/logic/money_format.dart';

/// A tap on an item opens its form. Products get a stock column with a
/// button to their stock; services have none.
class CatalogItemsSheetWidget extends StatelessWidget {
  const CatalogItemsSheetWidget({
    super.key,
    required this.catalogItems,
    required this.onOpen,
    this.onOpenStock,
    this.moneyFormat = const MoneyFormat(),
  });

  final List<CatalogItemEntity> catalogItems;

  final ValueChanged<CatalogItemEntity> onOpen;

  /// Null leaves out the stock column, as for services.
  final ValueChanged<CatalogItemEntity>? onOpenStock;

  final MoneyFormat moneyFormat;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onOpenStock = this.onOpenStock;
    final hasStockColumn = onOpenStock != null;

    return AppSheetWidget(
      columns: [
        AppSheetColumnRecord(label: l10n.name, minWidth: 200, flex: 2),
        AppSheetColumnRecord(
          label: l10n.description,
          minWidth: 200,
          flex: 3,
          hidingPriority: 1,
        ),
        AppSheetColumnRecord(
          label: l10n.price,
          minWidth: 120,
          flex: 0,
          isNumeric: true,
        ),
        if (hasStockColumn)
          AppSheetColumnRecord(label: l10n.stock, minWidth: 80, flex: 0),
      ],
      rows: [
        for (final catalogItem in catalogItems)
          AppSheetRowRecord(
            onTap: () => onOpen(catalogItem),
            cells: [
              Text(catalogItem.name),
              Text(
                catalogItem.description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(moneyFormat.toDisplay(catalogItem.priceCents)),
              if (hasStockColumn)
                IconButton(
                  tooltip: l10n.stock,
                  onPressed: () => onOpenStock(catalogItem),
                  icon: const Icon(Icons.warehouse_outlined),
                ),
            ],
          ),
      ],
    );
  }
}
