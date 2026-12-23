import 'dart:convert';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../../domain/failures/invalid_invoice_params_failure.dart';
import '../../domain/failures/invoice_not_found_failure.dart';
import '../../domain/failures/workspace_access_denied_failure.dart';
import '../../domain/repositories/invoice_repository.dart';
import '../extensions/request_extensions.dart';
import '../formats/invoice_issuing_params_json_format.dart';
import '../formats/invoice_json_format.dart';

class InvoicesController {
  const InvoicesController(
    this.repository, {
    this.jsonFormat = const InvoiceJsonFormat(),
    this.paramsJsonFormat = const InvoiceIssuingParamsJsonFormat(),
  });

  final InvoiceRepository repository;

  final InvoiceJsonFormat jsonFormat;

  final InvoiceIssuingParamsJsonFormat paramsJsonFormat;

  Future<Response> findByWorkspace(Request request) async {
    final result = await repository.findByWorkspace(
      request.params['workspaceId'] ?? '',
      requestedByUserId: request.signedInUser.id,
    );

    if (result.isFailure) {
      return _expectedFailureResponse(result.failure);
    }

    return Response.ok(
      jsonEncode(result.success.map(jsonFormat.summaryToJson).toList()),
      headers: {'content-type': 'application/json'},
    );
  }

  Future<Response> findById(Request request) async {
    final result = await repository.findById(
      request.params['workspaceId'] ?? '',
      request.params['invoiceId'] ?? '',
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

  /// 201 with the invoice whatever the authority answered: its last event
  /// says whether it was issued, rejected or not confirmed.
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

    final result = await repository.issue(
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

  Response _expectedFailureResponse(Failure failure) {
    return switch (failure) {
      WorkspaceAccessDeniedFailure() => Response.forbidden(''),
      InvalidInvoiceParamsFailure() => Response.badRequest(),
      InvoiceNotFoundFailure() => Response.notFound(''),
      _ => failure.throwError(),
    };
  }
}
