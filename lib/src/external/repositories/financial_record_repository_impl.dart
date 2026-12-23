import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/financial_record_entity.dart';
import '../../domain/dto/entities/financial_summary_entity.dart';
import '../../domain/dto/params/financial_record_params.dart';
import '../../domain/failures/financial_record_not_found_failure.dart';
import '../../domain/failures/invalid_financial_record_params_failure.dart';
import '../../domain/logic/financial_summary_format.dart';
import '../../domain/repositories/financial_record_repository.dart';
import '../datasources/financial_record_datasource.dart';

class FinancialRecordRepositoryImpl implements FinancialRecordRepository {
  const FinancialRecordRepositoryImpl(
    this.datasource, {
    this.summaryFormat = const FinancialSummaryFormat(),
  });

  final FinancialRecordDatasource datasource;

  final FinancialSummaryFormat summaryFormat;

  @override
  Future<Result<FinancialSummaryEntity>> findSummary(
    String workspaceId,
  ) async {
    try {
      final records = await datasource.findByWorkspace(workspaceId);

      return Result.success(summaryFormat.summaryOf(records));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  // REFACTOR: the server has no single-record endpoint yet, so this
  // filters the workspace's list.
  @override
  Future<Result<FinancialRecordEntity>> findById(
    String workspaceId,
    String recordId,
  ) async {
    try {
      final records = await datasource.findByWorkspace(workspaceId);
      final matchingRecords = records.where((record) => record.id == recordId);

      if (matchingRecords.isEmpty) {
        return Result.failure(
          FinancialRecordNotFoundFailure(StackTrace.current),
        );
      }

      return Result.success(matchingRecords.first);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> record(
    String workspaceId,
    FinancialRecordParams params,
  ) async {
    final normalizedParams = FinancialRecordParams(
      direction: params.direction,
      amountCents: params.amountCents,
      description: params.description.trim(),
    );
    final amountCents = normalizedParams.amountCents;
    final isAmountAboveZero = amountCents != null && amountCents > 0;
    final hasDescription = normalizedParams.description.isNotEmpty;
    final isValid = isAmountAboveZero && hasDescription;

    if (isValid == false) {
      return Result.failure(
        InvalidFinancialRecordParamsFailure(StackTrace.current),
      );
    }

    try {
      return Result.success(
        await datasource.record(workspaceId, normalizedParams),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
