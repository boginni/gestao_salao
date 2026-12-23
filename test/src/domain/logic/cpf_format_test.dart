import 'package:gestao_salao/src/domain/logic/cpf_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const format = CpfFormat();

  test('given a formatted valid CPF '
      'when it is normalized and checked '
      'then it is valid', () {
    expect(format.isValid(format.normalize('529.982.247-25')), isTrue);
  });

  test('given wrong check digits, one repeated digit or the wrong length '
      'when they are checked '
      'then they are invalid', () {
    expect(format.isValid('52998224726'), isFalse);
    expect(format.isValid('11111111111'), isFalse);
    expect(format.isValid('5299822472'), isFalse);
  });

  test('given eleven digits '
      'when shown '
      'then they read as 123.456.789-09', () {
    expect(const CpfFormat().toDisplay('12345678909'), '123.456.789-09');
  });

  test('given something that is not eleven digits '
      'when shown '
      'then it stays as it is', () {
    expect(const CpfFormat().toDisplay('123'), '123');
  });
}
