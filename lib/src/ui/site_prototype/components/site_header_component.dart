import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

/// The site's address and whether it's published, with its actions. They do
/// nothing yet, so they show disabled.
class SiteHeaderComponent extends StatelessWidget {
  const SiteHeaderComponent({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 16,
      runSpacing: 8,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                Text(l10n.site, style: theme.textTheme.titleLarge),
                Chip(label: Text(l10n.not_published)),
              ],
            ),
            Text(
              l10n.address_not_defined_yet,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: null,
              icon: const Icon(Icons.visibility_outlined),
              label: Text(l10n.preview),
            ),
            FilledButton.icon(
              onPressed: null,
              icon: const Icon(Icons.public),
              label: Text(l10n.publish),
            ),
          ],
        ),
      ],
    );
  }
}
