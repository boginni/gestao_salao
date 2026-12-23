import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/logic/money_format.dart';
import '../controllers/pricing_prototype_store.dart';
import 'pricing_prototype_results_component.dart';
import 'prototype_section_widget.dart';

class PricingPrototypeComponent extends StatelessWidget {
  const PricingPrototypeComponent({
    super.key,
    required this.store,
    this.moneyFormat = const MoneyFormat(),
  });

  final PricingPrototypeStore store;

  final MoneyFormat moneyFormat;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return PrototypeSectionWidget(
      title: l10n.pricing,
      explanation: l10n.margins_are_shares_of_the_selling_price,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            SizedBox(
              width: 200,
              child: TextField(
                controller: store.costController,
                decoration: InputDecoration(
                  labelText: l10n.cost,
                  helperText: l10n.purchase_price_or_what_a_service_uses,
                  helperMaxLines: 2,
                  prefixText: '${moneyFormat.currencySymbol} ',
                ),
              ),
            ),
            SizedBox(
              width: 200,
              child: TextField(
                controller: store.operationalMarginController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.operational_margin_percent,
                  helperText:
                      l10n.such_as_rent_power_and_the_professionals_share,
                  helperMaxLines: 2,
                ),
              ),
            ),
            SizedBox(
              width: 200,
              child: TextField(
                controller: store.profitMarginController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.profit_margin_percent,
                  helperText: l10n.what_is_left_for_the_salon,
                  helperMaxLines: 2,
                ),
              ),
            ),
          ],
        ),
        PricingPrototypeResultsComponent(store: store),
      ],
    );
  }
}
