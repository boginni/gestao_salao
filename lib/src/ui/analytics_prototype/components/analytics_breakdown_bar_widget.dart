import 'package:flutter/material.dart';

/// A label and its count, over a bar as long as its share of the largest.
class AnalyticsBreakdownBarWidget extends StatelessWidget {
  const AnalyticsBreakdownBarWidget({
    super.key,
    required this.label,
    required this.formattedCount,
    required this.shareOfLargest,
  });

  final String label;

  final String formattedCount;

  /// From 0 to 1.
  final double shareOfLargest;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
            Text(formattedCount, style: theme.textTheme.bodyMedium),
          ],
        ),
        FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: shareOfLargest,
          child: Container(
            height: 8,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      ],
    );
  }
}
