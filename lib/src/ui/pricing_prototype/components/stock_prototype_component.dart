import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/logic/money_format.dart';
import 'prototype_result_widget.dart';
import 'prototype_section_widget.dart';

class StockPrototypeComponent extends StatelessWidget {
  const StockPrototypeComponent({
    super.key,
    this.moneyFormat = const MoneyFormat(),
  });

  final MoneyFormat moneyFormat;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return PrototypeSectionWidget(
      title: l10n.stock_and_bulk,
      explanation: l10n.stock_is_counted_in_the_products_measure,
      children: [
        PrototypeResultWidget(
          result: l10n.minimum_stock,
          meaning: l10n.with_x_left_and_a_minimum_of_y_it_warns_to_buy(
            '1800 ml',
            '2000 ml',
          ),
        ),
        PrototypeResultWidget(
          result: l10n.bulk,
          meaning: l10n.a_gallon_bought_for_x_split_into_bottles_costs_y_each(
            moneyFormat.toDisplay(15000),
            moneyFormat.toDisplay(3000),
          ),
        ),
      ],
    );
  }
}
