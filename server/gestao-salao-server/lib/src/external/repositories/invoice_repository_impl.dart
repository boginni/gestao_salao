import 'dart:convert';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/catalog_item_kind_enum.dart';
import '../../domain/dto/entities/invoice_entity.dart';
import '../../domain/dto/entities/invoice_event_kind_enum.dart';
import '../../domain/dto/entities/invoice_gateway_answer_entity.dart';
import '../../domain/dto/entities/invoice_summary_entity.dart';
import '../../domain/dto/params/invoice_issuing_params.dart';
import '../../domain/failures/invalid_invoice_params_failure.dart';
import '../../domain/failures/invoice_not_found_failure.dart';
import '../../domain/failures/workspace_access_denied_failure.dart';
import '../../domain/logic/invoice_data_format.dart';
import '../../domain/repositories/invoice_repository.dart';
import '../datasources/invoice_gateway_datasource.dart';
import '../datasources/postgres_catalog_item_datasource.dart';
import '../datasources/postgres_client_datasource.dart';
import '../datasources/postgres_invoice_datasource.dart';
import '../datasources/postgres_legal_entity_datasource.dart';
import '../datasources/postgres_member_datasource.dart';
import '../formats/invoice_gateway_json_format.dart';

class InvoiceRepositoryImpl implements InvoiceRepository {
  const InvoiceRepositoryImpl(
    this.datasource,
    this.gatewayDatasource,
    this.memberDatasource,
    this.legalEntityDatasource,
    this.clientDatasource,
    this.catalogItemDatasource, {
    this.dataFormat = const InvoiceDataFormat(),
    this.gatewayJsonFormat = const InvoiceGatewayJsonFormat(),
    this.series = '1',
    this.nationalTaxCode = '060101',
  });

  final PostgresInvoiceDatasource datasource;

  final InvoiceGatewayDatasource gatewayDatasource;

  final PostgresMemberDatasource memberDatasource;

  final PostgresLegalEntityDatasource legalEntityDatasource;

  final PostgresClientDatasource clientDatasource;

  final PostgresCatalogItemDatasource catalogItemDatasource;

  final InvoiceDataFormat dataFormat;

  final InvoiceGatewayJsonFormat gatewayJsonFormat;

  /// Every legal entity numbers its invoices in this one series.
  final String series;

  /// Barbershop, hairdressing, manicure and the like, in the national list.
  /// REFACTOR: each service should carry its own.
  final String nationalTaxCode;

  Future<bool> cannotManage(String workspaceId, String userId) async {
    final canManage = await memberDatasource.canManageMembers(
      workspaceId,
      userId: userId,
    );

    return canManage == false;
  }

