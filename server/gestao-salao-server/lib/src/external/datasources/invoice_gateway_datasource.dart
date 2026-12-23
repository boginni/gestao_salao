import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../domain/dto/entities/invoice_gateway_answer_entity.dart';

/// The invoice gateway (`server/invoice-gateway-server`), which talks to the
/// tax authority. Any answer is given back as it came; only not reaching the
/// gateway throws.
class InvoiceGatewayDatasource {
  const InvoiceGatewayDatasource(
    this.client, {
    required this.baseUrl,
    required this.apiKey,
    this.timeout = const Duration(seconds: 30),
  });

  final http.Client client;

  final String baseUrl;

  final String apiKey;

  final Duration timeout;

  Future<InvoiceGatewayAnswerEntity> issueNfse(
    Map<String, dynamic> dpsJson,
  ) async {
    final requestBody = jsonEncode(dpsJson);
    final response = await client
        .post(
          Uri.parse('$baseUrl/nfse'),
          headers: {'content-type': 'application/json', 'x-api-key': apiKey},
          body: requestBody,
        )
        .timeout(timeout);

    return InvoiceGatewayAnswerEntity(
      statusCode: response.statusCode,
      requestBody: requestBody,
      responseBody: utf8.decode(response.bodyBytes),
    );
  }
}
