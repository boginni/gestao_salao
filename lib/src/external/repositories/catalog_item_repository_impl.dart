import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/catalog_item_entity.dart';
import '../../domain/dto/entities/catalog_item_kind_enum.dart';
import '../../domain/dto/params/catalog_item_params.dart';
import '../../domain/failures/catalog_item_not_found_failure.dart';
import '../../domain/failures/invalid_catalog_item_params_failure.dart';
import '../../domain/logic/catalog_item_params_format.dart';
import '../../domain/repositories/catalog_item_repository.dart';
import '../datasources/catalog_item_datasource.dart';

class CatalogItemRepositoryImpl implements CatalogItemRepository {
  const CatalogItemRepositoryImpl(
    this.datasource, {
    this.paramsFormat = const CatalogItemParamsFormat(),
  });

  final CatalogItemDatasource datasource;

  final CatalogItemParamsFormat paramsFormat;

  /// REFACTOR: the server sends both kinds; filter there once catalogs grow.
  @override
  Future<Result<List<CatalogItemEntity>>> findByWorkspace(
    String workspaceId, {
    required CatalogItemKindEnum kind,
  }) async {
    try {
      final catalogItems = await datasource.findByWorkspace(workspaceId);

      return Result.success(
        catalogItems.where((catalogItem) => catalogItem.kind == kind).toList(),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<CatalogItemEntity>> findById(
    String workspaceId,
    String catalogItemId,
  ) async {
    try {
      final catalogItems = await datasource.findByWorkspace(workspaceId);
      final catalogItem = catalogItems
          .where((catalogItem) => catalogItem.id == catalogItemId)
          .firstOrNull;

      if (catalogItem == null) {
        return Result.failure(CatalogItemNotFoundFailure(StackTrace.current));
      }

      return Result.success(catalogItem);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<CatalogItemEntity>> create(
    String workspaceId,
    CatalogItemParams params,
  ) async {
    final normalizedParams = paramsFormat.normalize(params);
    final hasInvalidParams = paramsFormat.isValid(normalizedParams) == false;

    if (hasInvalidParams) {
      return Result.failure(
        InvalidCatalogItemParamsFailure(StackTrace.current),
      );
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
  Future<Result<CatalogItemEntity>> update(
    String workspaceId,
    String catalogItemId,
    CatalogItemParams params,
  ) async {
    final normalizedParams = paramsFormat.normalize(params);
    final hasInvalidParams = paramsFormat.isValid(normalizedParams) == false;

    if (hasInvalidParams) {
      return Result.failure(
        InvalidCatalogItemParamsFailure(StackTrace.current),
      );
    }

    try {
      return Result.success(
        await datasource.update(workspaceId, catalogItemId, normalizedParams),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> delete(String workspaceId, String catalogItemId) async {
    try {
      return Result.success(
        await datasource.delete(workspaceId, catalogItemId),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
