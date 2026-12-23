/// Turns Trinks' values into the ones Gestão Salão keeps.
class TrinksValueFormat {
  const TrinksValueFormat();

  static final _nonDigits = RegExp(r'\D');

  /// Trinks sends reais as decimals; 0 for none or below 0.
  int centsFromReais(num? reais) {
    final cents = ((reais ?? 0) * 100).round();

    return cents < 0 ? 0 : cents;
  }

  String digitsOf(String? text) {
    return (text ?? '').replaceAll(_nonDigits, '');
  }

  /// The first of `[{ddi, ddd, telefone}]` as DDD and number.
  String firstPhoneOf(List<dynamic>? phones) {
    final firstPhone = phones?.whereType<Map<String, dynamic>>().firstOrNull;

    if (firstPhone == null) {
      return '';
    }

    final areaCode = digitsOf('${firstPhone['ddd'] ?? ''}');
    final number = digitsOf('${firstPhone['telefone'] ?? ''}');

    return '$areaCode$number';
  }
}
