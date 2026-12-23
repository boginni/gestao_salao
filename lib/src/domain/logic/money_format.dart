/// Money as typed and shown in Brazil (`R$ 1.234,56`), kept as whole cents.
class MoneyFormat {
  const MoneyFormat({this.currencySymbol = r'R$'});

  final String currencySymbol;

  static final _allowedCharacters = RegExp(r'^[0-9.,\s]+$');

  /// `R$ 1.234,56` for 123456.
  String toDisplay(int cents) {
    final isNegative = cents < 0;
    final absoluteCents = cents.abs();
    final reais = '${absoluteCents ~/ 100}';
    final centsPart = '${absoluteCents % 100}'.padLeft(2, '0');
    final groupedReais = StringBuffer();

    for (var position = 0; position < reais.length; position++) {
      final digitsLeft = reais.length - position;
      final needsGroupSeparator = position > 0 && digitsLeft % 3 == 0;

      if (needsGroupSeparator) {
        groupedReais.write('.');
      }

      groupedReais.write(reais[position]);
    }

    final sign = isNegative ? '-' : '';

    return '$sign$currencySymbol $groupedReais,$centsPart';
  }

  /// `1234,56` for editing: digits and a comma, no grouping or symbol.
  String toEditable(int cents) {
    final centsPart = '${cents % 100}'.padLeft(2, '0');

    return '${cents ~/ 100},$centsPart';
  }

  /// Reads `80`, `80,5`, `1.234,56` or `80.50` as cents: the last comma or
  /// dot followed by one or two digits is the decimal mark, others group
  /// thousands. Null when it isn't a price.
  int? parseCents(String typedPrice) {
    final text = typedPrice.trim();

    final hasOnlyPriceCharacters = _allowedCharacters.hasMatch(text);
    final isNotPrice = text.isEmpty || hasOnlyPriceCharacters == false;

    if (isNotPrice) {
      return null;
    }

    final compactText = text.replaceAll(RegExp(r'\s'), '');
    final decimalMarkIndex = compactText.lastIndexOf(RegExp('[.,]'));
    final digitsAfterMark = decimalMarkIndex < 0
        ? 0
        : compactText.length - decimalMarkIndex - 1;
    final hasDecimals = digitsAfterMark == 1 || digitsAfterMark == 2;
    final wholePart = hasDecimals
        ? compactText.substring(0, decimalMarkIndex)
        : compactText;
    final decimalPart = hasDecimals
        ? compactText.substring(decimalMarkIndex + 1).padRight(2, '0')
        : '00';
    final wholeDigits = wholePart.replaceAll(RegExp('[.,]'), '');

    if (wholeDigits.isEmpty && hasDecimals == false) {
      return null;
    }

    final reais = int.tryParse(wholeDigits.isEmpty ? '0' : wholeDigits);
    final cents = int.tryParse(decimalPart);

    if (reais == null || cents == null) {
      return null;
    }

    return reais * 100 + cents;
  }
}
