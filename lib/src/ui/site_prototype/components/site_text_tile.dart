import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

/// One text the site shows, by what it's for.
class SiteTextTile extends StatelessWidget {
  const SiteTextTile({super.key, required this.label, required this.text});

  final String label;

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListTile(
      title: Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      subtitle: Text(text, style: theme.textTheme.bodyLarge),
      trailing: IconButton(
        onPressed: null,
        tooltip: context.l10n.edit,
        icon: const Icon(Icons.edit_outlined),
      ),
    );
  }
}
