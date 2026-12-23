import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/price_sheet_entity.dart';
import '../dto/entities/price_table_entity.dart';
import '../dto/params/price_table_params.dart';

/// Every member sees the price tables; changing them fails with
/// `WorkspaceAccessDeniedFailure` for anyone but owners and admins.
abstract interface class PriceTableRepository {
  Future<Result<PriceSheetEntity>> findPriceSheet(String workspaceId);

  /// Starts with the default table's prices. Fails with
  /// `InvalidPriceTableParamsFailure` before sending an empty name.
  Future<Result<PriceTableEntity>> create(
    String workspaceId,
    PriceTableParams params,
  );

  /// Fails like [create], and with `PriceTableNotFoundFailure`.
  Future<Result<PriceTableEntity>> rename(
    String workspaceId,
    String priceTableId,
    PriceTableParams params,
  );

  /// Fails with `InvalidPriceTableParamsFailure` before sending a missing or
  /// negative price, and with `PriceTableNotFoundFailure`.
  Future<Result<void>> setPrice(
    String workspaceId,
    String priceTableId,
    String catalogItemId, {
    required int? priceCents,
  });
}
