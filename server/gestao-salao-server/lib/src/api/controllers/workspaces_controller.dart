import 'dart:convert';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../../domain/failures/workspace_access_denied_failure.dart';
import '../../domain/failures/workspace_has_invoices_failure.dart';
import '../../domain/failures/workspace_name_is_empty_failure.dart';
import '../../domain/repositories/workspace_repository.dart';
import '../extensions/request_extensions.dart';
import '../formats/create_workspace_params_json_format.dart';
import '../formats/update_workspace_params_json_format.dart';
import '../formats/workspace_json_format.dart';

class WorkspacesController {
  const WorkspacesController(
    this.repository, {
    this.jsonFormat = const WorkspaceJsonFormat(),
    this.createParamsJsonFormat = const CreateWorkspaceParamsJsonFormat(),
    this.updateParamsJsonFormat = const UpdateWorkspaceParamsJsonFormat(),
  });

  final WorkspaceRepository repository;

  final WorkspaceJsonFormat jsonFormat;

  final CreateWorkspaceParamsJsonFormat createParamsJsonFormat;

  final UpdateWorkspaceParamsJsonFormat updateParamsJsonFormat;

  Future<Response> findMine(Request request) async {
    final result = await repository.findByMember(request.signedInUser.id);

    if (result.isFailure) {
      result.failure.throwError();
    }

    final body = result.success.map(jsonFormat.toJson).toList();

    return Response.ok(
      jsonEncode(body),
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
      createParamsJsonFormat.fromJson(decodedBody),
      ownerUserId: request.signedInUser.id,
    );

    if (result.isFailure) {
      final isNameEmpty = result.failure is WorkspaceNameIsEmptyFailure;

      if (isNameEmpty) {
        return Response.badRequest();
      }

      result.failure.throwError();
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
      updateParamsJsonFormat.fromJson(decodedBody),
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

  Future<Response> delete(Request request) async {
    final result = await repository.delete(
      request.params['workspaceId'] ?? '',
      requestedByUserId: request.signedInUser.id,
    );

    if (result.isFailure) {
      return _expectedFailureResponse(result.failure);
    }

    return Response(204);
  }

  /// Throws what isn't expected, so shelf logs it and answers 500.
  Response _expectedFailureResponse(Failure failure) {
    return switch (failure) {
      WorkspaceAccessDeniedFailure() => Response.forbidden(''),
      WorkspaceHasInvoicesFailure() => Response(409),
      WorkspaceNameIsEmptyFailure() => Response.badRequest(),
      _ => failure.throwError(),
    };
  }
}
