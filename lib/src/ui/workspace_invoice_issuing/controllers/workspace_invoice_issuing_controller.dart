import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/catalog_item_kind_enum.dart';
import '../../../domain/dto/params/invoice_issuing_params.dart';
import '../../../domain/failures/invalid_invoice_params_failure.dart';
import '../../../domain/failures/invalid_route_params_failure.dart';
import '../../../domain/failures/workspace_access_denied_failure.dart';
import '../../../domain/repositories/catalog_item_repository.dart';
import '../../../domain/repositories/client_repository.dart';
import '../../../domain/repositories/invoice_repository.dart';
import '../../../domain/repositories/legal_entity_repository.dart';
import '../entities/invoice_issuing_options_entity.dart';
import 'workspace_invoice_issuing_store.dart';

class WorkspaceInvoiceIssuingController {
  const WorkspaceInvoiceIssuingController(
    this.invoiceRepository,
    this.legalEntityRepository,
    this.clientRepository,
    this.catalogItemRepository, {
    required this.store,
    required this.workspaceId,
  });

  final InvoiceRepository invoiceRepository;

  final LegalEntityRepository legalEntityRepository;

  final ClientRepository clientRepository;

  final CatalogItemRepository catalogItemRepository;

  final WorkspaceInvoiceIssuingStore store;

  final String? workspaceId;

  /// The options load again on every visit, for a client or service
  /// registered meanwhile, without hiding a form already shown. A choice no
  /// longer offered is cleared; a single legal entity is chosen for the user.
  Future<void> init() async {
    final hasWorkspaceId = workspaceId?.isNotEmpty ?? false;

    if (hasWorkspaceId == false) {
      store.state = WorkspaceInvoiceIssuingStoreState.failure(
        InvalidRouteParamsFailure(StackTrace.current),
      );
      return;
    }

    final isFormShown = store.state is WorkspaceInvoiceIssuingStoreSuccessState;

    if (isFormShown == false) {
      store.state = WorkspaceInvoiceIssuingStoreState.loading();
    }

    final legalEntitiesResult = await legalEntityRepository.findByWorkspace(
      workspaceId ?? '',
    );
    final clientsResult = await clientRepository.findByWorkspace(
      workspaceId ?? '',
    );
    final servicesResult = await catalogItemRepository.findByWorkspace(
      workspaceId ?? '',
      kind: CatalogItemKindEnum.service,
    );

    for (final result in [legalEntitiesResult, clientsResult, servicesResult]) {
      if (result.isFailure) {
        store.state = WorkspaceInvoiceIssuingStoreState.failure(result.failure);

        final isAccessDenied = result.failure is WorkspaceAccessDeniedFailure;

        if (isAccessDenied) {
          return;
        }

        result.failure.throwError();
      }
    }

    final options = InvoiceIssuingOptionsEntity(
      legalEntities: legalEntitiesResult.success,
      clients: clientsResult.success,
      services: servicesResult.success,
    );

    keepOfferedChoices(options);
    store.state = WorkspaceInvoiceIssuingStoreState.success(options);
  }

  void keepOfferedChoices(InvoiceIssuingOptionsEntity options) {
    final legalEntityIds = options.legalEntities.map((entity) => entity.id);
    final clientIds = options.clients.map((client) => client.id);
    final serviceIds = options.services.map((service) => service.id);
    final hasSingleLegalEntity = options.legalEntities.length == 1;

    if (legalEntityIds.contains(store.legalEntityId) == false) {
      store.legalEntityId = hasSingleLegalEntity ? legalEntityIds.first : null;
    }

    if (clientIds.contains(store.clientId) == false) {
      store.clientId = null;
    }

    if (serviceIds.contains(store.serviceId) == false) {
      store.serviceId = null;
    }
  }

  /// [onIssued] gets the new invoice's id, whatever the authority answered:
  /// its page shows the outcome. Only a refused request stays on the form.
  Future<void> issue({required ValueChanged<String> onIssued}) async {
    final isFormValid = store.formKey.currentState?.validate() ?? false;
    final isIssueBlocked = isFormValid == false || store.isIssuing;

    if (isIssueBlocked) {
      return;
    }

    store.issuingFailure = null;
    store.isIssuing = true;

    final result = await invoiceRepository.issue(
      workspaceId ?? '',
      InvoiceIssuingParams(
        legalEntityId: store.legalEntityId ?? '',
        clientId: store.clientId ?? '',
        catalogItemId: store.serviceId ?? '',
      ),
    );

    store.isIssuing = false;

    if (result.isFailure) {
      store.issuingFailure = result.failure;

      final isExpected =
          result.failure is InvalidInvoiceParamsFailure ||
          result.failure is WorkspaceAccessDeniedFailure;

      if (isExpected) {
        return;
      }

      result.failure.throwError();
    }

    store.clientId = null;
    store.serviceId = null;
    onIssued(result.success.id);
  }
}
