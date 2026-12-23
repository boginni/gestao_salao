import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/catalog_item_entity.dart';
import '../dto/entities/catalog_item_kind_enum.dart';
import '../dto/params/catalog_item_params.dart';

/// Every member sees the catalog; changing it fails with
/// `WorkspaceAccessDeniedFailure` for anyone but owners and admins.
abstract interface class CatalogItemRepository {
  /// Only the items of [kind].
  Future<Result<List<CatalogItemEntity>>> findByWorkspace(
    String workspaceId, {
    required CatalogItemKindEnum kind,
  });

  /// Fails with `CatalogItemNotFoundFailure` when it isn't in the workspace.
  Future<Result<CatalogItemEntity>> findById(
    String workspaceId,
    String catalogItemId,
  );

  /// Fails with `InvalidCatalogItemParamsFailure` before sending anything
  /// when [params] can't be saved.
  Future<Result<CatalogItemEntity>> create(
    String workspaceId,
    CatalogItemParams params,
  );

  /// Fails like [create], and with `CatalogItemNotFoundFailure`.
  Future<Result<CatalogItemEntity>> update(
    String workspaceId,
    String catalogItemId,
    CatalogItemParams params,
  );

  Future<Result<void>> delete(String workspaceId, String catalogItemId);
}
