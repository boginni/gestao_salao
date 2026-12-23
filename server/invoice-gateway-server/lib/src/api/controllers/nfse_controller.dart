import 'dart:convert';

import 'package:invoice_gateway_core/invoice_gateway_core.dart';
import 'package:shelf/shelf.dart';

import '../formats/dps_json_format.dart';
import '../formats/nfse_issue_response_json_format.dart';

class NfseController {
  const NfseController(
    this.repository, {
    this.dpsJsonFormat = const DpsJsonFormat(),
    this.responseJsonFormat = const NfseIssueResponseJsonFormat(),
  });

  final NfseRepository repository;

  final DpsJsonFormat dpsJsonFormat;

  final NfseIssueResponseJsonFormat responseJsonFormat;

  /// 201 when issued, 422 when the authority rejected the DPS: both carry the
  /// exchange with the authority.
  Future<Response> issue(Request request) async {
    final Object? decodedBody;

    try {
      decodedBody = jsonDecode(await request.readAsString());
    } on FormatException catch (error) {
      return Response.badRequest(body: error.message);
    }

    if (decodedBody is! Map<String, dynamic>) {
      return Response.badRequest();
    }

    final dps = dpsJsonFormat.fromJson(decodedBody);

    if (dps == null) {
      return Response.badRequest();
    }

    final result = await repository.issue(dps);

    if (result.isFailure) {
      result.failure.throwError();
    }

    final statusCode = switch (result.success) {
      NfseIssuedResponseEntity() => 201,
      DpsRejectedResponseEntity() => 422,
    };

    return Response(
      statusCode,
      body: jsonEncode(responseJsonFormat.toJson(result.success)),
      headers: {'content-type': 'application/json'},
    );
  }
}
