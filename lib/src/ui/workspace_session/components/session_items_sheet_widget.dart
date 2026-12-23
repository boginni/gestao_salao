import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/measure_type_enum.dart';
import '../../../domain/dto/entities/session_item_entity.dart';

class SessionItemsSheetWidget extends StatelessWidget {
  const SessionItemsSheetWidget({
    super.key,
    required this.sessionItems,
    required this.isEnabled,
    required this.onRemove,
  });

  final List<SessionItemEntity> sessionItems;

  final bool isEnabled;

  final ValueChanged<SessionItemEntity> onRemove;

  /// `30 ml`, `2 un.`; empty when it wasn't measured.
  String quantityText(SessionItemEntity sessionItem, AppLocalizations l10n) {
    final quantityUsed = sessionItem.quantityUsed;

    if (quantityUsed == null) {
      return '';
    }

    final measureSymbol = switch (sessionItem.measure) {
      MeasureTypeEnum.milliliter => 'ml',
      MeasureTypeEnum.gram => 'g',
      MeasureTypeEnum.unit || null => l10n.units_short,
    };

    return '$quantityUsed $measureSymbol';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AppSheetWidget(
      columns: [
        AppSheetColumnRecord(label: l10n.item, minWidth: 180, flex: 3),
        AppSheetColumnRecord(
          label: l10n.amount,
          minWidth: 100,
          flex: 0,
          isNumeric: true,
        ),
        AppSheetColumnRecord(
          label: l10n.from_stock,
          minWidth: 110,
          flex: 0,
          hidingPriority: 1,
        ),
        AppSheetColumnRecord(
          label: l10n.observations,
          minWidth: 180,
          flex: 2,
          hidingPriority: 2,
        ),
        const AppSheetColumnRecord(label: '', minWidth: 64, flex: 0),
      ],
      rows: [
        for (final sessionItem in sessionItems)
          AppSheetRowRecord(
            cells: [
              Text(sessionItem.name),
              Text(quantityText(sessionItem, l10n)),
              Text(sessionItem.isTakenFromStock ? l10n.yes : ''),
              Text(
                sessionItem.observations,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              IconButton(
                tooltip: l10n.remove,
                onPressed: isEnabled ? () => onRemove(sessionItem) : null,
                icon: const Icon(Icons.remove_circle_outline),
              ),
            ],
          ),
      ],
    );
  }
}
