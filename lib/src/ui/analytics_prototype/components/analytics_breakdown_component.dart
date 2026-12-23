import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../records/analytics_count_record.dart';
import 'analytics_breakdown_bar_widget.dart';

/// A titled card that splits one number by what it came from, largest
/// first.
class AnalyticsBreakdownComponent extends StatelessWidget {
  const AnalyticsBreakdownComponent({
    super.key,
    required this.title,
    required this.counts,
  });

  final String title;

  final List<AnalyticsCountRecord> counts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final numberFormat = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toString(),
    );
    final countsFromLargest = [...counts]
      ..sort((earlierRecord, laterRecord) {
        return laterRecord.count.compareTo(earlierRecord.count);
      });
    final largestCount = countsFromLargest.isEmpty
        ? 1
        : countsFromLargest.first.count;

    return Card.outlined(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(title, style: theme.textTheme.titleMedium),

            for (final record in countsFromLargest)
              AnalyticsBreakdownBarWidget(
                label: record.label,
                formattedCount: numberFormat.format(record.count),
                shareOfLargest: largestCount == 0
                    ? 0
                    : record.count / largestCount,
              ),
          ],
        ),
      ),
    );
  }
}
