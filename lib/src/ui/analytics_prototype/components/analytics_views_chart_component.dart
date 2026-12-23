import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

/// Views per day as bars, one series: no legend; hovering a bar tells its
/// value.
class AnalyticsViewsChartComponent extends StatelessWidget {
  const AnalyticsViewsChartComponent({
    super.key,
    required this.viewsPerDay,
    this.chartHeight = 160,
  });

  final List<int> viewsPerDay;

  final double chartHeight;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final highestViews = viewsPerDay.fold(1, (highest, views) {
      return views > highest ? views : highest;
    });

    return Card.outlined(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
            Text(l10n.views_per_day, style: theme.textTheme.titleMedium),
            SizedBox(
              height: chartHeight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final views in viewsPerDay)
                    Expanded(
                      child: Tooltip(
                        message: l10n.x_views(views),
                        child: Container(
                          height: chartHeight * views / highestViews,
                          margin: const EdgeInsets.symmetric(horizontal: 1),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(4),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Divider(height: 1, color: theme.colorScheme.outlineVariant),
          ],
        ),
      ),
    );
  }
}
