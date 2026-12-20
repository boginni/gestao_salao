import 'package:gestao_salao/src/domain/logic/cnpj_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const format = CnpjFormat();

  test('given the Receita example with letters '
      'when it is checked '
      'then it is valid', () {
    expect(format.isValid(format.normalize('12.abc.345/01de-35')), isTrue);
  });

  test('given a CNPJ of digits only '
      'when it is checked '
      'then the classic rule still holds', () {
    expect(format.isValid(format.normalize('11.222.333/0001-81')), isTrue);
    expect(format.isValid(format.normalize('11.222.333/0001-82')), isFalse);
  });

  test('given a CNPJ of one repeated character or the wrong length '
      'when it is checked '
      'then it is invalid', () {
    expect(format.isValid('00000000000000'), isFalse);
    expect(format.isValid('1122233300018'), isFalse);
    expect(format.isValid('12ABC34501DEAB'), isFalse);
  });

  test('given a normalized CNPJ '
      'when it is shown '
      'then it gets dots, slash and dash', () {
    expect(format.toDisplay('12ABC34501DE35'), '12.ABC.345/01DE-35');
    expect(format.toDisplay('not a cnpj'), 'not a cnpj');
  });
}
