/// What the invoice gateway answered, as it came.
class InvoiceGatewayAnswerEntity {
  const InvoiceGatewayAnswerEntity({
    required this.statusCode,
    required this.requestBody,
    required this.responseBody,
  });

  final int statusCode;

  final String requestBody;

  final String responseBody;
}
