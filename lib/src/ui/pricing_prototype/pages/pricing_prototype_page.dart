import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../components/ideas_prototype_component.dart';
import '../components/measures_prototype_component.dart';
import '../components/pricing_prototype_component.dart';
import '../components/stock_prototype_component.dart';
import '../controllers/pricing_prototype_store.dart';

class PricingPrototypePage extends StatelessWidget {
  const PricingPrototypePage({
    super.key,
    required this.store,
    this.maxWidth = 840,
  });

  final PricingPrototypeStore store;

  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.measures_and_pricing)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              MeasuresPrototypeComponent(store: store),
              const SizedBox(height: 32),
              PricingPrototypeComponent(store: store),
              const SizedBox(height: 32),
              const StockPrototypeComponent(),
              const SizedBox(height: 32),
              const IdeasPrototypeComponent(),
            ],
          ),
        ),
      ),
    );
  }
}
