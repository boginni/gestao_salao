import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../dto/params/object_signature_params.dart';

/// HMAC-SHA256 over the signed fields, one per line, as lowercase hex. The
/// caller's server and the bucket server hold the same [signingKey].
class ObjectSignatureFormat {
  const ObjectSignatureFormat({required this.signingKey});

  final String signingKey;

  String signatureOf(ObjectSignatureParams params) {
    final signedText = [
      params.method,
      params.objectPath,
      params.contentType,
      '${params.maxSizeBytes}',
      '${params.expiresAtSeconds}',
    ].join('\n');
    final hmac = Hmac(sha256, utf8.encode(signingKey));

    return hmac.convert(utf8.encode(signedText)).toString();
  }

  /// Goes through every character whatever the first difference, so the time
  /// it takes doesn't tell how much of a guess was right.
  bool isSignatureOf(ObjectSignatureParams params, String sentSignature) {
    final expectedUnits = utf8.encode(signatureOf(params));
    final sentUnits = utf8.encode(sentSignature);
    var difference = sentUnits.length ^ expectedUnits.length;

    for (var position = 0; position < expectedUnits.length; position++) {
      final sentUnit = position < sentUnits.length ? sentUnits[position] : 0;

      difference |= sentUnit ^ expectedUnits[position];
    }

    return difference == 0;
  }
}
