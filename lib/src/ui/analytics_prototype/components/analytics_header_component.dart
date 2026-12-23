import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

/// The title, the period (fixed for now, so disabled) and a note that the
/// numbers are samples.
class AnalyticsHeaderComponent extends StatelessWidget {
  const AnalyticsHeaderComponent({
    super.key,
    required this.periodsInDays,
    required this.selectedPeriodInDays,
  });

  final List<int> periodsInDays;

  final int selectedPeriodInDays;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 16,
          runSpacing: 8,
          children: [
            Text(l10n.analytics, style: theme.textTheme.titleLarge),
            SegmentedButton<int>(
              segments: [
                for (final days in periodsInDays)
                  ButtonSegment(
                    value: days,
                    label: Text(l10n.last_x_days(days)),
                  ),
              ],
              selected: {selectedPeriodInDays},
              showSelectedIcon: false,
            ),
          ],
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            leading: Icon(
              Icons.info_outline,
              color: theme.colorScheme.onSecondaryContainer,
            ),
            title: Text(
              l10n.sample_data_analytics_are_not_collected_yet,
              style: TextStyle(color: theme.colorScheme.onSecondaryContainer),
            ),
          ),
        ),
      ],
    );
  }
}
