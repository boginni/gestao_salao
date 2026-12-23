import 'package:dio/dio.dart';

import '../../domain/dto/entities/price_table_entity.dart';
import '../../domain/dto/params/price_table_params.dart';
import '../../domain/failures/invalid_price_table_params_failure.dart';
import '../../domain/failures/price_table_not_found_failure.dart';
import '../../domain/failures/workspace_access_denied_failure.dart';
import '../dto/models/price_table_model.dart';

/// Throws `WorkspaceAccessDeniedFailure`, `InvalidPriceTableParamsFailure`
/// and `PriceTableNotFoundFailure` as the server answers them.
class PriceTableDatasource {
  const PriceTableDatasource(this.dio);

  final Dio dio;

  String priceTablesPath(String workspaceId) {
    return '/workspaces/${Uri.encodeComponent(workspaceId)}/price-tables';
  }

  Future<List<PriceTableEntity>> findByWorkspace(String workspaceId) async {
    try {
      final response = await dio.get<List<dynamic>>(
        priceTablesPath(workspaceId),
      );
      final priceTables = response.data ?? [];

      return priceTables
          .cast<Map<String, dynamic>>()
          .map(PriceTableModel.fromJson)
          .toList();
    } on DioException catch (error) {
      throw failureFromAnswer(error);
    }
  }

  Future<PriceTableEntity> create(
    String workspaceId,
    PriceTableParams params,
  ) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        priceTablesPath(workspaceId),
        data: {'name': params.name},
      );

      return PriceTableModel.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw failureFromAnswer(error);
    }
  }

  Future<PriceTableEntity> rename(
    String workspaceId,
    String priceTableId,
    PriceTableParams params,
  ) async {
    try {
      final response = await dio.patch<Map<String, dynamic>>(
        '${priceTablesPath(workspaceId)}/${Uri.encodeComponent(priceTableId)}',
        data: {'name': params.name},
      );

      return PriceTableModel.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw failureFromAnswer(error);
    }
  }

  /// Each priced item's id with its price in cents.
  Future<Map<String, int>> findPrices(
    String workspaceId,
    String priceTableId,
  ) async {
    try {
      final response = await dio.get<List<dynamic>>(
        '${priceTablesPath(workspaceId)}'
        '/${Uri.encodeComponent(priceTableId)}/prices',
      );
      final prices = response.data ?? [];

      return {
        for (final price in prices.cast<Map<String, dynamic>>())
          price['catalogItemId'] as String? ?? '':
              price['priceCents'] as int? ?? 0,
      };
    } on DioException catch (error) {
      throw failureFromAnswer(error);
    }
  }

  Future<void> setPrice(
    String workspaceId,
    String priceTableId,
    String catalogItemId,
    int priceCents,
  ) async {
    try {
      await dio.put<Map<String, dynamic>>(
        '${priceTablesPath(workspaceId)}'
        '/${Uri.encodeComponent(priceTableId)}'
        '/prices/${Uri.encodeComponent(catalogItemId)}',
        data: {'priceCents': priceCents},
      );
    } on DioException catch (error) {
      throw failureFromAnswer(error);
    }
  }

  /// The server's expected answers, or the error itself.
  Exception failureFromAnswer(DioException error) {
    return switch (error.response?.statusCode) {
      400 => InvalidPriceTableParamsFailure(error.stackTrace),
      403 => WorkspaceAccessDeniedFailure(error.stackTrace),
      404 => PriceTableNotFoundFailure(error.stackTrace),
      _ => error,
    };
  }
}