  @override
  Future<Result<List<InvoiceSummaryEntity>>> findByWorkspace(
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
  Future<Result<InvoiceEntity>> findById(
    String workspaceId,
    String invoiceId, {
    required String requestedByUserId,
  }) async {
    try {
      if (await cannotManage(workspaceId, requestedByUserId)) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      final invoice = await datasource.findById(workspaceId, invoiceId);

      if (invoice == null) {
        return Result.failure(InvoiceNotFoundFailure(StackTrace.current));
      }

      return Result.success(invoice);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  /// The first event is saved before the gateway is called, so an invoice
  /// that was sent is never lost, whatever happens next.
  @override
  Future<Result<InvoiceEntity>> issue(
    String workspaceId,
    InvoiceIssuingParams params, {
    required String requestedByUserId,
  }) async {
    try {
      if (await cannotManage(workspaceId, requestedByUserId)) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      final invoiceData = await invoiceDataFromRecords(workspaceId, params);

      if (invoiceData == null) {
        return Result.failure(InvalidInvoiceParamsFailure(StackTrace.current));
      }

      final dps = gatewayJsonFormat.dpsFromInvoiceData(
        invoiceData,
        issuedAt: DateTime.now().toUtc(),
      );
      final invoiceId = await datasource.insertWithFirstEvent(
        workspaceId: workspaceId,
        legalEntityId: params.legalEntityId,
        series: series,
        number: invoiceData['number'] as int,
        createdByUserId: requestedByUserId,
        kind: InvoiceEventKindEnum.issueRequested,
        invoiceData: invoiceData,
        requestBody: jsonEncode(dps),
      );

      await sendToGateway(
        workspaceId: workspaceId,
        invoiceId: invoiceId,
        requestedByUserId: requestedByUserId,
        invoiceData: invoiceData,
        dps: dps,
      );

      final invoice = await datasource.findById(workspaceId, invoiceId);

      if (invoice == null) {
        return Result.failure(InvoiceNotFoundFailure(StackTrace.current));
      }

      return Result.success(invoice);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  /// Null when a record isn't in the workspace, or the item is a product.
  Future<Map<String, dynamic>?> invoiceDataFromRecords(
    String workspaceId,
    InvoiceIssuingParams params,
  ) async {
    final legalEntities = await legalEntityDatasource.findByWorkspace(
      workspaceId,
    );
    final clients = await clientDatasource.findByWorkspace(workspaceId);
    final catalogItems = await catalogItemDatasource.findByWorkspace(
      workspaceId,
    );
    final legalEntity = legalEntities
        .where((legalEntity) => legalEntity.id == params.legalEntityId)
        .firstOrNull;
    final client = clients
        .where((client) => client.id == params.clientId)
        .firstOrNull;
    final service = catalogItems
        .where((catalogItem) => catalogItem.id == params.catalogItemId)
        .where((catalogItem) => catalogItem.kind == CatalogItemKindEnum.service)
        .firstOrNull;

    final isAnyRecordMissing =
        legalEntity == null || client == null || service == null;

    if (isAnyRecordMissing) {
      return null;
    }

    final number = await datasource.findNextNumber(legalEntity.id, series);

    return dataFormat.fromRecords(
      series: series,
      number: number,
      nationalTaxCode: nationalTaxCode,
      legalEntity: legalEntity,
      client: client,
      catalogItem: service,
    );
  }

  /// Saves what came back as the next event. Not reaching the gateway is an
  /// answer too: the invoice fails, and whoever looks knows it wasn't
  /// confirmed.
  Future<void> sendToGateway({
    required String workspaceId,
    required String invoiceId,
    required String requestedByUserId,
    required Map<String, dynamic> invoiceData,
    required Map<String, dynamic> dps,
  }) async {
    InvoiceGatewayAnswerEntity? answer;
    String unreachableReason = '';

    try {
      answer = await gatewayDatasource.issueNfse(dps);
    } on Exception catch (error) {
      unreachableReason = error.toString();
    }

    final responseBody = answer?.responseBody;
    final statusCode = answer?.statusCode;
    final kind = switch (statusCode) {
      201 => InvoiceEventKindEnum.issued,
      422 => InvoiceEventKindEnum.rejected,
      _ => InvoiceEventKindEnum.failed,
    };

    final learntData = switch (kind) {
      InvoiceEventKindEnum.issued => {
        'nfse': gatewayJsonFormat.nfseOf(responseBody ?? ''),
      },
      InvoiceEventKindEnum.rejected => {
        'errors': gatewayJsonFormat.errorsOf(responseBody ?? ''),
      },
      _ => {
        'failure': {
          'gatewayStatusCode': statusCode,
          'reason': unreachableReason,
        },
      },
    };

    final eventData = {...invoiceData, ...learntData};

    if (kind == InvoiceEventKindEnum.issued) {
      await datasource.appendIssuedEvent(
        workspaceId: workspaceId,
        invoiceId: invoiceId,
        createdByUserId: requestedByUserId,
        invoiceData: eventData,
        responseBody: responseBody,
        amountCents: dataFormat.totalCentsOf(invoiceData),
        description: dataFormat.itemNamesOf(invoiceData),
      );
      return;
    }

    await datasource.appendEvent(
      workspaceId: workspaceId,
      invoiceId: invoiceId,
      createdByUserId: requestedByUserId,
      kind: kind,
      invoiceData: eventData,
      requestBody: null,
      responseBody: responseBody,
    );
  }
}
