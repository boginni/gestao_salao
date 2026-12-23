import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/financial_record_entity.dart';
import '../../domain/dto/params/financial_record_params.dart';
import '../../domain/failures/invalid_financial_record_params_failure.dart';
import '../../domain/failures/workspace_access_denied_failure.dart';
import '../../domain/repositories/financial_record_repository.dart';
import '../datasources/postgres_financial_record_datasource.dart';
import '../datasources/postgres_member_datasource.dart';

class FinancialRecordRepositoryImpl implements FinancialRecordRepository {
  const FinancialRecordRepositoryImpl(this.datasource, this.memberDatasource);

  final PostgresFinancialRecordDatasource datasource;

  final PostgresMemberDatasource memberDatasource;

  Future<bool> cannotManage(String workspaceId, String userId) async {
    final canManage = await memberDatasource.canManageMembers(
      workspaceId,
      userId: userId,
    );

    return canManage == false;
  }

  @override
  Future<Result<List<FinancialRecordEntity>>> findByWorkspace(
    String workspaceId, {
    required String requestedByUserId,
  }) async {
    try {
      if (await cannotManage(workspaceId, requestedByUserId)) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      return Result.success(await datasource.findByWorkspace(workspaceId));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<FinancialRecordEntity>> record(
    String workspaceId,
    FinancialRecordParams params, {
    required String requestedByUserId,
  }) async {
    final normalizedParams = FinancialRecordParams(
      direction: params.direction,
      amountCents: params.amountCents,
      description: params.description.trim(),
    );
    final amountCents = normalizedParams.amountCents;
    final hasDirection = normalizedParams.direction != null;
    final isAmountAboveZero = amountCents != null && amountCents > 0;
    final hasDescription = normalizedParams.description.isNotEmpty;
    final isValid = hasDirection && isAmountAboveZero && hasDescription;

    if (isValid == false) {
      return Result.failure(
        InvalidFinancialRecordParamsFailure(StackTrace.current),
      );
    }

    try {
      if (await cannotManage(workspaceId, requestedByUserId)) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      return Result.success(
        await datasource.insert(
          workspaceId,
          normalizedParams,
          createdByUserId: requestedByUserId,
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
