/// The CPF check digits: each of the first nine digits weighted from 10
/// down, then the first ten from 11 down.
class CpfFormat {
  const CpfFormat();

  static final _nonDigits = RegExp(r'\D');
  static final _shape = RegExp(r'^[0-9]{11}$');

  /// Digits only.
  String normalize(String cpf) {
    return cpf.replaceAll(_nonDigits, '');
  }

  /// `123.456.789-09` for eleven digits; anything else as it is.
  String toDisplay(String cpf) {
    if (_shape.hasMatch(cpf) == false) {
      return cpf;
    }

    return '${cpf.substring(0, 3)}.${cpf.substring(3, 6)}'
        '.${cpf.substring(6, 9)}-${cpf.substring(9)}';
  }

  /// [cpf] must be normalized.
  bool isValid(String cpf) {
    if (_shape.hasMatch(cpf) == false) {
      return false;
    }

    final isOneRepeatedDigit = cpf.split('').toSet().length == 1;

    if (isOneRepeatedDigit) {
      return false;
    }

    final firstDigit = checkDigit(cpf.substring(0, 9));
    final secondDigit = checkDigit(cpf.substring(0, 10));

    return cpf.endsWith('$firstDigit$secondDigit');
  }

  int checkDigit(String digits) {
    var weightedSum = 0;
    final firstWeight = digits.length + 1;

    for (var position = 0; position < digits.length; position++) {
      weightedSum += int.parse(digits[position]) * (firstWeight - position);
    }

    final remainder = weightedSum % 11;

    return remainder < 2 ? 0 : 11 - remainder;
  }
}
