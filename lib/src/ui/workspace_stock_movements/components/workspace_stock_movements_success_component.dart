import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/stock_movement_entity.dart';
import '../../workspace_shell/components/workspace_module_scroll_component.dart';
import 'workspace_stock_movements_sheet_widget.dart';

class WorkspaceStockMovementsSuccessComponent extends StatelessWidget {
  const WorkspaceStockMovementsSuccessComponent({
    super.key,
    required this.movements,
    required this.onOpenProduct,
    this.sheetPageMaxWidth = 1200,
  });

  final List<StockMovementEntity> movements;

  final ValueChanged<StockMovementEntity> onOpenProduct;

  /// A sheet needs more room than reading text does.
  final double sheetPageMaxWidth;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final hasMovements = movements.isNotEmpty;

    return WorkspaceModuleScrollComponent(
      maxWidth: sheetPageMaxWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text(l10n.stock_movements, style: textTheme.titleLarge),
          if (hasMovements)
            WorkspaceStockMovementsSheetWidget(
              movements: movements,
              onOpenProduct: onOpenProduct,
            )
          else
            Text(l10n.no_stock_movement_yet),
        ],
      ),
    );
  }
}
