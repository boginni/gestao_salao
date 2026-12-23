import 'package:dio/dio.dart';

import '../../domain/dto/entities/financial_record_entity.dart';
import '../../domain/dto/params/financial_record_params.dart';
import '../../domain/failures/invalid_financial_record_params_failure.dart';
import '../../domain/failures/workspace_access_denied_failure.dart';
import '../dto/models/financial_record_model.dart';

/// Throws `WorkspaceAccessDeniedFailure` and
/// `InvalidFinancialRecordParamsFailure` as the server answers them.
class FinancialRecordDatasource {
  const FinancialRecordDatasource(this.dio);

  final Dio dio;

  String financialRecordsPath(String workspaceId) {
    return '/workspaces/${Uri.encodeComponent(workspaceId)}/financial-records';
  }

  /// The newest first.
  Future<List<FinancialRecordEntity>> findByWorkspace(
    String workspaceId,
  ) async {
    try {
      final response = await dio.get<List<dynamic>>(
        financialRecordsPath(workspaceId),
      );
      final records = response.data ?? [];

      return records
          .cast<Map<String, dynamic>>()
          .map(FinancialRecordModel.fromJson)
          .toList();
    } on DioException catch (error) {
      throw failureFromAnswer(error);
    }
  }

  Future<void> record(String workspaceId, FinancialRecordParams params) async {
    try {
      await dio.post<Map<String, dynamic>>(
        financialRecordsPath(workspaceId),
        data: {
          'direction': params.direction.name,
          'amountCents': params.amountCents,
          'description': params.description,
        },
      );
    } on DioException catch (error) {
      throw failureFromAnswer(error);
    }
  }

  /// The server's expected answers, or the error itself.
  Exception failureFromAnswer(DioException error) {
    return switch (error.response?.statusCode) {
      400 => InvalidFinancialRecordParamsFailure(error.stackTrace),
      403 => WorkspaceAccessDeniedFailure(error.stackTrace),
      _ => error,
    };
  }
}
