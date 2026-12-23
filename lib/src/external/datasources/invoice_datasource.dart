import 'package:dio/dio.dart';

import '../../domain/dto/entities/invoice_entity.dart';
import '../../domain/dto/entities/invoice_summary_entity.dart';
import '../../domain/dto/params/invoice_issuing_params.dart';
import '../../domain/failures/invalid_invoice_params_failure.dart';
import '../../domain/failures/invoice_not_found_failure.dart';
import '../../domain/failures/workspace_access_denied_failure.dart';
import '../dto/models/invoice_issuing_params_model.dart';
import '../dto/models/invoice_model.dart';
import '../dto/models/invoice_summary_model.dart';

/// Throws `WorkspaceAccessDeniedFailure`, `InvalidInvoiceParamsFailure` and
/// `InvoiceNotFoundFailure` as the server answers them.
class InvoiceDatasource {
  const InvoiceDatasource(this.dio);

  final Dio dio;

  Future<List<InvoiceSummaryEntity>> findByWorkspace(String workspaceId) async {
    try {
      final response = await dio.get<List<dynamic>>(
        '/workspaces/${Uri.encodeComponent(workspaceId)}/invoices',
      );
      final items = response.data ?? [];

      return items
          .cast<Map<String, dynamic>>()
          .map(InvoiceSummaryModel.fromJson)
          .toList();
    } on DioException catch (error) {
      throw failureFromAnswer(error);
    }
  }

  Future<InvoiceEntity> findById(String workspaceId, String invoiceId) async {
    try {
      final response = await dio.get<Map<String, dynamic>>(
        '/workspaces/${Uri.encodeComponent(workspaceId)}'
        '/invoices/${Uri.encodeComponent(invoiceId)}',
      );

      return InvoiceModel.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw failureFromAnswer(error);
    }
  }

  Future<InvoiceEntity> issue(
    String workspaceId,
    InvoiceIssuingParams params,
  ) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        '/workspaces/${Uri.encodeComponent(workspaceId)}/invoices',
        data: InvoiceIssuingParamsModel.fromParams(params).toJson(),
      );

      return InvoiceModel.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw failureFromAnswer(error);
    }
  }

  /// The server's expected answers, or the error itself.
  Exception failureFromAnswer(DioException error) {
    return switch (error.response?.statusCode) {
      400 => InvalidInvoiceParamsFailure(error.stackTrace),
      403 => WorkspaceAccessDeniedFailure(error.stackTrace),
      404 => InvoiceNotFoundFailure(error.stackTrace),
      _ => error,
    };
  }
}
