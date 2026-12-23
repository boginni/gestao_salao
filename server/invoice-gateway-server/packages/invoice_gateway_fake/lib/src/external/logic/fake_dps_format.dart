/// A few of the official checks on a DPS, enough to see rejections. The codes
/// are the fake's own, not the official ones.
class FakeDpsFormat {
  const FakeDpsFormat();

  static final _cnpjShape = RegExp(r'^[0-9A-Z]{12}[0-9]{2}$');
  static final _municipalityCodeShape = RegExp(r'^[0-9]{7}$');
  static final _seriesShape = RegExp(r'^[0-9]{1,5}$');
  static final _numberShape = RegExp(r'^[1-9][0-9]{0,14}$');
  static final _nationalTaxCodeShape = RegExp(r'^[0-9]{6}$');
  static final _cpfShape = RegExp(r'^[0-9]{11}$');

  List<Map<String, dynamic>> findErrors(Map<String, dynamic> infDps) {
    final provider = mapAt(infDps, 'prest');
    final service = mapAt(infDps, 'serv');
    final serviceCode = mapAt(service, 'cServ');
    final taker = infDps['toma'];
    final serviceAmount = mapAt(mapAt(infDps, 'valores'), 'vServPrest');

    final isCnpjInvalid = !_cnpjShape.hasMatch('${provider['CNPJ']}');
    final isMunicipalityInvalid = !_municipalityCodeShape.hasMatch(
      '${infDps['cLocEmi']}',
    );
    final isSeriesInvalid = !_seriesShape.hasMatch('${infDps['serie']}');
    final isNumberInvalid = !_numberShape.hasMatch('${infDps['nDPS']}');
    final isNationalTaxCodeInvalid = !_nationalTaxCodeShape.hasMatch(
      '${serviceCode['cTribNac']}',
    );
    final isDescriptionEmpty = '${serviceCode['xDescServ'] ?? ''}'
        .trim()
        .isEmpty;
    final isAmountNotPositive =
        (double.tryParse('${serviceAmount['vServ']}') ?? 0) <= 0;
    final isTakerCpfInvalid =
        taker is Map<String, dynamic> && !_cpfShape.hasMatch('${taker['CPF']}');

    return [
      if (isCnpjInvalid) error('FAKE-001', 'CNPJ do prestador inválido.'),
      if (isMunicipalityInvalid)
        error('FAKE-002', 'Município emissor inválido.'),
      if (isSeriesInvalid) error('FAKE-003', 'Série da DPS inválida.'),
      if (isNumberInvalid) error('FAKE-004', 'Número da DPS inválido.'),
      if (isNationalTaxCodeInvalid)
        error('FAKE-005', 'Código de tributação nacional inválido.'),
      if (isDescriptionEmpty) error('FAKE-006', 'Descrição do serviço vazia.'),
      if (isAmountNotPositive)
        error('FAKE-007', 'Valor do serviço deve ser maior que zero.'),
      if (isTakerCpfInvalid) error('FAKE-008', 'CPF do tomador inválido.'),
    ];
  }

  Map<String, dynamic> error(String code, String description) {
    return {'Codigo': code, 'Descricao': description, 'Complemento': ''};
  }

  Map<String, dynamic> mapAt(Map<String, dynamic> parent, String tag) {
    final child = parent[tag];

    return child is Map<String, dynamic> ? child : const <String, dynamic>{};
  }
}
