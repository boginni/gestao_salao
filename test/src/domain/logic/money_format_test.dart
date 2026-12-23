import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_salao/src/domain/logic/money_format.dart';

void main() {
  const moneyFormat = MoneyFormat();

  test('given cents '
      'when shown '
      'then they read as Brazilian reais with grouped thousands', () {
    expect(moneyFormat.toDisplay(0), r'R$ 0,00');
    expect(moneyFormat.toDisplay(8050), r'R$ 80,50');
    expect(moneyFormat.toDisplay(123456789), r'R$ 1.234.567,89');
  });

  test('given cents '
      'when made editable '
      'then they have a comma and no symbol', () {
    expect(moneyFormat.toEditable(8005), '80,05');
  });

  test('given prices typed in the usual ways '
      'when parsed '
      'then they become cents', () {
    expect(moneyFormat.parseCents('80'), 8000);
    expect(moneyFormat.parseCents('80,5'), 8050);
    expect(moneyFormat.parseCents('80,50'), 8050);
    expect(moneyFormat.parseCents('80.50'), 8050);
    expect(moneyFormat.parseCents('1.234,56'), 123456);
    expect(moneyFormat.parseCents('1.234'), 123400);
    expect(moneyFormat.parseCents(' 0,99 '), 99);
  });

  test('given text that is not a price '
      'when parsed '
      'then it is null', () {
    expect(moneyFormat.parseCents(''), isNull);
    expect(moneyFormat.parseCents('abc'), isNull);
    expect(moneyFormat.parseCents('-10'), isNull);
    expect(moneyFormat.parseCents(','), isNull);
  });

  test('given a price '
      'when made editable and parsed again '
      'then it is the same cents', () {
    expect(moneyFormat.parseCents(moneyFormat.toEditable(12345)), 12345);
  });
}
