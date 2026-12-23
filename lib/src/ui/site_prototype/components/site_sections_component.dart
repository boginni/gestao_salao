import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

/// Which parts the site's page shows. Switches are disabled until something
/// saves them.
class SiteSectionsComponent extends StatelessWidget {
  const SiteSectionsComponent({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(l10n.page_sections, style: theme.textTheme.titleMedium),
        Card.outlined(
          margin: EdgeInsets.zero,
          child: Column(
            children: [
              SwitchListTile(
                value: true,
                onChanged: null,
                title: Text(l10n.services),
              ),
              SwitchListTile(
                value: false,
                onChanged: null,
                title: Text(l10n.products),
              ),
              SwitchListTile(
                value: true,
                onChanged: null,
                title: Text(l10n.location_map),
              ),
              SwitchListTile(
                value: true,
                onChanged: null,
                title: Text(l10n.contact_us_button),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
