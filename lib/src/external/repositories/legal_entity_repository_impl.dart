import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/legal_entity_entity.dart';
import '../../domain/dto/params/legal_entity_params.dart';
import '../../domain/failures/invalid_legal_entity_params_failure.dart';
import '../../domain/failures/legal_entity_not_found_failure.dart';
import '../../domain/logic/legal_entity_params_format.dart';
import '../../domain/repositories/legal_entity_repository.dart';
import '../datasources/legal_entity_datasource.dart';

class LegalEntityRepositoryImpl implements LegalEntityRepository {
  const LegalEntityRepositoryImpl(
    this.datasource, {
    this.paramsFormat = const LegalEntityParamsFormat(),
  });

  final LegalEntityDatasource datasource;

  final LegalEntityParamsFormat paramsFormat;

  @override
  Future<Result<List<LegalEntityEntity>>> findByWorkspace(
    String workspaceId,
  ) async {
    try {
      return Result.success(await datasource.findByWorkspace(workspaceId));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<LegalEntityEntity>> findById(
    String workspaceId,
    String legalEntityId,
  ) async {
    try {
      final legalEntities = await datasource.findByWorkspace(workspaceId);
      final legalEntity = legalEntities
          .where((legalEntity) => legalEntity.id == legalEntityId)
          .firstOrNull;

      if (legalEntity == null) {
        return Result.failure(LegalEntityNotFoundFailure(StackTrace.current));
      }

      return Result.success(legalEntity);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<LegalEntityEntity>> create(
    String workspaceId,
    LegalEntityParams params,
  ) async {
    final normalizedParams = paramsFormat.normalize(params);
    final hasInvalidParams = !paramsFormat.isValid(normalizedParams);

    if (hasInvalidParams) {
      return Result.failure(
        InvalidLegalEntityParamsFailure(StackTrace.current),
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
  Future<Result<LegalEntityEntity>> update(
    String workspaceId,
    String legalEntityId,
    LegalEntityParams params,
  ) async {
    final normalizedParams = paramsFormat.normalize(params);
    final hasInvalidParams = !paramsFormat.isValid(normalizedParams);

    if (hasInvalidParams) {
      return Result.failure(
        InvalidLegalEntityParamsFailure(StackTrace.current),
      );
    }

    try {
      return Result.success(
        await datasource.update(workspaceId, legalEntityId, normalizedParams),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
