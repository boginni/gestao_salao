import 'package:dio/dio.dart';

import '../../domain/dto/entities/workspace_entity.dart';
import '../../domain/dto/params/create_workspace_params.dart';
import '../../domain/dto/params/update_workspace_params.dart';
import '../../domain/failures/workspace_access_denied_failure.dart';
import '../../domain/failures/workspace_has_invoices_failure.dart';
import '../dto/models/create_workspace_params_model.dart';
import '../dto/models/update_workspace_params_model.dart';
import '../dto/models/workspace_model.dart';

/// Throws `WorkspaceHasInvoicesFailure` from [delete], and
/// `WorkspaceAccessDeniedFailure` from [update] and [delete], as the
/// server answers it.
class WorkspaceDatasource {
  const WorkspaceDatasource(this.dio);

  final Dio dio;

  Future<List<WorkspaceEntity>> findMine() async {
    final response = await dio.get<List<dynamic>>('/workspaces');
    final items = response.data ?? [];

    return items
        .cast<Map<String, dynamic>>()
        .map(WorkspaceModel.fromJson)
        .toList();
  }

  Future<WorkspaceEntity> create(CreateWorkspaceParams params) async {
    final response = await dio.post<Map<String, dynamic>>(
      '/workspaces',
      data: CreateWorkspaceParamsModel.fromParams(params).toJson(),
    );

    return WorkspaceModel.fromJson(response.data ?? {});
  }

  Future<WorkspaceEntity> update(
    String workspaceId,
    UpdateWorkspaceParams params,
  ) async {
    try {
      final response = await dio.patch<Map<String, dynamic>>(
        '/workspaces/${Uri.encodeComponent(workspaceId)}',
        data: UpdateWorkspaceParamsModel.fromParams(params).toJson(),
      );

      return WorkspaceModel.fromJson(response.data ?? {});
    } on DioException catch (error) {
      final isForbidden = error.response?.statusCode == 403;

      if (isForbidden) {
        throw WorkspaceAccessDeniedFailure(error.stackTrace);
      }

      rethrow;
    }
  }

  Future<void> delete(String workspaceId) async {
    try {
      await dio.delete<void>(
        '/workspaces/${Uri.encodeComponent(workspaceId)}',
      );
    } on DioException catch (error) {
      final statusCode = error.response?.statusCode;
      final isForbidden = statusCode == 403;
      final hasInvoices = statusCode == 409;

      if (isForbidden) {
        throw WorkspaceAccessDeniedFailure(error.stackTrace);
      }

      if (hasInvoices) {
        throw WorkspaceHasInvoicesFailure(error.stackTrace);
      }

      rethrow;
    }
  }
}
