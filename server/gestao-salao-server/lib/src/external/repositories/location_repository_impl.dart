import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/location_entity.dart';
import '../../domain/dto/params/location_params.dart';
import '../../domain/failures/invalid_location_params_failure.dart';
import '../../domain/failures/location_not_found_failure.dart';
import '../../domain/failures/workspace_access_denied_failure.dart';
import '../../domain/logic/location_params_format.dart';
import '../../domain/repositories/location_repository.dart';
import '../datasources/postgres_legal_entity_datasource.dart';
import '../datasources/postgres_location_datasource.dart';
import '../datasources/postgres_member_datasource.dart';

class LocationRepositoryImpl implements LocationRepository {
  const LocationRepositoryImpl(
    this.datasource,
    this.legalEntityDatasource,
    this.memberDatasource, {
    this.paramsFormat = const LocationParamsFormat(),
  });

  final PostgresLocationDatasource datasource;

  final PostgresLegalEntityDatasource legalEntityDatasource;

  final PostgresMemberDatasource memberDatasource;

  final LocationParamsFormat paramsFormat;

  @override
  Future<Result<List<LocationEntity>>> findByWorkspace(
    String workspaceId, {
    required String requestedByUserId,
  }) async {
    try {
      final role = await memberDatasource.findRole(
        workspaceId,
        requestedByUserId,
      );

      if (role == null) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      return Result.success(await datasource.findByWorkspace(workspaceId));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<LocationEntity>> create(
    String workspaceId,
    LocationParams params, {
    required String requestedByUserId,
  }) async {
    final normalizedParams = paramsFormat.normalize(params);
    final hasInvalidParams = !paramsFormat.isValid(normalizedParams);

    if (hasInvalidParams) {
      return Result.failure(InvalidLocationParamsFailure(StackTrace.current));
    }

    try {
      final failure = await failureBeforeSaving(
        workspaceId,
        normalizedParams,
        requestedByUserId: requestedByUserId,
      );

      if (failure != null) {
        return Result.failure(failure);
      }

      return Result.success(
        await datasource.insert(
          workspaceId,
          normalizedParams,
          changedByUserId: requestedByUserId,
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<LocationEntity>> update(
    String workspaceId,
    String locationId,
    LocationParams params, {
    required String requestedByUserId,
  }) async {
    final normalizedParams = paramsFormat.normalize(params);
    final hasInvalidParams = !paramsFormat.isValid(normalizedParams);

    if (hasInvalidParams) {
      return Result.failure(InvalidLocationParamsFailure(StackTrace.current));
    }

    try {
      final failure = await failureBeforeSaving(
        workspaceId,
        normalizedParams,
        requestedByUserId: requestedByUserId,
      );

      if (failure != null) {
        return Result.failure(failure);
      }

      final doesLocationExist = await datasource.exists(
        workspaceId,
        locationId,
      );

      if (doesLocationExist == false) {
        return Result.failure(LocationNotFoundFailure(StackTrace.current));
      }

      return Result.success(
        await datasource.update(
          workspaceId,
          locationId,
          normalizedParams,
          changedByUserId: requestedByUserId,
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  /// Why [params] can't be saved by [requestedByUserId], or null when it can.
  Future<Failure?> failureBeforeSaving(
    String workspaceId,
    LocationParams params, {
    required String requestedByUserId,
  }) async {
    final canManageWorkspace = await memberDatasource.canManageMembers(
      workspaceId,
      userId: requestedByUserId,
    );

    if (canManageWorkspace == false) {
      return WorkspaceAccessDeniedFailure(StackTrace.current);
    }

    final defaultLegalEntityId = params.defaultLegalEntityId;

    if (defaultLegalEntityId == null) {
      return null;
    }

    final isDefaultLegalEntityInWorkspace = await legalEntityDatasource.exists(
      workspaceId,
      defaultLegalEntityId,
    );

    if (isDefaultLegalEntityInWorkspace == false) {
      return InvalidLocationParamsFailure(StackTrace.current);
    }

    return null;
  }
}
