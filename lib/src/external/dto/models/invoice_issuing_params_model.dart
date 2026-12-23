import '../../../domain/dto/params/invoice_issuing_params.dart';

class InvoiceIssuingParamsModel extends InvoiceIssuingParams {
  const InvoiceIssuingParamsModel({
    required super.legalEntityId,
    required super.clientId,
    required super.catalogItemId,
  });

  factory InvoiceIssuingParamsModel.fromParams(InvoiceIssuingParams params) {
    return InvoiceIssuingParamsModel(
      legalEntityId: params.legalEntityId,
      clientId: params.clientId,
      catalogItemId: params.catalogItemId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'legalEntityId': legalEntityId,
      'clientId': clientId,
      'catalogItemId': catalogItemId,
    };
  }
}
