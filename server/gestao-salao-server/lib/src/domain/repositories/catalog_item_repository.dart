import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/catalog_item_entity.dart';
import '../dto/params/catalog_item_params.dart';

/// Every member sees the catalog; only owners and admins change it. Anyone
/// else gets a `WorkspaceAccessDeniedFailure`.
abstract interface class CatalogItemRepository {
  Future<Result<List<CatalogItemEntity>>> findByWorkspace(
    String workspaceId, {
    required String requestedByUserId,
  });

  /// Fails with `InvalidCatalogItemParamsFailure` for a missing kind or
  /// name, or a negative or missing price.
  Future<Result<CatalogItemEntity>> create(
    String workspaceId,
    CatalogItemParams params, {
    required String requestedByUserId,
  });

  /// Like [create], and fails with `CatalogItemNotFoundFailure`.
  Future<Result<CatalogItemEntity>> update(
    String workspaceId,
    String catalogItemId,
    CatalogItemParams params, {
    required String requestedByUserId,
  });

  /// Fails with `CatalogItemNotFoundFailure`.
  Future<Result<void>> delete(
    String workspaceId,
    String catalogItemId, {
    required String requestedByUserId,
  });
}
