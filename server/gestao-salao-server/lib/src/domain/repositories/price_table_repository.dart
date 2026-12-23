import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/item_price_entity.dart';
import '../dto/entities/price_table_entity.dart';
import '../dto/params/item_price_params.dart';
import '../dto/params/price_table_params.dart';

/// Every member sees the price tables; only owners and admins change them.
/// Anyone else gets a `WorkspaceAccessDeniedFailure`.
abstract interface class PriceTableRepository {
  /// The default table first, then the others by name.
  Future<Result<List<PriceTableEntity>>> findByWorkspace(
    String workspaceId, {
    required String requestedByUserId,
  });

  /// Starts with the default table's prices. Fails with
  /// `InvalidPriceTableParamsFailure` for an empty name.
  Future<Result<PriceTableEntity>> create(
    String workspaceId,
    PriceTableParams params, {
    required String requestedByUserId,
  });

  /// Like [create], and fails with `PriceTableNotFoundFailure`.
  Future<Result<PriceTableEntity>> rename(
    String workspaceId,
    String priceTableId,
    PriceTableParams params, {
    required String requestedByUserId,
  });

  /// Fails with `PriceTableNotFoundFailure`.
  Future<Result<List<ItemPriceEntity>>> findPrices(
    String workspaceId,
    String priceTableId, {
    required String requestedByUserId,
  });

  /// Fails with `InvalidPriceTableParamsFailure` for a negative or missing
  /// price, and `PriceTableNotFoundFailure` when the table or the item isn't
  /// in the workspace.
  Future<Result<ItemPriceEntity>> setPrice(
    String workspaceId,
    String priceTableId,
    String catalogItemId,
    ItemPriceParams params, {
    required String requestedByUserId,
  });
}
