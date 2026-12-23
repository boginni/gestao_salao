import 'package:invoice_gateway_core/invoice_gateway_core.dart';

/// The DPS with the official tags, in the restricted (test) environment.
class FakeDpsJsonFormat {
  const FakeDpsJsonFormat({
    this.idFormat = const DpsIdFormat(),
    this.applicationVersion = 'invoice-gateway-0.1.0',
  });

  final DpsIdFormat idFormat;

  final String applicationVersion;

  Map<String, dynamic> toJson(DpsEntity dps) {
    final taker = dps.taker;

    return {
      'infDPS': {
        '@Id': idFormat.format(dps),
        'tpAmb': '2',
        'dhEmi': timestamp(dps.issuedAt),
        'verAplic': applicationVersion,
        'serie': dps.series,
        'nDPS': '${dps.number}',
        'dCompet': timestamp(dps.competenceDate).substring(0, 10),
        'tpEmit': '1',
        'cLocEmi': dps.issuingMunicipalityCode,
        'prest': providerToJson(dps.provider),
        if (taker != null) 'toma': takerToJson(taker),
        'serv': serviceToJson(dps.service),
        'valores': {
          'vServPrest': {'vServ': decimal(dps.serviceAmountCents)},
          'trib': {
            'tribMun': {'tribISSQN': '1', 'tpRetISSQN': '1'},
            'totTrib': {'indTotTrib': '0'},
          },
        },
      },
    };
  }

  Map<String, dynamic> providerToJson(DpsProviderEntity provider) {
    final simplesNacionalOption = switch (provider.simplesNacionalStatus) {
      SimplesNacionalStatusEnum.notOptedIn => '1',
      SimplesNacionalStatusEnum.mei => '2',
      SimplesNacionalStatusEnum.microOrSmallBusiness => '3',
    };

    return {
      'CNPJ': provider.cnpj,
      'IM': provider.municipalRegistration,
      'regTrib': {'opSimpNac': simplesNacionalOption, 'regEspTrib': '0'},
    };
  }

  Map<String, dynamic> takerToJson(DpsTakerEntity taker) {
    return {'CPF': taker.cpf, 'xNome': taker.name, 'email': taker.email};
  }

  Map<String, dynamic> serviceToJson(DpsServiceEntity service) {
    return {
      'locPrest': {'cLocPrestacao': service.municipalityCode},
      'cServ': {
        'cTribNac': service.nationalTaxCode,
        'xDescServ': service.description,
      },
    };
  }

  /// UTC, with the `+00:00` offset the official layout asks for.
  String timestamp(DateTime moment) {
    return '${moment.toUtc().toIso8601String().substring(0, 19)}+00:00';
  }

  String decimal(int cents) {
    final reais = cents ~/ 100;
    final centsPart = '${cents % 100}'.padLeft(2, '0');

    return '$reais.$centsPart';
  }
}
