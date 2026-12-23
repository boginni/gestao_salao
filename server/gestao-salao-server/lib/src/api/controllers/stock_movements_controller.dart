import 'dart:convert';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../../domain/failures/catalog_item_not_found_failure.dart';
import '../../domain/failures/invalid_stock_movement_params_failure.dart';
import '../../domain/failures/workspace_access_denied_failure.dart';
import '../../domain/repositories/stock_movement_repository.dart';
import '../extensions/request_extensions.dart';
import '../formats/stock_movement_json_format.dart';
import '../formats/stock_movement_params_json_format.dart';

class StockMovementsController {
  const StockMovementsController(
    this.repository, {
    this.jsonFormat = const StockMovementJsonFormat(),
    this.paramsJsonFormat = const StockMovementParamsJsonFormat(),
  });

  final StockMovementRepository repository;

  final StockMovementJsonFormat jsonFormat;

  final StockMovementParamsJsonFormat paramsJsonFormat;

  Future<Response> findByWorkspace(Request request) async {
    final result = await repository.findByWorkspace(
      request.params['workspaceId'] ?? '',
      requestedByUserId: request.signedInUser.id,
    );

    if (result.isFailure) {
      return _expectedFailureResponse(result.failure);
    }

    return _jsonResponse(result.success.map(jsonFormat.toJson).toList());
  }

  Future<Response> findByItem(Request request) async {
    final result = await repository.findByItem(
      request.params['workspaceId'] ?? '',
      request.params['catalogItemId'] ?? '',
      requestedByUserId: request.signedInUser.id,
    );

    if (result.isFailure) {
      return _expectedFailureResponse(result.failure);
    }

    return _jsonResponse(result.success.map(jsonFormat.toJson).toList());
  }

  Future<Response> record(Request request) async {
    final Object? body;

    try {
      body = jsonDecode(await request.readAsString());
    } on FormatException catch (error) {
      return Response.badRequest(body: error.message);
    }

    if (body is! Map<String, dynamic>) {
      return Response.badRequest();
    }

    final result = await repository.record(
      request.params['workspaceId'] ?? '',
      request.params['catalogItemId'] ?? '',
      paramsJsonFormat.fromJson(body),
      requestedByUserId: request.signedInUser.id,
    );

    if (result.isFailure) {
      return _expectedFailureResponse(result.failure);
    }

    return _jsonResponse(jsonFormat.toJson(result.success), statusCode: 201);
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
      InvalidStockMovementParamsFailure() => Response.badRequest(),
      CatalogItemNotFoundFailure() => Response.notFound(''),
      _ => failure.throwError(),
    };
  }
}
