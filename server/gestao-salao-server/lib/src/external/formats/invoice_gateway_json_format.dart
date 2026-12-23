import 'dart:convert';

import '../../domain/dto/entities/tax_regime_enum.dart';

/// The gateway's `POST /nfse` JSON (see its README), built from an
/// invoice's invoiceData copy and read back from its answers.
class InvoiceGatewayJsonFormat {
  const InvoiceGatewayJsonFormat();

  /// [issuedAt] in UTC; the competence date is its day.
  Map<String, dynamic> dpsFromInvoiceData(
    Map<String, dynamic> invoiceData, {
    required DateTime issuedAt,
  }) {
    final issuer = invoiceData['issuer'] as Map<String, dynamic>;
    final taker = invoiceData['taker'] as Map<String, dynamic>;
    final items = (invoiceData['items'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
    final takerCpf = taker['cpf'] as String;
    final hasTaker = takerCpf.isNotEmpty;
    final competenceDate = issuedAt.toIso8601String().substring(0, 10);
    final taxRegime =
        TaxRegimeEnum.values.asNameMap()[issuer['taxRegime']] ??
        TaxRegimeEnum.lucroPresumido;

    return {
      'series': invoiceData['series'],
      'number': invoiceData['number'],
      'issuedAt': issuedAt.toIso8601String(),
      'competenceDate': competenceDate,
      'issuingMunicipalityCode': issuer['municipalityCode'],
      'provider': {
        'cnpj': issuer['cnpj'],
        'municipalRegistration': issuer['municipalRegistration'],
        'simplesNacionalStatus': simplesNacionalStatusOf(taxRegime),
      },
      'taker': hasTaker
          ? {'cpf': takerCpf, 'name': taker['name'], 'email': taker['email']}
          : null,
      'service': {
        'municipalityCode': issuer['municipalityCode'],
        'nationalTaxCode': invoiceData['nationalTaxCode'],
        'description': items.map(serviceDescriptionOf).join('; '),
      },
      'serviceAmountCents': invoiceData['totalCents'],
    };
  }

  /// `Corte feminino - Inclui lavagem`, or the name alone.
  String serviceDescriptionOf(Map<String, dynamic> invoiceItem) {
    final name = invoiceItem['name'] as String;
    final description = invoiceItem['description'] as String;

    return description.isEmpty ? name : '$name - $description';
  }

  String simplesNacionalStatusOf(TaxRegimeEnum taxRegime) {
    return switch (taxRegime) {
      TaxRegimeEnum.mei => 'mei',
      TaxRegimeEnum.simplesNacional => 'microOrSmallBusiness',
      TaxRegimeEnum.lucroPresumido => 'notOptedIn',
      TaxRegimeEnum.lucroReal => 'notOptedIn',
    };
  }

  /// The `nfse` object of an issued answer, or empty when it can't be read.
  Map<String, dynamic> nfseOf(String responseBody) {
    final answer = objectOf(responseBody);
    final nfse = answer['nfse'];

    return nfse is Map<String, dynamic> ? nfse : {};
  }

  /// The `errors` of a rejected answer, or empty when they can't be read.
  List<dynamic> errorsOf(String responseBody) {
    final answer = objectOf(responseBody);
    final errors = answer['errors'];

    return errors is List<dynamic> ? errors : [];
  }

  Map<String, dynamic> objectOf(String responseBody) {
    try {
      final decodedBody = jsonDecode(responseBody);

      return decodedBody is Map<String, dynamic> ? decodedBody : {};
    } on FormatException catch (error) {
      return {'unreadableAnswer': error.message};
    }
  }
}
