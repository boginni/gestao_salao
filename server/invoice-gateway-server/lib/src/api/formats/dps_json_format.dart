import 'package:invoice_gateway_core/invoice_gateway_core.dart';

/// Missing or mistyped text and numbers become empty or zero, for the
/// authority to refuse. Null when a date or the Simples Nacional status can't
/// be read.
class DpsJsonFormat {
  const DpsJsonFormat();

  DpsEntity? fromJson(Map<String, dynamic> json) {
    final provider = mapOf(json['provider']);
    final takerJson = json['taker'];
    final service = mapOf(json['service']);
    final issuedAt = DateTime.tryParse(textOf(json['issuedAt']));
    final competenceDate = DateTime.tryParse(textOf(json['competenceDate']));
    final simplesNacionalStatus = SimplesNacionalStatusEnum.values
        .asNameMap()[provider['simplesNacionalStatus']];

    if (issuedAt == null || competenceDate == null) {
      return null;
    }

    if (simplesNacionalStatus == null) {
      return null;
    }

    return DpsEntity(
      series: textOf(json['series']),
      number: numberOf(json['number']),
      issuedAt: issuedAt,
      competenceDate: competenceDate,
      issuingMunicipalityCode: textOf(json['issuingMunicipalityCode']),
      provider: DpsProviderEntity(
        cnpj: textOf(provider['cnpj']),
        municipalRegistration: textOf(provider['municipalRegistration']),
        simplesNacionalStatus: simplesNacionalStatus,
      ),
      taker: takerJson is Map<String, dynamic> ? takerOf(takerJson) : null,
      service: DpsServiceEntity(
        municipalityCode: textOf(service['municipalityCode']),
        nationalTaxCode: textOf(service['nationalTaxCode']),
        description: textOf(service['description']),
      ),
      serviceAmountCents: numberOf(json['serviceAmountCents']),
    );
  }

  DpsTakerEntity takerOf(Map<String, dynamic> json) {
    return DpsTakerEntity(
      cpf: textOf(json['cpf']),
      name: textOf(json['name']),
      email: textOf(json['email']),
    );
  }

  Map<String, dynamic> mapOf(Object? jsonValue) {
    return jsonValue is Map<String, dynamic>
        ? jsonValue
        : const <String, dynamic>{};
  }

  String textOf(Object? jsonValue) => jsonValue is String ? jsonValue : '';

  int numberOf(Object? jsonValue) => jsonValue is int ? jsonValue : 0;
}
