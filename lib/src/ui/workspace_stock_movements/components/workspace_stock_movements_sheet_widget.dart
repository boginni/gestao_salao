import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/stock_movement_direction_enum.dart';
import '../../../domain/dto/entities/stock_movement_entity.dart';

/// Every product's movements; a tap opens that product's stock.
class WorkspaceStockMovementsSheetWidget extends StatelessWidget {
  const WorkspaceStockMovementsSheetWidget({
    super.key,
    required this.movements,
    required this.onOpenProduct,
  });

  final List<StockMovementEntity> movements;

  final ValueChanged<StockMovementEntity> onOpenProduct;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final localizations = MaterialLocalizations.of(context);

    return AppSheetWidget(
      columns: [
        AppSheetColumnRecord(
          label: l10n.date,
          minWidth: 120,
          hidingPriority: 1,
        ),
        AppSheetColumnRecord(label: l10n.product, minWidth: 200, flex: 3),
        AppSheetColumnRecord(label: l10n.movement, minWidth: 120),
        AppSheetColumnRecord(
          label: l10n.quantity,
          minWidth: 100,
          flex: 0,
          isNumeric: true,
        ),
        AppSheetColumnRecord(
          label: l10n.reason,
          minWidth: 180,
          flex: 2,
          hidingPriority: 2,
        ),
        AppSheetColumnRecord(
          label: l10n.by,
          minWidth: 180,
          flex: 2,
          hidingPriority: 3,
        ),
      ],
      rows: [
        for (final movement in movements)
          AppSheetRowRecord(
            onTap: () => onOpenProduct(movement),
            cells: [
              Text(localizations.formatShortDate(movement.createdAt.toLocal())),
              Text(movement.itemName),
              Text(
                movement.direction == StockMovementDirectionEnum.incoming
                    ? l10n.came_in
                    : l10n.went_out,
              ),
              Text('${movement.quantity}'),
              Text(movement.reason),
              Text(movement.createdByEmail),
            ],
          ),
      ],
    );
  }
}
