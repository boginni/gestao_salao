import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_salao/src/domain/logic/pricing_prototype_format.dart';

void main() {
  const pricingFormat = PricingPrototypeFormat();

  test('given 60 ml used of a 1000 ml bottle bought for 40,00 '
      'when the cost of use is worked out '
      'then it is 2,40', () {
    final costCents = pricingFormat.costOfUseCents(
      typedPurchasePrice: '40,00',
      typedContentAmount: '1000',
      typedAmountUsed: '60',
    );

    expect(costCents, 240);
  });

  test('given an empty package '
      'when the cost of use is worked out '
      'then there is none', () {
    final costCents = pricingFormat.costOfUseCents(
      typedPurchasePrice: '40,00',
      typedContentAmount: '0',
      typedAmountUsed: '60',
    );

    expect(costCents, isNull);
  });

  test('given a cost of 40,00 with 30% operational and 20% profit '
      'when the prices are worked out '
      'then the cost is the other 50% of the suggested price', () {
    final minimumPriceCents = pricingFormat.minimumPriceCents(
      typedCost: '40,00',
      typedOperationalMargin: '30',
    );
    final suggestedPriceCents = pricingFormat.suggestedPriceCents(
      typedCost: '40,00',
      typedOperationalMargin: '30',
      typedProfitMargin: '20',
    );

    expect(minimumPriceCents, 5715);
    expect(suggestedPriceCents, 8000);
  });

  test('given margins adding up to 100% '
      'when the suggested price is worked out '
      'then there is none', () {
    final suggestedPriceCents = pricingFormat.suggestedPriceCents(
      typedCost: '40,00',
      typedOperationalMargin: '60',
      typedProfitMargin: '40',
    );

    expect(suggestedPriceCents, isNull);
  });
}
