import 'package:test/test.dart';
import 'package:trinks_import/src/domain/logic/trinks_value_format.dart';

void main() {
  const valueFormat = TrinksValueFormat();

  test('given reais with float noise, none and below 0 '
      'when they become cents '
      'then they are rounded, 0 and 0', () {
    expect(valueFormat.centsFromReais(19.99), 1999);
    expect(valueFormat.centsFromReais(null), 0);
    expect(valueFormat.centsFromReais(-5), 0);
  });

  test('given no phones '
      'when the first phone is read '
      'then it is empty', () {
    expect(valueFormat.firstPhoneOf(null), isEmpty);
    expect(valueFormat.firstPhoneOf([]), isEmpty);
  });
}
