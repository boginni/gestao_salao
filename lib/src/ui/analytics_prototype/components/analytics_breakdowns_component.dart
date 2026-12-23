import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';

/// The breakdown cards: one under the other on a phone or tablet, side by
/// side from desktop up.
class AnalyticsBreakdownsComponent extends StatelessWidget {
  const AnalyticsBreakdownsComponent({super.key, required this.breakdowns});

  final List<Widget> breakdowns;

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayoutWidget(
      phone: (context) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: breakdowns,
        );
      },
      desktop: (context) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
            for (final breakdown in breakdowns) Expanded(child: breakdown),
          ],
        );
      },
    );
  }
}
