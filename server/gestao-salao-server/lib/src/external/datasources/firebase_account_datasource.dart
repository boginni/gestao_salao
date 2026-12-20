import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../domain/dto/entities/firebase_account_entity.dart';

/// Firebase Auth's admin REST API (Identity Toolkit). [client] must be
/// authorized with the project's service account.
class FirebaseAccountDatasource {
  const FirebaseAccountDatasource(
    this.client, {
    required this.projectId,
    this.baseUrl = 'https://identitytoolkit.googleapis.com/v1',
  });

  final http.Client client;

  final String projectId;

  final String baseUrl;

  Future<FirebaseAccountEntity?> findByEmail(String email) async {
    final body = await _postToAccountsApi('accounts:lookup', {
      'email': [email],
    });

    final users = body['users'] as List<dynamic>? ?? [];

    if (users.isEmpty) {
      return null;
    }

    final user = users.first as Map<String, dynamic>;

    return FirebaseAccountEntity(
      firebaseUid: user['localId'] as String,
      email: user['email'] as String? ?? email,
    );
  }

  /// The email counts as verified: the person can only sign in after setting
  /// a password through the link sent to it.
  Future<FirebaseAccountEntity> create(String email) async {
    final body = await _postToAccountsApi('accounts', {
      'email': email,
      'emailVerified': true,
    });

    return FirebaseAccountEntity(
      firebaseUid: body['localId'] as String,
      email: email,
    );
  }

  Future<void> sendPasswordSetupEmail(String email) async {
    await _postToAccountsApi('accounts:sendOobCode', {
      'requestType': 'PASSWORD_RESET',
      'email': email,
    });
  }

  Future<Map<String, dynamic>> _postToAccountsApi(
    String method,
    Map<String, dynamic> body,
  ) async {
    final response = await client.post(
      Uri.parse('$baseUrl/projects/$projectId/$method'),
      headers: {'content-type': 'application/json'},
      body: jsonEncode(body),
    );

    final isErrorStatus =
        response.statusCode < 200 || response.statusCode >= 300;

    if (isErrorStatus) {
      throw http.ClientException(
        'Firebase $method answered ${response.statusCode}: ${response.body}',
        response.request?.url,
      );
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
