import 'dart:convert';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:file_bucket_core/file_bucket_core.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../../domain/dto/entities/file_owner_enum.dart';
import '../../domain/dto/params/file_attachment_params.dart';
import '../../domain/failures/file_not_found_failure.dart';
import '../../domain/failures/invalid_file_params_failure.dart';
import '../../domain/failures/workspace_access_denied_failure.dart';
import '../../domain/repositories/file_repository.dart';
import '../extensions/request_extensions.dart';
import '../formats/file_upload_json_format.dart';
import '../formats/file_upload_params_json_format.dart';
import '../formats/stored_file_json_format.dart';

class FilesController {
  const FilesController(
    this.repository, {
    this.jsonFormat = const StoredFileJsonFormat(),
    this.uploadJsonFormat = const FileUploadJsonFormat(),
    this.paramsJsonFormat = const FileUploadParamsJsonFormat(),
  });

  final FileRepository repository;

  final StoredFileJsonFormat jsonFormat;

  final FileUploadJsonFormat uploadJsonFormat;

  final FileUploadParamsJsonFormat paramsJsonFormat;

  Future<Response> prepareUpload(Request request) async {
    final Object? body;

    try {
      body = jsonDecode(await request.readAsString());
    } on FormatException catch (error) {
      return Response.badRequest(body: error.message);
    }

    if (body is! Map<String, dynamic>) {
      return Response.badRequest();
    }

    final result = await repository.prepareUpload(
      request.params['workspaceId'] ?? '',
      paramsJsonFormat.fromJson(body),
      requestedByUserId: request.signedInUser.id,
    );

    if (result.isFailure) {
      return _expectedFailureResponse(result.failure);
    }

    return _jsonResponse(
      uploadJsonFormat.toJson(result.success),
      statusCode: 201,
    );
  }

  Future<Response> attachToCatalogItem(Request request) {
    return _attachFile(
      request,
      FileOwnerEnum.catalogItem,
      request.params['catalogItemId'] ?? '',
    );
  }

  Future<Response> attachToClient(Request request) {
    return _attachFile(
      request,
      FileOwnerEnum.client,
      request.params['clientId'] ?? '',
    );
  }

  Future<Response> attachToSession(Request request) {
    return _attachFile(
      request,
      FileOwnerEnum.session,
      request.params['sessionId'] ?? '',
    );
  }

  Future<Response> findBySession(Request request) {
    return _findByOwner(
      request,
      FileOwnerEnum.session,
      request.params['sessionId'] ?? '',
    );
  }

  Future<Response> findByCatalogItem(Request request) {
    return _findByOwner(
      request,
      FileOwnerEnum.catalogItem,
      request.params['catalogItemId'] ?? '',
    );
  }

  Future<Response> findByClient(Request request) {
    return _findByOwner(
      request,
      FileOwnerEnum.client,
      request.params['clientId'] ?? '',
    );
  }

  Future<Response> delete(Request request) async {
    final result = await repository.delete(
      request.params['workspaceId'] ?? '',
      request.params['fileId'] ?? '',
      requestedByUserId: request.signedInUser.id,
    );

    if (result.isFailure) {
      return _expectedFailureResponse(result.failure);
    }

    return Response(204);
  }

  /// `{"fileId": "…", "name": …, "contentType": …, "sizeBytes": …}`.
  Future<Response> _attachFile(
    Request request,
    FileOwnerEnum owner,
    String ownerId,
  ) async {
    final Object? body;

    try {
      body = jsonDecode(await request.readAsString());
    } on FormatException catch (error) {
      return Response.badRequest(body: error.message);
    }

    if (body is! Map<String, dynamic>) {
      return Response.badRequest();
    }

    final result = await repository.attach(
      request.params['workspaceId'] ?? '',
      FileAttachmentParams(
        fileId: body['fileId'] is String ? body['fileId'] as String : '',
        file: paramsJsonFormat.fromJson(body),
        owner: owner,
        ownerId: ownerId,
      ),
      requestedByUserId: request.signedInUser.id,
    );

    if (result.isFailure) {
      return _expectedFailureResponse(result.failure);
    }

    return _jsonResponse(jsonFormat.toJson(result.success), statusCode: 201);
  }

  Future<Response> _findByOwner(
    Request request,
    FileOwnerEnum owner,
    String ownerId,
  ) async {
    final result = await repository.findByOwner(
      request.params['workspaceId'] ?? '',
      owner,
      ownerId,
      requestedByUserId: request.signedInUser.id,
    );

    if (result.isFailure) {
      return _expectedFailureResponse(result.failure);
    }

    return _jsonResponse(result.success.map(jsonFormat.toJson).toList());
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
      InvalidFileParamsFailure() => Response.badRequest(),
      FileNotFoundFailure() => Response.notFound(''),
      InvalidObjectPathFailure() => Response.badRequest(),
      _ => failure.throwError(),
    };
  }
}
