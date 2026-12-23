import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/logic/money_format.dart';
import '../../../domain/logic/pricing_prototype_format.dart';
import '../controllers/pricing_prototype_store.dart';
import 'prototype_result_widget.dart';
import 'prototype_section_widget.dart';

class MeasuresPrototypeComponent extends StatelessWidget {
  const MeasuresPrototypeComponent({
    super.key,
    required this.store,
    this.moneyFormat = const MoneyFormat(),
    this.pricingFormat = const PricingPrototypeFormat(),
  });

  final PricingPrototypeStore store;

  final MoneyFormat moneyFormat;

  final PricingPrototypeFormat pricingFormat;

  String costOfUseText(AppLocalizations l10n) {
    final costCents = pricingFormat.costOfUseCents(
      typedPurchasePrice: store.purchasePriceController.text,
      typedContentAmount: store.contentAmountController.text,
      typedAmountUsed: store.amountUsedController.text,
    );

    if (costCents == null) {
      return l10n.fill_in_every_number;
    }

    return l10n.cost_of_this_use_x(moneyFormat.toDisplay(costCents));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return PrototypeSectionWidget(
      title: l10n.measures_and_partial_use,
      explanation: l10n.a_session_can_use_part_of_a_package,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            SizedBox(
              width: 200,
              child: TextField(
                controller: store.purchasePriceController,
                decoration: InputDecoration(
                  labelText: l10n.purchase_price,
                  prefixText: '${moneyFormat.currencySymbol} ',
                ),
              ),
            ),
            SizedBox(
              width: 200,
              child: TextField(
                controller: store.contentAmountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.package_content_in_ml,
                ),
              ),
            ),
            SizedBox(
              width: 200,
              child: TextField(
                controller: store.amountUsedController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l10n.amount_used_in_ml),
              ),
            ),
          ],
        ),
        ListenableBuilder(
          listenable: Listenable.merge([
            store.purchasePriceController,
            store.contentAmountController,
            store.amountUsedController,
          ]),
          builder: (context, child) {
            return PrototypeResultWidget(
              result: costOfUseText(l10n),
              meaning: l10n.the_session_would_take_this_out_of_stock,
            );
          },
        ),
      ],
    );
  }
}
