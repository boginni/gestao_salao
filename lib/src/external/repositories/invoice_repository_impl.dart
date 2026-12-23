import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/invoice_entity.dart';
import '../../domain/dto/entities/invoice_summary_entity.dart';
import '../../domain/dto/params/invoice_issuing_params.dart';
import '../../domain/repositories/invoice_repository.dart';
import '../datasources/invoice_datasource.dart';

class InvoiceRepositoryImpl implements InvoiceRepository {
  const InvoiceRepositoryImpl(this.datasource);

  final InvoiceDatasource datasource;

  @override
  Future<Result<List<InvoiceSummaryEntity>>> findByWorkspace(
    String workspaceId,
  ) async {
    try {
      return Result.success(await datasource.findByWorkspace(workspaceId));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<InvoiceEntity>> findById(
    String workspaceId,
    String invoiceId,
  ) async {
    try {
      return Result.success(await datasource.findById(workspaceId, invoiceId));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<InvoiceEntity>> issue(
    String workspaceId,
    InvoiceIssuingParams params,
  ) async {
    try {
      return Result.success(await datasource.issue(workspaceId, params));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
