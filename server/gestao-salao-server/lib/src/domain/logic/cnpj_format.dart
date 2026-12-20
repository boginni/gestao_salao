/// The CNPJ check digits, letters included (IN RFB 2.229/2024): each
/// character counts as its code minus 48, so `0`–`9` keep their value and
/// `A`–`Z` count 17–42.
class CnpjFormat {
  const CnpjFormat({
    this.firstDigitWeights = const [5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2],
    this.secondDigitWeights = const [6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2],
  });

  final List<int> firstDigitWeights;

  final List<int> secondDigitWeights;

  static final _punctuation = RegExp(r'[.\-/\s]');
  static final _shape = RegExp(r'^[0-9A-Z]{12}[0-9]{2}$');

  /// Capital letters, without dots, dashes, slashes or spaces.
  String normalize(String cnpj) {
    return cnpj.toUpperCase().replaceAll(_punctuation, '');
  }

  /// [cnpj] must be normalized.
  bool isValid(String cnpj) {
    final hasCnpjShape = _shape.hasMatch(cnpj);

    if (hasCnpjShape == false) {
      return false;
    }

    final isOneRepeatedCharacter = cnpj.split('').toSet().length == 1;

    if (isOneRepeatedCharacter) {
      return false;
    }

    final base = cnpj.substring(0, 12);
    final firstDigit = checkDigit(base, firstDigitWeights);
    final secondDigit = checkDigit('$base$firstDigit', secondDigitWeights);

    return cnpj.endsWith('$firstDigit$secondDigit');
  }

  int checkDigit(String characters, List<int> weights) {
    var weightedSum = 0;

    for (var position = 0; position < weights.length; position++) {
      final characterValue = characters.codeUnitAt(position) - 48;

      weightedSum += characterValue * weights[position];
    }

    final remainder = weightedSum % 11;

    return remainder < 2 ? 0 : 11 - remainder;
  }
}
