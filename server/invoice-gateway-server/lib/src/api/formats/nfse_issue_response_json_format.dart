import 'dart:convert';

import 'package:invoice_gateway_core/invoice_gateway_core.dart';

class NfseIssueResponseJsonFormat {
  const NfseIssueResponseJsonFormat();

  Map<String, dynamic> toJson(NfseIssueResponseEntity response) {
    return switch (response) {
      NfseIssuedResponseEntity(:final nfse) => {
        'status': 'issued',
        'dpsId': response.dpsId,
        'nfse': {
          'accessKey': nfse.accessKey,
          'number': nfse.number,
          'processedAt': nfse.processedAt.toIso8601String(),
          'xml': nfse.xml,
          'danfsePdfBase64': base64Encode(nfse.danfsePdf),
        },
        'exchange': exchangeToJson(response.exchange),
      },
      DpsRejectedResponseEntity(:final errors) => {
        'status': 'rejected',
        'dpsId': response.dpsId,
        'errors': [
          for (final error in errors)
            {
              'code': error.code,
              'description': error.description,
              'complement': error.complement,
            },
        ],
        'exchange': exchangeToJson(response.exchange),
      },
    };
  }

  Map<String, dynamic> exchangeToJson(AuthorityExchangeEntity exchange) {
    return {'request': exchange.request, 'response': exchange.response};
  }
}
