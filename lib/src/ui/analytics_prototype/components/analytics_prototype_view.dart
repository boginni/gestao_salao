import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../workspace_shell/components/workspace_module_scroll_component.dart';
import '../records/analytics_count_record.dart';
import '../records/analytics_sample_record.dart';
import 'analytics_breakdown_component.dart';
import 'analytics_breakdowns_component.dart';
import 'analytics_header_component.dart';
import 'analytics_stat_tile.dart';
import 'analytics_stats_component.dart';
import 'analytics_views_chart_component.dart';

/// The analytics module, laid out with sample numbers: nothing is collected
/// yet, so there's no store or controller.
class AnalyticsPrototypeView extends StatelessWidget {
  const AnalyticsPrototypeView({
    super.key,
    this.sample = const AnalyticsSampleRecord(),
    this.periodsInDays = const [7, 30, 90],
    this.maxWidth = 1080,
  });

  final AnalyticsSampleRecord sample;

  final List<int> periodsInDays;

  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final numberFormat = NumberFormat.decimalPattern(locale);
    final percentFormat = NumberFormat.decimalPercentPattern(
      locale: locale,
      decimalDigits: 1,
    );
    final sourceCounts = [
      for (final source in sample.visitorsBySource.keys)
        AnalyticsCountRecord(
          label: source,
          count: sample.visitorsBySource[source] ?? 0,
        ),

      AnalyticsCountRecord(
        label: l10n.direct_visits,
        count: sample.directVisitors,
      ),
    ];
    final cityCounts = [
      for (final city in sample.visitorsByCity.keys)
        AnalyticsCountRecord(
          label: city,
          count: sample.visitorsByCity[city] ?? 0,
        ),
    ];
    final contactButtonCounts = [
      for (final button in sample.contactClicksByButton.keys)
        AnalyticsCountRecord(
          label: button,
          count: sample.contactClicksByButton[button] ?? 0,
        ),

      AnalyticsCountRecord(
        label: l10n.phone_call,
        count: sample.phoneCallClicks,
      ),
    ];
    final pageViews = sample.viewsPerDay.fold(0, (sum, views) => sum + views);
    final visitors = sourceCounts.fold(0, (sum, row) => sum + row.count);
    final contactClicks = contactButtonCounts.fold(
      0,
      (sum, row) => sum + row.count,
    );

    return WorkspaceModuleScrollComponent(
      maxWidth: maxWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          AnalyticsHeaderComponent(
            periodsInDays: periodsInDays,
            selectedPeriodInDays: sample.periodInDays,
          ),
          AnalyticsStatsComponent(
            statTiles: [
              AnalyticsStatTile(
                label: l10n.page_views,
                formattedValue: numberFormat.format(pageViews),
              ),
              AnalyticsStatTile(
                label: l10n.visitors,
                formattedValue: numberFormat.format(visitors),
              ),
              AnalyticsStatTile(
                label: l10n.contact_us_clicks,
                formattedValue: numberFormat.format(contactClicks),
              ),
              AnalyticsStatTile(
                label: l10n.contact_rate,
                formattedValue: percentFormat.format(contactClicks / visitors),
              ),
            ],
          ),
          AnalyticsViewsChartComponent(viewsPerDay: sample.viewsPerDay),
          AnalyticsBreakdownsComponent(
            breakdowns: [
              AnalyticsBreakdownComponent(
                title: l10n.where_visitors_come_from,
                counts: sourceCounts,
              ),
              AnalyticsBreakdownComponent(
                title: l10n.visitor_cities,
                counts: cityCounts,
              ),
              AnalyticsBreakdownComponent(
                title: l10n.contact_us_clicks_by_button,
                counts: contactButtonCounts,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
