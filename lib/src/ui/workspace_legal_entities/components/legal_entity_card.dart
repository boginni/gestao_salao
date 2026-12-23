import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/legal_entity_entity.dart';
import '../../../domain/logic/cnpj_format.dart';
import '../extensions/tax_regime_enum_extensions.dart';

/// Every card has the same size, so a grid of them lines up whatever their
/// names; long text is cut with an ellipsis.
class LegalEntityCard extends StatelessWidget {
  const LegalEntityCard({
    super.key,
    required this.legalEntity,
    required this.onEdit,
    this.width = 320,
    this.height = 176,
    this.cnpjFormat = const CnpjFormat(),
    this.initialsFormat = const AvatarInitialsFormat(
      ignoredWords: {'ltda', 'me', 'epp', 'eireli', 'sa', 's/a', 'mei'},
    ),
  });

  final LegalEntityEntity legalEntity;

  final VoidCallback onEdit;

  final double width;

  final double height;

  final CnpjFormat cnpjFormat;

  /// Company suffixes don't count: `Salão Bela Ltda` is `SB`.
  final AvatarInitialsFormat initialsFormat;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final address = legalEntity.address;
    final hasTradeName = legalEntity.tradeName.isNotEmpty;
    final secondaryTextStyle = theme.textTheme.bodyMedium?.copyWith(
      color: colorScheme.onSurfaceVariant,
    );

    return SizedBox(
      width: width,
      height: height,
      child: Card.outlined(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onEdit,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AppAvatarWidget(
                      name: hasTradeName
                          ? legalEntity.tradeName
                          : legalEntity.legalName,
                      initialsFormat: initialsFormat,
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: l10n.edit_legal_entity,
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: onEdit,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  hasTradeName ? legalEntity.tradeName : legalEntity.legalName,
                  style: theme.textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${cnpjFormat.toDisplay(legalEntity.cnpj)} · '
                  '${legalEntity.taxRegime.labelIn(l10n)}',
                  style: secondaryTextStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${address.city} - ${address.state}',
                  style: secondaryTextStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
