import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/stock_movement_direction_enum.dart';
import '../../../domain/dto/entities/stock_movement_entity.dart';

class StockMovementsSheetWidget extends StatelessWidget {
  const StockMovementsSheetWidget({
    super.key,
    required this.movements,
  });

  final List<StockMovementEntity> movements;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final localizations = MaterialLocalizations.of(context);

    return AppSheetWidget(
      columns: [
        AppSheetColumnRecord(label: l10n.date, minWidth: 120),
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
          hidingPriority: 1,
        ),
        AppSheetColumnRecord(
          label: l10n.by,
          minWidth: 180,
          flex: 2,
          hidingPriority: 2,
        ),
      ],
      rows: [
        for (final movement in movements)
          AppSheetRowRecord(
            cells: [
              Text(localizations.formatShortDate(movement.createdAt.toLocal())),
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
