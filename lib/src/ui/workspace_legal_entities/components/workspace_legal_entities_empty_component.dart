import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class WorkspaceLegalEntitiesEmptyComponent extends StatelessWidget {
  const WorkspaceLegalEntitiesEmptyComponent({
    super.key,
    required this.onRegister,
  });

  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(l10n.fiscal_data, style: theme.textTheme.titleLarge),
        Card.outlined(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Text(
                  l10n.no_legal_entity_registered_yet,
                  style: theme.textTheme.titleMedium,
                ),
                Text(
                  l10n.register_the_cnpj_to_issue_invoices,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: onRegister,
                  icon: const Icon(Icons.add_business_outlined),
                  label: Text(l10n.register_legal_entity),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
