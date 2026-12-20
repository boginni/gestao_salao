import 'package:dio/dio.dart';

import '../../domain/dto/entities/legal_entity_entity.dart';
import '../../domain/dto/params/legal_entity_params.dart';
import '../../domain/failures/invalid_legal_entity_params_failure.dart';
import '../../domain/failures/legal_entity_already_exists_failure.dart';
import '../../domain/failures/legal_entity_not_found_failure.dart';
import '../../domain/failures/workspace_access_denied_failure.dart';
import '../dto/models/legal_entity_model.dart';
import '../dto/models/legal_entity_params_model.dart';

/// Throws `WorkspaceAccessDeniedFailure`, `InvalidLegalEntityParamsFailure`,
/// `LegalEntityNotFoundFailure` and `LegalEntityAlreadyExistsFailure` as the
/// server answers them.
class LegalEntityDatasource {
  const LegalEntityDatasource(this.dio);

  final Dio dio;

  Future<List<LegalEntityEntity>> findByWorkspace(String workspaceId) async {
    try {
      final response = await dio.get<List<dynamic>>(
        '/workspaces/${Uri.encodeComponent(workspaceId)}/legal-entities',
      );
      final items = response.data ?? [];

      return items
          .cast<Map<String, dynamic>>()
          .map(LegalEntityModel.fromJson)
          .toList();
    } on DioException catch (error) {
      throw failureFromAnswer(error);
    }
  }

  Future<LegalEntityEntity> create(
    String workspaceId,
    LegalEntityParams params,
  ) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        '/workspaces/${Uri.encodeComponent(workspaceId)}/legal-entities',
        data: LegalEntityParamsModel.fromParams(params).toJson(),
      );

      return LegalEntityModel.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw failureFromAnswer(error);
    }
  }

  Future<LegalEntityEntity> update(
    String workspaceId,
    String legalEntityId,
    LegalEntityParams params,
  ) async {
    try {
      final response = await dio.patch<Map<String, dynamic>>(
        '/workspaces/${Uri.encodeComponent(workspaceId)}'
        '/legal-entities/${Uri.encodeComponent(legalEntityId)}',
        data: LegalEntityParamsModel.fromParams(params).toJson(),
      );

      return LegalEntityModel.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw failureFromAnswer(error);
    }
  }

  /// The server's expected answers, or the error itself.
  Exception failureFromAnswer(DioException error) {
    return switch (error.response?.statusCode) {
      400 => InvalidLegalEntityParamsFailure(error.stackTrace),
      403 => WorkspaceAccessDeniedFailure(error.stackTrace),
      404 => LegalEntityNotFoundFailure(error.stackTrace),
      409 => LegalEntityAlreadyExistsFailure(error.stackTrace),
      _ => error,
    };
  }
}
