import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/legal_entity_entity.dart';
import 'legal_entity_card.dart';

/// A column without its own scroll: the admin module scrolls it with the
/// other sections.
class WorkspaceLegalEntitiesSuccessComponent extends StatelessWidget {
  const WorkspaceLegalEntitiesSuccessComponent({
    super.key,
    required this.legalEntities,
    required this.cardsScrollController,
    required this.onAdd,
    required this.onEdit,
    this.cardWidth = 320,
    this.cardHeight = 176,
    this.scrollbarSpace = 16,
  });

  final List<LegalEntityEntity> legalEntities;

  final ScrollController cardsScrollController;

  final double cardWidth;

  final double cardHeight;

  /// Room under the cards so the scrollbar doesn't cover them.
  final double scrollbarSpace;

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
        SizedBox(
          height: cardHeight + scrollbarSpace,
          child: Scrollbar(
            controller: cardsScrollController,
            thumbVisibility: true,
            child: ListView.separated(
              controller: cardsScrollController,
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.only(bottom: scrollbarSpace),
              itemCount: legalEntities.length,
              separatorBuilder: (context, index) {
                return const SizedBox(width: 16);
              },
              itemBuilder: (context, index) {
                final legalEntity = legalEntities[index];

                return LegalEntityCard(
                  legalEntity: legalEntity,
                  width: cardWidth,
                  height: cardHeight,
                  onEdit: () => onEdit(legalEntity),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
