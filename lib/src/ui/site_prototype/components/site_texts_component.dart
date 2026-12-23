import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import 'site_text_tile.dart';

/// The texts the site fills its labels with, shown with sample values.
class SiteTextsComponent extends StatelessWidget {
  const SiteTextsComponent({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(l10n.texts, style: theme.textTheme.titleMedium),
        Card.outlined(
          margin: EdgeInsets.zero,
          child: Column(
            children: [
              SiteTextTile(label: l10n.salon_name, text: l10n.your_salon_name),
              SiteTextTile(
                label: l10n.headline,
                text: l10n.your_salon_your_style,
              ),
              SiteTextTile(
                label: l10n.about_us,
                text: l10n.a_neighbourhood_salon_for_hair_nails_and_care,
              ),
              SiteTextTile(
                label: l10n.opening_hours,
                text: l10n.monday_to_saturday_9_am_to_7_pm,
              ),
              SiteTextTile(
                label: l10n.contact_us_button,
                text: l10n.contact_us,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
