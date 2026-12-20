import 'dart:convert';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../../domain/failures/invalid_legal_entity_params_failure.dart';
import '../../domain/failures/legal_entity_already_exists_failure.dart';
import '../../domain/failures/legal_entity_not_found_failure.dart';
import '../../domain/failures/workspace_access_denied_failure.dart';
import '../../domain/repositories/legal_entity_repository.dart';
import '../extensions/request_extensions.dart';
import '../formats/legal_entity_json_format.dart';
import '../formats/legal_entity_params_json_format.dart';

class LegalEntitiesController {
  const LegalEntitiesController(
    this.repository, {
    this.jsonFormat = const LegalEntityJsonFormat(),
    this.paramsJsonFormat = const LegalEntityParamsJsonFormat(),
  });

  final LegalEntityRepository repository;

  final LegalEntityJsonFormat jsonFormat;

  final LegalEntityParamsJsonFormat paramsJsonFormat;

  Future<Response> findByWorkspace(Request request) async {
    final result = await repository.findByWorkspace(
      request.params['workspaceId'] ?? '',
      requestedByUserId: request.signedInUser.id,
    );

    if (result.isFailure) {
      return _expectedFailureResponse(result.failure);
    }

    return Response.ok(
      jsonEncode(result.success.map(jsonFormat.toJson).toList()),
      headers: {'content-type': 'application/json'},
    );
  }

  Future<Response> create(Request request) async {
    final Object? decodedBody;

    try {
      decodedBody = jsonDecode(await request.readAsString());
    } on FormatException catch (error) {
      return Response.badRequest(body: error.message);
    }

    if (decodedBody is! Map<String, dynamic>) {
      return Response.badRequest();
    }

    final result = await repository.create(
      request.params['workspaceId'] ?? '',
      paramsJsonFormat.fromJson(decodedBody),
      requestedByUserId: request.signedInUser.id,
    );

    if (result.isFailure) {
      return _expectedFailureResponse(result.failure);
    }

    return Response(
      201,
      body: jsonEncode(jsonFormat.toJson(result.success)),
      headers: {'content-type': 'application/json'},
    );
  }

  Future<Response> update(Request request) async {
    final Object? decodedBody;

    try {
      decodedBody = jsonDecode(await request.readAsString());
    } on FormatException catch (error) {
      return Response.badRequest(body: error.message);
    }

    if (decodedBody is! Map<String, dynamic>) {
      return Response.badRequest();
    }

    final result = await repository.update(
      request.params['workspaceId'] ?? '',
      request.params['legalEntityId'] ?? '',
      paramsJsonFormat.fromJson(decodedBody),
      requestedByUserId: request.signedInUser.id,
    );

    if (result.isFailure) {
      return _expectedFailureResponse(result.failure);
    }

    return Response.ok(
      jsonEncode(jsonFormat.toJson(result.success)),
      headers: {'content-type': 'application/json'},
    );
  }

  /// Throws what isn't expected, so shelf logs it and answers 500.
  Response _expectedFailureResponse(Failure failure) {
    return switch (failure) {
      WorkspaceAccessDeniedFailure() => Response.forbidden(''),
      InvalidLegalEntityParamsFailure() => Response.badRequest(),
      LegalEntityNotFoundFailure() => Response.notFound(''),
      LegalEntityAlreadyExistsFailure() => Response(409),
      _ => failure.throwError(),
    };
  }
}
