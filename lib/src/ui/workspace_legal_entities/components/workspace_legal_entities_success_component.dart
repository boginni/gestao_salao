import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/legal_entity_entity.dart';
import 'legal_entity_tile.dart';

/// A column without its own scroll: the admin module scrolls it with the
/// other sections.
class WorkspaceLegalEntitiesSuccessComponent extends StatelessWidget {
  const WorkspaceLegalEntitiesSuccessComponent({
    super.key,
    required this.legalEntities,
    required this.onAdd,
    required this.onEdit,
  });

  final List<LegalEntityEntity> legalEntities;

  final VoidCallback onAdd;

  final ValueChanged<LegalEntityEntity> onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(l10n.fiscal_data, style: theme.textTheme.titleLarge),
            ),
            OutlinedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: Text(l10n.add_legal_entity),
            ),
          ],
        ),
        Card.outlined(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final legalEntity in legalEntities)
                LegalEntityTile(
                  legalEntity: legalEntity,
                  onEdit: () => onEdit(legalEntity),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
