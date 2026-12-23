import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/price_sheet_entity.dart';
import '../../domain/dto/entities/price_table_entity.dart';
import '../../domain/dto/params/price_table_params.dart';
import '../../domain/failures/invalid_price_table_params_failure.dart';
import '../../domain/repositories/price_table_repository.dart';
import '../datasources/catalog_item_datasource.dart';
import '../datasources/price_table_datasource.dart';

class PriceTableRepositoryImpl implements PriceTableRepository {
  const PriceTableRepositoryImpl(this.datasource, this.catalogItemDatasource);

  final PriceTableDatasource datasource;

  final CatalogItemDatasource catalogItemDatasource;

  /// REFACTOR: one request per table; a single sheet endpoint once tables
  /// grow.
  @override
  Future<Result<PriceSheetEntity>> findPriceSheet(String workspaceId) async {
    try {
      final priceTables = await datasource.findByWorkspace(workspaceId);
      final catalogItems = await catalogItemDatasource.findByWorkspace(
        workspaceId,
      );
      final priceCentsByTableIdAndItemId = <String, Map<String, int>>{};

      for (final priceTable in priceTables) {
        priceCentsByTableIdAndItemId[priceTable.id] = await datasource
            .findPrices(workspaceId, priceTable.id);
      }

      return Result.success(
        PriceSheetEntity(
          priceTables: priceTables,
          catalogItems: catalogItems,
          priceCentsByTableIdAndItemId: priceCentsByTableIdAndItemId,
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<PriceTableEntity>> create(
    String workspaceId,
    PriceTableParams params,
  ) async {
    final normalizedParams = PriceTableParams(name: params.name.trim());

    if (normalizedParams.name.isEmpty) {
      return Result.failure(InvalidPriceTableParamsFailure(StackTrace.current));
    }

    try {
      return Result.success(
        await datasource.create(workspaceId, normalizedParams),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<PriceTableEntity>> rename(
    String workspaceId,
    String priceTableId,
    PriceTableParams params,
  ) async {
    final normalizedParams = PriceTableParams(name: params.name.trim());

    if (normalizedParams.name.isEmpty) {
      return Result.failure(InvalidPriceTableParamsFailure(StackTrace.current));
    }

    try {
      return Result.success(
        await datasource.rename(workspaceId, priceTableId, normalizedParams),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> setPrice(
    String workspaceId,
    String priceTableId,
    String catalogItemId, {
    required int? priceCents,
  }) async {
    if (priceCents == null || priceCents < 0) {
      return Result.failure(InvalidPriceTableParamsFailure(StackTrace.current));
    }

    try {
      return Result.success(
        await datasource.setPrice(
          workspaceId,
          priceTableId,
          catalogItemId,
          priceCents,
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
