/// The toma when it's a consumer. A company taker (CNPJ) comes with
/// business-to-business invoices.
class DpsTakerEntity {
  const DpsTakerEntity({
    required this.cpf,
    required this.name,
    required this.email,
  });

  /// Eleven digits, without punctuation.
  final String cpf;

  final String name;

  /// May be empty.
  final String email;
}
