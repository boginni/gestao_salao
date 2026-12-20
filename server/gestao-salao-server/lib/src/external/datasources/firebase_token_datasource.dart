import 'dart:convert';

import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:http/http.dart' as http;

import '../../domain/dto/entities/verified_token_entity.dart';
import '../../domain/failures/invalid_token_failure.dart';
import '../stores/google_certificates_store.dart';

/// Checks Firebase ID tokens the way Firebase documents it for servers without
/// the Admin SDK: RS256, signed by one of Google's published certificates, for
/// this project. No service account is needed for this.
class FirebaseTokenDatasource {
  const FirebaseTokenDatasource(
    this.client, {
    required this.store,
    required this.projectId,
    this.certificatesUrl =
        'https://www.googleapis.com/robot/v1/metadata/x509/securetoken@system.gserviceaccount.com',
    this.fallbackCertificatesLifetime = const Duration(hours: 1),
  });

  final http.Client client;

  final GoogleCertificatesStore store;

  final String projectId;

  final String certificatesUrl;

  final Duration fallbackCertificatesLifetime;

  Future<VerifiedTokenEntity> verify(String token) async {
    final keyId = _readKeyId(token);
    final certificates = await _loadCertificates();
    final certificate = certificates[keyId];

    if (certificate == null) {
      throw InvalidTokenFailure('unknown key id', StackTrace.current);
    }

    final payload = _verifySignatureAndClaims(token, certificate);
    final firebaseUid = payload['sub'] as String? ?? '';

    if (firebaseUid.isEmpty) {
      throw InvalidTokenFailure('missing subject', StackTrace.current);
    }

    return VerifiedTokenEntity(
      firebaseUid: firebaseUid,
      email: payload['email'] as String? ?? '',
    );
  }

  String _readKeyId(String token) {
    try {
      return JWT.decode(token).header?['kid'] as String? ?? '';
    } on Object catch (error, stackTrace) {
      throw InvalidTokenFailure('malformed token: $error', stackTrace);
    }
  }

  Map<String, dynamic> _verifySignatureAndClaims(
    String token,
    String certificate,
  ) {
    try {
      final jwt = JWT.verify(
        token,
        RSAPublicKey.cert(certificate),
        audience: Audience.one(projectId),
        issuer: 'https://securetoken.google.com/$projectId',
      );

      return jwt.payload as Map<String, dynamic>;
    } on JWTException catch (error, stackTrace) {
      throw InvalidTokenFailure(error.message, stackTrace);
    }
  }

  Future<Map<String, String>> _loadCertificates() async {
    if (store.isExpired == false) {
      return store.certificatesByKeyId;
    }

    final response = await client.get(Uri.parse(certificatesUrl));

    if (response.statusCode != 200) {
      throw http.ClientException(
        'Google certificates answered ${response.statusCode}',
        Uri.parse(certificatesUrl),
      );
    }

    final certificates = jsonDecode(response.body) as Map<String, dynamic>;

    store.certificatesByKeyId = certificates.cast<String, String>();
    store.expiresAt = DateTime.now().add(
      _lifetimeFrom(response.headers['cache-control'] ?? ''),
    );

    return store.certificatesByKeyId;
  }

  Duration _lifetimeFrom(String cacheControl) {
    final maxAgeMatch = RegExp(r'max-age=(\d+)').firstMatch(cacheControl);
    final maxAgeSeconds = int.tryParse(maxAgeMatch?.group(1) ?? '');

    if (maxAgeSeconds == null) {
      return fallbackCertificatesLifetime;
    }

    return Duration(seconds: maxAgeSeconds);
  }
}
