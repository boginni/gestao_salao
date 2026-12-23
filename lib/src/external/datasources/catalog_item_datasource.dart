import 'package:dio/dio.dart';

import '../../domain/dto/entities/catalog_item_entity.dart';
import '../../domain/dto/params/catalog_item_params.dart';
import '../../domain/failures/catalog_item_not_found_failure.dart';
import '../../domain/failures/invalid_catalog_item_params_failure.dart';
import '../../domain/failures/workspace_access_denied_failure.dart';
import '../dto/models/catalog_item_model.dart';
import '../dto/models/catalog_item_params_model.dart';

/// Throws `WorkspaceAccessDeniedFailure`, `InvalidCatalogItemParamsFailure`
/// and `CatalogItemNotFoundFailure` as the server answers them.
class CatalogItemDatasource {
  const CatalogItemDatasource(this.dio);

  final Dio dio;

  Future<List<CatalogItemEntity>> findByWorkspace(String workspaceId) async {
    try {
      final response = await dio.get<List<dynamic>>(
        '/workspaces/${Uri.encodeComponent(workspaceId)}/catalog-items',
      );
      final items = response.data ?? [];

      return items
          .cast<Map<String, dynamic>>()
          .map(CatalogItemModel.fromJson)
          .toList();
    } on DioException catch (error) {
      throw failureFromAnswer(error);
    }
  }

  Future<CatalogItemEntity> create(
    String workspaceId,
    CatalogItemParams params,
  ) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        '/workspaces/${Uri.encodeComponent(workspaceId)}/catalog-items',
        data: CatalogItemParamsModel.fromParams(params).toJson(),
      );

      return CatalogItemModel.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw failureFromAnswer(error);
    }
  }

  Future<CatalogItemEntity> update(
    String workspaceId,
    String catalogItemId,
    CatalogItemParams params,
  ) async {
    try {
      final response = await dio.patch<Map<String, dynamic>>(
        '/workspaces/${Uri.encodeComponent(workspaceId)}'
        '/catalog-items/${Uri.encodeComponent(catalogItemId)}',
        data: CatalogItemParamsModel.fromParams(params).toJson(),
      );

      return CatalogItemModel.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw failureFromAnswer(error);
    }
  }

  Future<void> delete(String workspaceId, String catalogItemId) async {
    try {
      await dio.delete<void>(
        '/workspaces/${Uri.encodeComponent(workspaceId)}'
        '/catalog-items/${Uri.encodeComponent(catalogItemId)}',
      );
    } on DioException catch (error) {
      throw failureFromAnswer(error);
    }
  }

  /// The server's expected answers, or the error itself.
  Exception failureFromAnswer(DioException error) {
    return switch (error.response?.statusCode) {
      400 => InvalidCatalogItemParamsFailure(error.stackTrace),
      403 => WorkspaceAccessDeniedFailure(error.stackTrace),
      404 => CatalogItemNotFoundFailure(error.stackTrace),
      _ => error,
    };
  }
}
