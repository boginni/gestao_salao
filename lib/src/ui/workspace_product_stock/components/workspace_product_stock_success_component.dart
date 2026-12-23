import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/product_stock_entity.dart';
import '../../workspace_shell/components/workspace_module_scroll_component.dart';
import '../controllers/workspace_product_stock_store.dart';
import 'stock_movement_form_component.dart';
import 'stock_movements_sheet_widget.dart';

class WorkspaceProductStockSuccessComponent extends StatelessWidget {
  const WorkspaceProductStockSuccessComponent({
    super.key,
    required this.productStock,
    required this.store,
    required this.onRecord,
    this.sheetPageMaxWidth = 1200,
  });

  final ProductStockEntity productStock;

  final WorkspaceProductStockStore store;

  final VoidCallback onRecord;

  /// A sheet needs more room than reading text does.
  final double sheetPageMaxWidth;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final hasMovements = productStock.movements.isNotEmpty;

    return WorkspaceModuleScrollComponent(
      maxWidth: sheetPageMaxWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text(productStock.product.name, style: textTheme.titleLarge),
          Text(
            l10n.x_in_stock('${productStock.quantityInStock}'),
            style: textTheme.headlineSmall,
          ),
          StockMovementFormComponent(store: store, onRecord: onRecord),
          Text(l10n.movements, style: textTheme.titleMedium),
          if (hasMovements)
            StockMovementsSheetWidget(
              movements: productStock.movements,
            )
          else
            Text(l10n.no_movement_recorded_yet),
        ],
      ),
    );
  }
}
