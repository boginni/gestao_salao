import 'dart:convert';

import 'package:shelf/shelf.dart';

/// Lets in only callers that send the gateway's key in `x-api-key`. It knows
/// no users: the caller already decided who may issue for which CNPJ.
class ApiKeyController {
  const ApiKeyController({required this.acceptedApiKey});

  final String acceptedApiKey;

  Handler requireKnownCaller(Handler innerHandler) {
    return (request) {
      final sentApiKey = request.headers['x-api-key'] ?? '';
      final isKnownCaller = isSameKey(sentApiKey, acceptedApiKey);

      if (isKnownCaller) {
        return innerHandler(request);
      }

      return Response.unauthorized('');
    };
  }

  /// Goes through every character whatever the first difference, so the time
  /// it takes doesn't tell how much of a guess was right.
  bool isSameKey(String sentApiKey, String expectedApiKey) {
    final sentUnits = utf8.encode(sentApiKey);
    final expectedUnits = utf8.encode(expectedApiKey);
    var difference = sentUnits.length ^ expectedUnits.length;

    for (var position = 0; position < expectedUnits.length; position++) {
      final sentUnit = position < sentUnits.length ? sentUnits[position] : 0;

      difference |= sentUnit ^ expectedUnits[position];
    }

    return difference == 0;
  }
}
