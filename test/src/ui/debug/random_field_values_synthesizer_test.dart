import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_salao/src/domain/logic/cnpj_format.dart';
import 'package:gestao_salao/src/ui/debug/random_field_values_synthesizer.dart';

/// The classic CPF rule, written apart from the synthesizer's.
bool isValidCpf(String cpf) {
  int checkDigit(String characters) {
    var sum = 0;
    for (var position = 0; position < characters.length; position++) {
      sum +=
          int.parse(characters[position]) * (characters.length + 1 - position);
    }
    final remainder = sum % 11;
    return remainder < 2 ? 0 : 11 - remainder;
  }

  final first = checkDigit(cpf.substring(0, 9));
  final second = checkDigit(cpf.substring(0, 10));

  return cpf.length == 11 && cpf.endsWith('$first$second');
}

void main() {
  final synthesizer = RandomFieldValuesSynthesizer(Random(42));
  const cnpjFormat = CnpjFormat();

  test('given many random CNPJs, letters allowed '
      'when they are checked '
      'then every one passes the check digits', () {
    final cnpjs = List.generate(500, (_) => synthesizer.cnpj());

    expect(cnpjs.where((cnpj) => !cnpjFormat.isValid(cnpj)), isEmpty);
    expect(cnpjs.any((cnpj) => RegExp('[A-Z]').hasMatch(cnpj)), isTrue);
  });

  test('given many random CPFs '
      'when they are checked by an independent rule '
      'then every one is valid', () {
    final cpfs = List.generate(500, (_) => synthesizer.cpf());

    expect(cpfs.where((cpf) => !isValidCpf(cpf)), isEmpty);
  });

  test('given random emails, phones and addresses '
      'when they are made '
      'then emails stay at example.com and the shapes are right', () {
    for (var attempt = 0; attempt < 100; attempt++) {
      final address = synthesizer.address();

      expect(synthesizer.email(), endsWith('@example.com'));
      expect(synthesizer.phone(), matches(r'^\(\d{2}\) 9\d{4}-\d{4}$'));
      expect(address.postalCode, matches(r'^\d{8}$'));
      expect(address.state, matches(r'^[A-Z]{2}$'));
      expect(address.number, isNotEmpty);
    }
  });
}
