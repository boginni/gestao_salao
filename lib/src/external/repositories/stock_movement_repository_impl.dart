import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/catalog_item_kind_enum.dart';
import '../../domain/dto/entities/product_stock_entity.dart';
import '../../domain/dto/entities/stock_movement_entity.dart';
import '../../domain/dto/params/stock_movement_params.dart';
import '../../domain/failures/catalog_item_not_found_failure.dart';
import '../../domain/failures/invalid_stock_movement_params_failure.dart';
import '../../domain/logic/stock_quantity_format.dart';
import '../../domain/repositories/stock_movement_repository.dart';
import '../datasources/catalog_item_datasource.dart';
import '../datasources/stock_movement_datasource.dart';

class StockMovementRepositoryImpl implements StockMovementRepository {
  const StockMovementRepositoryImpl(
    this.datasource,
    this.catalogItemDatasource, {
    this.quantityFormat = const StockQuantityFormat(),
  });

  final StockMovementDatasource datasource;

  final CatalogItemDatasource catalogItemDatasource;

  final StockQuantityFormat quantityFormat;

  @override
  Future<Result<List<StockMovementEntity>>> findByWorkspace(
    String workspaceId,
  ) async {
    try {
      return Result.success(await datasource.findByWorkspace(workspaceId));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<ProductStockEntity>> findProductStock(
    String workspaceId,
    String catalogItemId,
  ) async {
    try {
      final catalogItems = await catalogItemDatasource.findByWorkspace(
        workspaceId,
      );
      final product = catalogItems
          .where((catalogItem) => catalogItem.id == catalogItemId)
          .where(
            (catalogItem) => catalogItem.kind == CatalogItemKindEnum.product,
          )
          .firstOrNull;

      if (product == null) {
        return Result.failure(CatalogItemNotFoundFailure(StackTrace.current));
      }

      final movements = await datasource.findByItem(workspaceId, product.id);

      return Result.success(
        ProductStockEntity(
          product: product,
          movements: movements,
          quantityInStock: quantityFormat.quantityInStockOf(movements),
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> record(
    String workspaceId,
    String catalogItemId,
    StockMovementParams params,
  ) async {
    final quantity = params.quantity;
    final isQuantityAboveZero = quantity != null && quantity > 0;

    if (isQuantityAboveZero == false) {
      return Result.failure(
        InvalidStockMovementParamsFailure(StackTrace.current),
      );
    }

    final normalizedParams = StockMovementParams(
      direction: params.direction,
      quantity: quantity,
      reason: params.reason.trim(),
    );

    try {
      return Result.success(
        await datasource.record(workspaceId, catalogItemId, normalizedParams),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
