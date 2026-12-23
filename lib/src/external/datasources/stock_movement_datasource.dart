import 'package:dio/dio.dart';

import '../../domain/dto/entities/stock_movement_entity.dart';
import '../../domain/dto/params/stock_movement_params.dart';
import '../../domain/failures/catalog_item_not_found_failure.dart';
import '../../domain/failures/invalid_stock_movement_params_failure.dart';
import '../../domain/failures/workspace_access_denied_failure.dart';
import '../dto/models/stock_movement_model.dart';

/// Throws `WorkspaceAccessDeniedFailure`, `InvalidStockMovementParamsFailure`
/// and `CatalogItemNotFoundFailure` as the server answers them.
class StockMovementDatasource {
  const StockMovementDatasource(this.dio);

  final Dio dio;

  String stockMovementsPath(String workspaceId, String catalogItemId) {
    return '/workspaces/${Uri.encodeComponent(workspaceId)}'
        '/catalog-items/${Uri.encodeComponent(catalogItemId)}/stock-movements';
  }

  /// Every product's movements, the newest first.
  Future<List<StockMovementEntity>> findByWorkspace(String workspaceId) async {
    try {
      final response = await dio.get<List<dynamic>>(
        '/workspaces/${Uri.encodeComponent(workspaceId)}/stock-movements',
      );
      final movements = response.data ?? [];

      return movements
          .cast<Map<String, dynamic>>()
          .map(StockMovementModel.fromJson)
          .toList();
    } on DioException catch (error) {
      throw failureFromAnswer(error);
    }
  }

  /// The newest first.
  Future<List<StockMovementEntity>> findByItem(
    String workspaceId,
    String catalogItemId,
  ) async {
    try {
      final response = await dio.get<List<dynamic>>(
        stockMovementsPath(workspaceId, catalogItemId),
      );
      final movements = response.data ?? [];

      return movements
          .cast<Map<String, dynamic>>()
          .map(StockMovementModel.fromJson)
          .toList();
    } on DioException catch (error) {
      throw failureFromAnswer(error);
    }
  }

  Future<void> record(
    String workspaceId,
    String catalogItemId,
    StockMovementParams params,
  ) async {
    try {
      await dio.post<Map<String, dynamic>>(
        stockMovementsPath(workspaceId, catalogItemId),
        data: {
          'direction': params.direction.name,
          'quantity': params.quantity,
          'reason': params.reason,
        },
      );
    } on DioException catch (error) {
      throw failureFromAnswer(error);
    }
  }

  /// The server's expected answers, or the error itself.
  Exception failureFromAnswer(DioException error) {
    return switch (error.response?.statusCode) {
      400 => InvalidStockMovementParamsFailure(error.stackTrace),
      403 => WorkspaceAccessDeniedFailure(error.stackTrace),
      404 => CatalogItemNotFoundFailure(error.stackTrace),
      _ => error,
    };
  }
}
