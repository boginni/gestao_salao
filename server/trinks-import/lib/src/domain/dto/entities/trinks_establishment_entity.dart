/// A salon of the Trinks account whose API key is used.
class TrinksEstablishmentEntity {
  const TrinksEstablishmentEntity({
    required this.id,
    required this.name,
    required this.cnpj,
  });

  /// What Trinks calls `estabelecimentoId`.
  final String id;

  final String name;

  final String cnpj;
}
