import 'money_format.dart';

/// The prices the Prototypes page works out from what is typed; an idea,
/// not yet a rule of the system. Margins are whole percents of the selling
/// price. Each method is null when a number is missing or makes no sense.
class PricingPrototypeFormat {
  const PricingPrototypeFormat({this.moneyFormat = const MoneyFormat()});

  final MoneyFormat moneyFormat;

  /// The share of the purchase price that [typedAmountUsed] of a package
  /// holding [typedContentAmount] costs.
  int? costOfUseCents({
    required String typedPurchasePrice,
    required String typedContentAmount,
    required String typedAmountUsed,
  }) {
    final purchasePriceCents = moneyFormat.parseCents(typedPurchasePrice);
    final contentAmount = int.tryParse(typedContentAmount.trim()) ?? 0;
    final amountUsed = int.tryParse(typedAmountUsed.trim());

    if (purchasePriceCents == null || amountUsed == null) {
      return null;
    }

    if (contentAmount <= 0) {
      return null;
    }

    return (purchasePriceCents * amountUsed / contentAmount).round();
  }

  /// The price that pays the cost and the operation, with no profit.
  int? minimumPriceCents({
    required String typedCost,
    required String typedOperationalMargin,
  }) {
    return priceCents(
      typedCost: typedCost,
      typedMargins: [typedOperationalMargin],
    );
  }

  int? suggestedPriceCents({
    required String typedCost,
    required String typedOperationalMargin,
    required String typedProfitMargin,
  }) {
    return priceCents(
      typedCost: typedCost,
      typedMargins: [typedOperationalMargin, typedProfitMargin],
    );
  }

  int? priceCents({
    required String typedCost,
    required List<String> typedMargins,
  }) {
    final costCents = moneyFormat.parseCents(typedCost);
    final marginsPercent = typedMargins.map(
      (typedMargin) => int.tryParse(typedMargin.trim()),
    );

    final isAnyMarginMissing = marginsPercent.contains(null);

    if (costCents == null || isAnyMarginMissing) {
      return null;
    }

    final costPercent =
        100 - marginsPercent.fold(0, (sum, margin) => sum + margin!);

    if (costPercent <= 0) {
      return null;
    }

    return (costCents * 100 / costPercent).ceil();
  }
}
