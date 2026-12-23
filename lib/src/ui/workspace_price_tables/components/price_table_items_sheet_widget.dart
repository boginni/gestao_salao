import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/catalog_item_entity.dart';
import '../../../domain/dto/entities/catalog_item_kind_enum.dart';
import '../../../domain/dto/entities/price_sheet_entity.dart';
import '../../../domain/dto/entities/price_table_entity.dart';
import '../../../domain/logic/money_format.dart';

/// Every catalog item with its price in [priceTable]; a tap edits it.
class PriceTableItemsSheetWidget extends StatelessWidget {
  const PriceTableItemsSheetWidget({
    super.key,
    required this.priceSheet,
    required this.priceTable,
    required this.onEditPrice,
    this.moneyFormat = const MoneyFormat(),
  });

  final PriceSheetEntity priceSheet;

  final PriceTableEntity priceTable;

  final ValueChanged<CatalogItemEntity> onEditPrice;

  final MoneyFormat moneyFormat;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AppSheetWidget(
      columns: [
        AppSheetColumnRecord(label: l10n.item, minWidth: 200, flex: 3),
        AppSheetColumnRecord(
          label: l10n.kind,
          minWidth: 120,
          hidingPriority: 1,
        ),
        AppSheetColumnRecord(label: l10n.price, minWidth: 140, isNumeric: true),
      ],
      rows: [
        for (final catalogItem in priceSheet.catalogItems)
          AppSheetRowRecord(
            onTap: () => onEditPrice(catalogItem),
            cells: [
              Text(catalogItem.name),
              Text(
                catalogItem.kind == CatalogItemKindEnum.service
                    ? l10n.service
                    : l10n.product,
              ),
              Text(
                switch (priceSheet.priceCentsOf(
                  priceTable.id,
                  catalogItem.id,
                )) {
                  final int priceCents => moneyFormat.toDisplay(priceCents),
                  null => l10n.no_price,
                },
              ),
            ],
          ),
      ],
    );
  }
}
