/// The serv: what was provided, and where.
class DpsServiceEntity {
  const DpsServiceEntity({
    required this.municipalityCode,
    required this.nationalTaxCode,
    required this.description,
  });

  /// The cLocPrestacao: IBGE code of where the service was provided.
  final String municipalityCode;

  /// The cTribNac: six digits from the national service list.
  final String nationalTaxCode;

  /// The xDescServ.
  final String description;
}
