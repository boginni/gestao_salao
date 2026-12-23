import 'dart:convert';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../../domain/dto/entities/session_entity.dart';
import '../../domain/failures/invalid_session_params_failure.dart';
import '../../domain/failures/session_not_found_failure.dart';
import '../../domain/failures/workspace_access_denied_failure.dart';
import '../../domain/repositories/session_repository.dart';
import '../extensions/request_extensions.dart';
import '../formats/session_json_format.dart';
import '../formats/session_params_json_format.dart';

class SessionsController {
  const SessionsController(
    this.repository, {
    this.jsonFormat = const SessionJsonFormat(),
    this.paramsJsonFormat = const SessionParamsJsonFormat(),
  });

  final SessionRepository repository;

  final SessionJsonFormat jsonFormat;

  final SessionParamsJsonFormat paramsJsonFormat;

  Future<Response> findByClient(Request request) async {
    final result = await repository.findByClient(
      request.params['workspaceId'] ?? '',
      request.params['clientId'] ?? '',
      requestedByUserId: request.signedInUser.id,
    );

    if (result.isFailure) {
      return _expectedFailureResponse(result.failure);
    }

    return _jsonResponse(result.success.map(jsonFormat.toJson).toList());
  }

  Future<Response> findById(Request request) async {
    final result = await repository.findById(
      request.params['workspaceId'] ?? '',
      request.params['sessionId'] ?? '',
      requestedByUserId: request.signedInUser.id,
    );

    return _sessionResponse(result);
  }

  Future<Response> create(Request request) async {
    final Object? body;

    try {
      body = jsonDecode(await request.readAsString());
    } on FormatException catch (error) {
      return Response.badRequest(body: error.message);
    }

    if (body is! Map<String, dynamic>) {
      return Response.badRequest();
    }

    final result = await repository.create(
      request.params['workspaceId'] ?? '',
      request.params['clientId'] ?? '',
      paramsJsonFormat.fromJson(body),
      requestedByUserId: request.signedInUser.id,
    );

    return _sessionResponse(result, statusCode: 201);
  }

  Future<Response> update(Request request) async {
    final Object? body;

    try {
      body = jsonDecode(await request.readAsString());
    } on FormatException catch (error) {
      return Response.badRequest(body: error.message);
    }

    if (body is! Map<String, dynamic>) {
      return Response.badRequest();
    }

    final result = await repository.update(
      request.params['workspaceId'] ?? '',
      request.params['sessionId'] ?? '',
      paramsJsonFormat.fromJson(body),
      requestedByUserId: request.signedInUser.id,
    );

    return _sessionResponse(result);
  }

  Future<Response> addItem(Request request) async {
    final Object? body;

    try {
      body = jsonDecode(await request.readAsString());
    } on FormatException catch (error) {
      return Response.badRequest(body: error.message);
    }

    if (body is! Map<String, dynamic>) {
      return Response.badRequest();
    }

    final result = await repository.addItem(
      request.params['workspaceId'] ?? '',
      request.params['sessionId'] ?? '',
      paramsJsonFormat.itemFromJson(body),
      requestedByUserId: request.signedInUser.id,
    );

    return _sessionResponse(result, statusCode: 201);
  }

  Future<Response> removeItem(Request request) async {
    final result = await repository.removeItem(
      request.params['workspaceId'] ?? '',
      request.params['sessionId'] ?? '',
      request.params['sessionItemId'] ?? '',
      requestedByUserId: request.signedInUser.id,
    );

    return _sessionResponse(result);
  }

  Response _sessionResponse(
    Result<SessionEntity> result, {
    int statusCode = 200,
  }) {
    if (result.isFailure) {
      return _expectedFailureResponse(result.failure);
    }

    return _jsonResponse(
      jsonFormat.toJson(result.success),
      statusCode: statusCode,
    );
  }

  Response _jsonResponse(Object? json, {int statusCode = 200}) {
    return Response(
      statusCode,
      body: jsonEncode(json),
      headers: {'content-type': 'application/json'},
    );
  }

  /// Throws what isn't expected, so shelf logs it and answers 500.
  Response _expectedFailureResponse(Failure failure) {
    return switch (failure) {
      WorkspaceAccessDeniedFailure() => Response.forbidden(''),
      InvalidSessionParamsFailure() => Response.badRequest(),
      SessionNotFoundFailure() => Response.notFound(''),
      _ => failure.throwError(),
    };
  }
}
