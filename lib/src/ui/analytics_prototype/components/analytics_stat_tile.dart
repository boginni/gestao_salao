import 'package:flutter/material.dart';

/// One headline number of the analytics page.
class AnalyticsStatTile extends StatelessWidget {
  const AnalyticsStatTile({
    super.key,
    required this.label,
    required this.formattedValue,
  });

  final String label;

  final String formattedValue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card.outlined(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Text(formattedValue, style: theme.textTheme.headlineMedium),
          ],
        ),
      ),
    );
  }
}
