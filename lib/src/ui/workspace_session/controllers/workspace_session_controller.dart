import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/dto/entities/catalog_item_kind_enum.dart';
import '../../../domain/dto/entities/session_entity.dart';
import '../../../domain/dto/entities/session_item_entity.dart';
import '../../../domain/dto/entities/session_state_enum.dart';
import '../../../domain/dto/params/session_item_params.dart';
import '../../../domain/dto/params/session_params.dart';
import '../../../domain/failures/invalid_route_params_failure.dart';
import '../../../domain/failures/invalid_session_params_failure.dart';
import '../../../domain/failures/session_not_found_failure.dart';
import '../../../domain/failures/workspace_access_denied_failure.dart';
import '../../../domain/repositories/catalog_item_repository.dart';
import '../../../domain/repositories/session_repository.dart';
import 'workspace_session_store.dart';

class WorkspaceSessionController {
  const WorkspaceSessionController(
    this.sessionRepository,
    this.catalogItemRepository, {
    required this.store,
    required this.workspaceId,
    required this.sessionId,
  });

  final SessionRepository sessionRepository;

  final CatalogItemRepository catalogItemRepository;

  final WorkspaceSessionStore store;

  final String? workspaceId;

  final String? sessionId;

  /// Loads again on every visit, keeping what is shown meanwhile.
  Future<void> init() async {
    final hasWorkspaceId = workspaceId?.isNotEmpty ?? false;
    final hasSessionId = sessionId?.isNotEmpty ?? false;
    final hasValidParams = hasWorkspaceId && hasSessionId;

    if (hasValidParams == false) {
      store.state = WorkspaceSessionStoreState.failure(
        InvalidRouteParamsFailure(StackTrace.current),
      );
      return;
    }

    final isNothingShown = store.state is! WorkspaceSessionStoreSuccessState;

    if (isNothingShown) {
      store.state = WorkspaceSessionStoreState.loading();
    }

    store.savingFailure = null;

    final sessionResult = await sessionRepository.findById(
      workspaceId ?? '',
      sessionId ?? '',
    );

    if (sessionResult.isFailure) {
      showLoadFailure(sessionResult.failure);
      return;
    }

    final productsResult = await catalogItemRepository.findByWorkspace(
      workspaceId ?? '',
      kind: CatalogItemKindEnum.product,
    );

    if (productsResult.isFailure) {
      showLoadFailure(productsResult.failure);
      return;
    }

    final servicesResult = await catalogItemRepository.findByWorkspace(
      workspaceId ?? '',
      kind: CatalogItemKindEnum.service,
    );

    if (servicesResult.isFailure) {
      showLoadFailure(servicesResult.failure);
      return;
    }

    store.observationsController.text = sessionResult.success.observations;
    store.state = WorkspaceSessionStoreState.success(
      sessionResult.success,
      [...productsResult.success, ...servicesResult.success],
    );
  }

  void showLoadFailure(Failure failure) {
    store.state = WorkspaceSessionStoreState.failure(failure);

    final isExpected =
        failure is SessionNotFoundFailure ||
        failure is WorkspaceAccessDeniedFailure;

    if (isExpected) {
      return;
    }

    failure.throwError();
  }

  Future<void> changeState(SessionStateEnum sessionState) async {
    await saveChange(
      (session) => sessionRepository.update(
        workspaceId ?? '',
        session.id,
        SessionParams(
          state: sessionState,
          observations: store.observationsController.text,
        ),
      ),
    );
  }

  Future<void> saveObservations() async {
    await saveChange(
      (session) => sessionRepository.update(
        workspaceId ?? '',
        session.id,
        SessionParams(
          state: session.state,
          observations: store.observationsController.text,
        ),
      ),
    );
  }

  /// A fresh form for the add item dialog.
  void prepareNewItem() {
    store.newItemCatalogItemId = '';
    store.newItemNameController.clear();
    store.newItemQuantityController.clear();
    store.newItemObservationsController.clear();
    store.isNewItemTakenFromStock = false;
  }

  Future<void> addItem() async {
    await saveChange(
      (session) => sessionRepository.addItem(
        workspaceId ?? '',
        session.id,
        SessionItemParams(
          catalogItemId: store.newItemCatalogItemId,
          name: store.newItemNameController.text,
          quantityUsed: int.tryParse(
            store.newItemQuantityController.text.trim(),
          ),
          isTakenFromStock: store.isNewItemTakenFromStock,
          observations: store.newItemObservationsController.text,
        ),
      ),
    );
  }

  Future<void> removeItem(SessionItemEntity sessionItem) async {
    await saveChange(
      (session) => sessionRepository.removeItem(
        workspaceId ?? '',
        session.id,
        sessionItem.id,
      ),
    );
  }

  /// Runs one change on the shown session and shows what the server gave
  /// back. Invalid data and being denied are answers the page shows.
  Future<void> saveChange(
    Future<Result<SessionEntity>> Function(SessionEntity session) change,
  ) async {
    final shownState = store.state;

    if (shownState is! WorkspaceSessionStoreSuccessState) {
      return;
    }

    store.isSaving = true;
    store.savingFailure = null;

    final result = await change(shownState.session);

    store.isSaving = false;

    if (result.isFailure) {
      store.savingFailure = result.failure;

      final isExpected =
          result.failure is InvalidSessionParamsFailure ||
          result.failure is WorkspaceAccessDeniedFailure ||
          result.failure is SessionNotFoundFailure;

      if (isExpected) {
        return;
      }

      result.failure.throwError();
    }

    store.state = WorkspaceSessionStoreState.success(
      result.success,
      shownState.catalogItems,
    );
  }
}
