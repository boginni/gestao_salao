import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

/// A small picture of the site's first screen, with the sample texts. It
/// can't be touched.
class SitePreviewComponent extends StatelessWidget {
  const SitePreviewComponent({super.key, this.maxWidth = 360});

  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(l10n.preview, style: theme.textTheme.titleMedium),
        Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: IgnorePointer(
              child: Card.outlined(
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      color: colorScheme.primaryContainer,
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        spacing: 8,
                        children: [
                          Text(
                            l10n.your_salon_name,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: colorScheme.onPrimaryContainer,
                            ),
                          ),
                          Text(
                            l10n.your_salon_your_style,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 12,
                        children: [
                          Text(
                            l10n.a_neighbourhood_salon_for_hair_nails_and_care,
                          ),
                          Text(
                            l10n.monday_to_saturday_9_am_to_7_pm,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          FilledButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.chat_outlined),
                            label: Text(l10n.contact_us),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
