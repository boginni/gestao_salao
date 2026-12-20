import 'dart:convert';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../../domain/failures/invalid_member_params_failure.dart';
import '../../domain/dto/entities/member_role_enum.dart';
import '../../domain/failures/member_already_exists_failure.dart';
import '../../domain/failures/member_not_found_failure.dart';
import '../../domain/failures/owner_member_is_protected_failure.dart';
import '../../domain/failures/workspace_access_denied_failure.dart';
import '../../domain/repositories/member_repository.dart';
import '../extensions/request_extensions.dart';
import '../formats/add_member_params_json_format.dart';
import '../formats/member_addition_json_format.dart';
import '../formats/member_json_format.dart';

class MembersController {
  const MembersController(
    this.repository, {
    this.memberJsonFormat = const MemberJsonFormat(),
    this.additionJsonFormat = const MemberAdditionJsonFormat(),
    this.addParamsJsonFormat = const AddMemberParamsJsonFormat(),
  });

  final MemberRepository repository;

  final MemberJsonFormat memberJsonFormat;

  final MemberAdditionJsonFormat additionJsonFormat;

  final AddMemberParamsJsonFormat addParamsJsonFormat;

  Future<Response> findByWorkspace(Request request) async {
    final result = await repository.findByWorkspace(
      request.params['workspaceId'] ?? '',
      requestedByUserId: request.signedInUser.id,
    );

    if (result.isFailure) {
      return _expectedFailureResponse(result.failure);
    }

    final body = result.success.map(memberJsonFormat.toJson).toList();

    return Response.ok(
      jsonEncode(body),
      headers: {'content-type': 'application/json'},
    );
  }

  Future<Response> add(Request request) async {
    final Object? decodedBody;

    try {
      decodedBody = jsonDecode(await request.readAsString());
    } on FormatException catch (error) {
      return Response.badRequest(body: error.message);
    }

    if (decodedBody is! Map<String, dynamic>) {
      return Response.badRequest();
    }

    final result = await repository.add(
      request.params['workspaceId'] ?? '',
      addParamsJsonFormat.fromJson(decodedBody),
      requestedByUserId: request.signedInUser.id,
    );

    if (result.isFailure) {
      return _expectedFailureResponse(result.failure);
    }

    return Response(
      201,
      body: jsonEncode(additionJsonFormat.toJson(result.success)),
      headers: {'content-type': 'application/json'},
    );
  }

  /// The body is `{"role"}`.
  Future<Response> changeRole(Request request) async {
    final Object? decodedBody;

    try {
      decodedBody = jsonDecode(await request.readAsString());
    } on FormatException catch (error) {
      return Response.badRequest(body: error.message);
    }

    if (decodedBody is! Map<String, dynamic>) {
      return Response.badRequest();
    }

    final result = await repository.changeRole(
      request.params['workspaceId'] ?? '',
      memberUserId: request.params['userId'] ?? '',
      role: MemberRoleEnum.values.asNameMap()[decodedBody['role']],
      requestedByUserId: request.signedInUser.id,
    );

    if (result.isFailure) {
      return _expectedFailureResponse(result.failure);
    }

    return Response.ok(
      jsonEncode(memberJsonFormat.toJson(result.success)),
      headers: {'content-type': 'application/json'},
    );
  }

  Future<Response> remove(Request request) async {
    final result = await repository.remove(
      request.params['workspaceId'] ?? '',
      memberUserId: request.params['userId'] ?? '',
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
      MemberAlreadyExistsFailure() => Response(409),
      InvalidMemberParamsFailure() => Response.badRequest(),
      MemberNotFoundFailure() => Response.notFound(''),
      OwnerMemberIsProtectedFailure() => Response(409),
      _ => failure.throwError(),
    };
  }
}
