import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/legal_entity_entity.dart';
import '../../../domain/logic/cnpj_format.dart';
import '../extensions/tax_regime_enum_extensions.dart';

class LegalEntityTile extends StatelessWidget {
  const LegalEntityTile({
    super.key,
    required this.legalEntity,
    required this.onEdit,
    this.cnpjFormat = const CnpjFormat(),
  });

  final LegalEntityEntity legalEntity;

  final VoidCallback onEdit;

  final CnpjFormat cnpjFormat;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final address = legalEntity.address;
    final hasTradeName = legalEntity.tradeName.isNotEmpty;
    final cnpjAndRegime =
        '${cnpjFormat.toDisplay(legalEntity.cnpj)} · '
        '${legalEntity.taxRegime.labelIn(l10n)}';
    final addressLine =
        '${address.street}, ${address.number} · '
        '${address.city} - ${address.state}';

    return ListTile(
      leading: const Icon(Icons.business_outlined),
      title: Text(hasTradeName ? legalEntity.tradeName : legalEntity.legalName),
      subtitle: Text(
        [
          if (hasTradeName) legalEntity.legalName,
          cnpjAndRegime,
          addressLine,
        ].join('\n'),
      ),
      isThreeLine: true,
      trailing: IconButton(
        tooltip: l10n.edit_legal_entity,
        icon: const Icon(Icons.edit_outlined),
        onPressed: onEdit,
      ),
    );
  }
}
