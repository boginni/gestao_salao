import '../../domain/dto/params/invoice_issuing_params.dart';

/// Missing or mistyped ids become empty, for the repository to refuse.
class InvoiceIssuingParamsJsonFormat {
  const InvoiceIssuingParamsJsonFormat();

  InvoiceIssuingParams fromJson(Map<String, dynamic> json) {
    return InvoiceIssuingParams(
      legalEntityId: textOf(json['legalEntityId']),
      clientId: textOf(json['clientId']),
      catalogItemId: textOf(json['catalogItemId']),
    );
  }

  String textOf(Object? jsonValue) => jsonValue is String ? jsonValue : '';
}
