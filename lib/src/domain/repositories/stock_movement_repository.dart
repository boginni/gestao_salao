import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/product_stock_entity.dart';
import '../dto/entities/stock_movement_entity.dart';
import '../dto/params/stock_movement_params.dart';

/// Every member sees the stock; recording it fails with
/// `WorkspaceAccessDeniedFailure` for anyone but owners and admins.
abstract interface class StockMovementRepository {
  /// Every product's movements, the newest first.
  Future<Result<List<StockMovementEntity>>> findByWorkspace(String workspaceId);

  /// Fails with `CatalogItemNotFoundFailure` when [catalogItemId] isn't a
  /// product of the workspace.
  Future<Result<ProductStockEntity>> findProductStock(
    String workspaceId,
    String catalogItemId,
  );

  /// Fails with `InvalidStockMovementParamsFailure` before sending a quantity
  /// that isn't above 0.
  Future<Result<void>> record(
    String workspaceId,
    String catalogItemId,
    StockMovementParams params,
  );
}
