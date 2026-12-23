import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/stock_movement_entity.dart';
import '../dto/params/stock_movement_params.dart';

/// Every member sees a product's movements; only owners and admins record
/// them. Anyone else gets a `WorkspaceAccessDeniedFailure`, and an item that
/// isn't in the workspace a `CatalogItemNotFoundFailure`.
abstract interface class StockMovementRepository {
  /// Every product's movements, the newest first.
  Future<Result<List<StockMovementEntity>>> findByWorkspace(
    String workspaceId, {
    required String requestedByUserId,
  });

  /// The newest first.
  Future<Result<List<StockMovementEntity>>> findByItem(
    String workspaceId,
    String catalogItemId, {
    required String requestedByUserId,
  });

  /// Fails with `InvalidStockMovementParamsFailure` for a service, no
  /// direction, or a quantity that isn't above 0.
  Future<Result<StockMovementEntity>> record(
    String workspaceId,
    String catalogItemId,
    StockMovementParams params, {
    required String requestedByUserId,
  });
}
