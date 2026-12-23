import 'dart:convert';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../../domain/failures/invalid_price_table_params_failure.dart';
import '../../domain/failures/price_table_not_found_failure.dart';
import '../../domain/failures/workspace_access_denied_failure.dart';
import '../../domain/repositories/price_table_repository.dart';
import '../extensions/request_extensions.dart';
import '../formats/price_table_json_format.dart';
import '../formats/price_table_params_json_format.dart';

class PriceTablesController {
  const PriceTablesController(
    this.repository, {
    this.jsonFormat = const PriceTableJsonFormat(),
    this.paramsJsonFormat = const PriceTableParamsJsonFormat(),
  });

  final PriceTableRepository repository;

  final PriceTableJsonFormat jsonFormat;

  final PriceTableParamsJsonFormat paramsJsonFormat;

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
      paramsJsonFormat.fromJson(body),
      requestedByUserId: request.signedInUser.id,
    );

    if (result.isFailure) {
      return _expectedFailureResponse(result.failure);
    }

    return _jsonResponse(jsonFormat.toJson(result.success), statusCode: 201);
  }

  Future<Response> rename(Request request) async {
    final Object? body;

    try {
      body = jsonDecode(await request.readAsString());
    } on FormatException catch (error) {
      return Response.badRequest(body: error.message);
    }

    if (body is! Map<String, dynamic>) {
      return Response.badRequest();
    }

    final result = await repository.rename(
      request.params['workspaceId'] ?? '',
      request.params['priceTableId'] ?? '',
      paramsJsonFormat.fromJson(body),
      requestedByUserId: request.signedInUser.id,
    );

    if (result.isFailure) {
      return _expectedFailureResponse(result.failure);
    }

    return _jsonResponse(jsonFormat.toJson(result.success));
  }

  Future<Response> findPrices(Request request) async {
    final result = await repository.findPrices(
      request.params['workspaceId'] ?? '',
      request.params['priceTableId'] ?? '',
      requestedByUserId: request.signedInUser.id,
    );

    if (result.isFailure) {
      return _expectedFailureResponse(result.failure);
    }

    return _jsonResponse(
      result.success.map(jsonFormat.itemPriceToJson).toList(),
    );
  }

  Future<Response> setPrice(Request request) async {
    final Object? body;

    try {
      body = jsonDecode(await request.readAsString());
    } on FormatException catch (error) {
      return Response.badRequest(body: error.message);
    }

    if (body is! Map<String, dynamic>) {
      return Response.badRequest();
    }

    final result = await repository.setPrice(
      request.params['workspaceId'] ?? '',
      request.params['priceTableId'] ?? '',
      request.params['catalogItemId'] ?? '',
      paramsJsonFormat.itemPriceFromJson(body),
      requestedByUserId: request.signedInUser.id,
    );

    if (result.isFailure) {
      return _expectedFailureResponse(result.failure);
    }

    return _jsonResponse(jsonFormat.itemPriceToJson(result.success));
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
      InvalidPriceTableParamsFailure() => Response.badRequest(),
      PriceTableNotFoundFailure() => Response.notFound(''),
      _ => failure.throwError(),
    };
  }
}
