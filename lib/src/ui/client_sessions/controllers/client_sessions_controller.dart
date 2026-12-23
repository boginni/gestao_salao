import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/session_state_enum.dart';
import '../../../domain/dto/params/session_params.dart';
import '../../../domain/failures/session_not_found_failure.dart';
import '../../../domain/failures/workspace_access_denied_failure.dart';
import '../../../domain/repositories/session_repository.dart';
import 'client_sessions_store.dart';

class ClientSessionsController {
  const ClientSessionsController(
    this.repository, {
    required this.store,
    required this.workspaceId,
    required this.clientId,
  });

  final SessionRepository repository;

  final ClientSessionsStore store;

  final String workspaceId;

  final String clientId;

  /// Loads again on every visit, keeping what is shown meanwhile.
  Future<void> init() async {
    final isNothingShown = store.state is! ClientSessionsStoreSuccessState;

    if (isNothingShown) {
      store.state = ClientSessionsStoreState.loading();
    }

    final result = await repository.findByClient(workspaceId, clientId);

    if (result.isFailure) {
      store.state = ClientSessionsStoreState.failure(result.failure);

      final isExpected =
          result.failure is SessionNotFoundFailure ||
          result.failure is WorkspaceAccessDeniedFailure;

      if (isExpected) {
        return;
      }

      result.failure.throwError();
    }

    store.state = ClientSessionsStoreState.success(result.success);
  }

  /// Starts an ongoing session and gives its id, for the page to open it.
  Future<void> createSession({
    required ValueChanged<String> onCreated,
  }) async {
    store.isCreating = true;
    store.creationFailure = null;

    final result = await repository.create(
      workspaceId,
      clientId,
      const SessionParams(state: SessionStateEnum.ongoing, observations: ''),
    );

    store.isCreating = false;

    if (result.isFailure) {
      store.creationFailure = result.failure;

      if (result.failure is WorkspaceAccessDeniedFailure) {
        return;
      }

      result.failure.throwError();
    }

    onCreated(result.success.id);
  }
}
