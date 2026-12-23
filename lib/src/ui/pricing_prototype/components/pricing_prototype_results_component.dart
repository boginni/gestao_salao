import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/logic/money_format.dart';
import '../../../domain/logic/pricing_prototype_format.dart';
import '../controllers/pricing_prototype_store.dart';
import 'prototype_result_widget.dart';

/// The prices worked out from the pricing fields, again on each keystroke.
class PricingPrototypeResultsComponent extends StatelessWidget {
  const PricingPrototypeResultsComponent({
    super.key,
    required this.store,
    this.moneyFormat = const MoneyFormat(),
    this.pricingFormat = const PricingPrototypeFormat(),
  });

  final PricingPrototypeStore store;

  final MoneyFormat moneyFormat;

  final PricingPrototypeFormat pricingFormat;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: Listenable.merge([
        store.costController,
        store.operationalMarginController,
        store.profitMarginController,
      ]),
      builder: (context, child) {
        final costCents = moneyFormat.parseCents(store.costController.text);
        final minimumPriceCents = pricingFormat.minimumPriceCents(
          typedCost: store.costController.text,
          typedOperationalMargin: store.operationalMarginController.text,
        );
        final suggestedPriceCents = pricingFormat.suggestedPriceCents(
          typedCost: store.costController.text,
          typedOperationalMargin: store.operationalMarginController.text,
          typedProfitMargin: store.profitMarginController.text,
        );

        if (costCents == null || minimumPriceCents == null) {
          return Text(l10n.fill_in_every_number_with_margins_under_100);
        }

        if (suggestedPriceCents == null) {
          return Text(l10n.fill_in_every_number_with_margins_under_100);
        }

        final costText = moneyFormat.toDisplay(costCents);
        final minimumPriceText = moneyFormat.toDisplay(minimumPriceCents);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            PrototypeResultWidget(
              result: l10n.minimum_price_x(minimumPriceText),
              meaning: l10n.covers_the_cost_and_the_operation_with_no_profit,
            ),
            PrototypeResultWidget(
              result: l10n.suggested_price_x(
                moneyFormat.toDisplay(suggestedPriceCents),
              ),
              meaning: l10n.covers_the_cost_the_operation_and_the_profit,
            ),
            Text(l10n.selling_at_cost, style: textTheme.titleMedium),
            Text(
              l10n.selling_at_cost_can_mean_x_or_y(costText, minimumPriceText),
            ),
          ],
        );
      },
    );
  }
}
