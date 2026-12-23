import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/legal_entity_entity.dart';
import '../../domain/dto/params/legal_entity_params.dart';
import '../../domain/failures/invalid_legal_entity_params_failure.dart';
import '../../domain/failures/legal_entity_already_exists_failure.dart';
import '../../domain/failures/legal_entity_not_found_failure.dart';
import '../../domain/failures/workspace_access_denied_failure.dart';
import '../../domain/logic/legal_entity_params_format.dart';
import '../../domain/repositories/legal_entity_repository.dart';
import '../datasources/postgres_legal_entity_datasource.dart';
import '../datasources/postgres_member_datasource.dart';

class LegalEntityRepositoryImpl implements LegalEntityRepository {
  const LegalEntityRepositoryImpl(
    this.datasource,
    this.memberDatasource, {
    this.paramsFormat = const LegalEntityParamsFormat(),
  });

  final PostgresLegalEntityDatasource datasource;

  final PostgresMemberDatasource memberDatasource;

  final LegalEntityParamsFormat paramsFormat;

  @override
  Future<Result<List<LegalEntityEntity>>> findByWorkspace(
    String workspaceId, {
    required String requestedByUserId,
  }) async {
    try {
      final canManageWorkspace = await memberDatasource.canManageMembers(
        workspaceId,
        userId: requestedByUserId,
      );

      if (canManageWorkspace == false) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      return Result.success(await datasource.findByWorkspace(workspaceId));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<LegalEntityEntity>> create(
    String workspaceId,
    LegalEntityParams params, {
    required String requestedByUserId,
  }) async {
    final normalizedParams = paramsFormat.normalize(params);
    final hasInvalidParams = !paramsFormat.isValid(normalizedParams);

    if (hasInvalidParams) {
      return Result.failure(
        InvalidLegalEntityParamsFailure(StackTrace.current),
      );
    }

    try {
      final canManageWorkspace = await memberDatasource.canManageMembers(
        workspaceId,
        userId: requestedByUserId,
      );

      if (canManageWorkspace == false) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      final isCnpjTaken = await datasource.isCnpjTaken(
        workspaceId,
        normalizedParams.cnpj,
      );

      if (isCnpjTaken) {
        return Result.failure(
          LegalEntityAlreadyExistsFailure(StackTrace.current),
        );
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
  Future<Result<LegalEntityEntity>> update(
    String workspaceId,
    String legalEntityId,
    LegalEntityParams params, {
    required String requestedByUserId,
  }) async {
    final normalizedParams = paramsFormat.normalize(params);
    final hasInvalidParams = !paramsFormat.isValid(normalizedParams);

    if (hasInvalidParams) {
      return Result.failure(
        InvalidLegalEntityParamsFailure(StackTrace.current),
      );
    }

    try {
      final canManageWorkspace = await memberDatasource.canManageMembers(
        workspaceId,
        userId: requestedByUserId,
      );

      if (canManageWorkspace == false) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      final doesLegalEntityExist = await datasource.exists(
        workspaceId,
        legalEntityId,
      );

      if (doesLegalEntityExist == false) {
        return Result.failure(LegalEntityNotFoundFailure(StackTrace.current));
      }

      final isCnpjTaken = await datasource.isCnpjTaken(
        workspaceId,
        normalizedParams.cnpj,
        exceptLegalEntityId: legalEntityId,
      );

      if (isCnpjTaken) {
        return Result.failure(
          LegalEntityAlreadyExistsFailure(StackTrace.current),
        );
      }

      return Result.success(
        await datasource.update(
          workspaceId,
          legalEntityId,
          normalizedParams,
          changedByUserId: requestedByUserId,
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
