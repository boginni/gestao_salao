import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../components/analytics_prototype_view.dart';

class AnalyticsPrototypePage extends StatelessWidget {
  const AnalyticsPrototypePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.analytics)),
      body: const AnalyticsPrototypeView(),
    );
  }
}
