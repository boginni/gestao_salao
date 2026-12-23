import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';

/// The headline numbers: two by two on a phone, in one row when there's room.
class AnalyticsStatsComponent extends StatelessWidget {
  const AnalyticsStatsComponent({super.key, required this.statTiles});

  final List<Widget> statTiles;

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayoutWidget(
      phone: (context) {
        return Column(
          spacing: 8,
          children: [
            for (
              var firstOfRow = 0;
              firstOfRow < statTiles.length;
              firstOfRow += 2
            )
              Row(
                spacing: 8,
                children: [
                  for (final tile in statTiles.skip(firstOfRow).take(2))
                    Expanded(child: tile),
                ],
              ),
          ],
        );
      },
      tablet: (context) {
        return Row(
          spacing: 8,
          children: [
            for (final tile in statTiles) Expanded(child: tile),
          ],
        );
      },
    );
  }
}
